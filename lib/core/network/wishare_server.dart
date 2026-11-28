import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../crypto/certificate_manager.dart';
import '../models/manifest.dart';
import '../models/pair_request.dart';
import '../models/transfer.dart';
import 'protocol.dart';

/// Internal signal mapped to HTTP 413 by [_handle]. Request bodies are
/// streamed with a byte cap so a hostile or broken sender cannot exhaust the
/// receiver's memory before its identity is even checked.
class _PayloadTooLarge implements Exception {
  const _PayloadTooLarge();
}

class PendingTransfer {
  PendingTransfer({required this.manifest, required this.stagingDirectory});

  final TransferManifest manifest;
  final String stagingDirectory;
  bool accepted = false;
  String saveDirectory = '';
  int transferredBytes = 0;

  /// Bytes actually appended to staging, bounded by [TransferManifest.totalBytes].
  int receivedBytes = 0;

  /// Ended offers stay addressable briefly so a polling sender receives an
  /// explicit decline/cancel instead of a bare 404.
  bool declined = false;
  String? endStatus;
  DateTime? endedAt;

  Future<void> _writeTail = Future<void>.value();
  int _writesInFlight = 0;

  bool get hasPendingWrites => _writesInFlight > 0;

  /// Runs [action] once all earlier writes for this transfer have settled.
  /// The offset check, append and progress update happen inside the queue, so
  /// concurrent chunks for the same file cannot interleave or race.
  Future<T> serializeWrite<T>(Future<T> Function() action) {
    _writesInFlight++;
    final result = _writeTail.then((_) async {
      try {
        return await action();
      } finally {
        _writesInFlight--;
      }
    });
    // Keep the chain alive even when one chunk fails.
    _writeTail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

/// HTTPS receiver. TLS identity is the device certificate; API calls also
/// require a session token obtained from a successful PIN pairing.
class WishareServer {
  WishareServer({required this.identity, required this.downloadDirectory});

  static const int _maxEntries = 10000;
  static const int _maxTotalBytes = 20 * 1024 * 1024 * 1024;
  static const int _maxPathLength = 4096;
  static const int _maxTokens = 128;
  static const Duration _tokenLifetime = Duration(days: 30);
  static const int _maxEndedTransfers = 100;
  static const Duration _endedTransferLifetime = Duration(hours: 1);
  // My design decision (not in M3): pairing requests are short-lived and
  // bounded so a hostile device cannot fill memory with pending prompts.
  static const Duration _pairRequestLifetime = Duration(minutes: 2);
  static const int _maxPairRequests = 8;
  // My design decisions (not in M3): request bodies and PIN attempts are
  // bounded so a LAN peer cannot exhaust memory or brute-force a 6-digit PIN.
  static const int _maxJsonBytes = 64 * 1024;
  static const int _maxChunkBytes = WiProtocol.chunkSize + 64 * 1024;
  static const int _maxPinAttempts = 5;
  static const Duration _pinLockout = Duration(minutes: 1);

  final DeviceIdentity identity;
  String downloadDirectory;

  HttpServer? _server;
  String? _pin;
  final Map<String, String> _tokens = {};
  final Map<String, DateTime> _tokenTouched = {};
  final Map<String, PendingTransfer> _pending = {};
  final Map<String, PendingTransfer> _ended = {};
  final Map<String, PairRequest> _pairRequests = {};
  final Map<String, DateTime> _declinedPairRequests = {};
  final Map<String, ({int attempts, DateTime lockedUntil})> _pinAttempts = {};

  final StreamController<TransferManifest> _offers =
      StreamController<TransferManifest>.broadcast();
  final StreamController<Transfer> _updates =
      StreamController<Transfer>.broadcast();
  final StreamController<Map<String, dynamic>> _pairings =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<PairRequest> _pairRequestStream =
      StreamController<PairRequest>.broadcast();

  Stream<Map<String, dynamic>> get pairings => _pairings.stream;
  Stream<TransferManifest> get offers => _offers.stream;
  Stream<Transfer> get updates => _updates.stream;
  Stream<PairRequest> get pairRequests => _pairRequestStream.stream;

  /// Snapshot used by the UI provider so a request emitted before it subscribed
  /// (for example while the app was in the background) is not lost.
  List<PairRequest> get pendingRequests =>
      List.unmodifiable(_pairRequests.values);
  String? get pin => _pin;
  bool get isRunning => _server != null;

  /// The bound port; useful after `start(port: 0)` in tests.
  int get port => _server?.port ?? WiProtocol.port;

  String generatePin() {
    _pin = newPin();
    return _pin!;
  }

  /// Change where completed files land without restarting the server.
  /// Active transfers keep the directory chosen when they were accepted.
  void updateDownloadDirectory(String directory) {
    downloadDirectory = directory;
  }

  /// [port] is injectable so tests can bind an ephemeral port instead of the
  /// fixed LAN port used in production.
  Future<void> start({
    int port = WiProtocol.port,
    InternetAddress? address,
  }) async {
    if (_server != null) return;
    HttpServer server;
    try {
      server = await HttpServer.bindSecure(
        address ?? InternetAddress.anyIPv4,
        port,
        identity.securityContext(),
        shared: true,
      );
    } on SocketException {
      if (address == null) rethrow;
      // Some platforms refuse binding to a specific interface; keep the
      // server reachable rather than failing startup entirely.
      server = await HttpServer.bindSecure(
        InternetAddress.anyIPv4,
        port,
        identity.securityContext(),
        shared: true,
      );
    }
    try {
      server.listen(_handle);
      _server = server;
    } on Object {
      // Do not leave a bound port behind if listener setup fails.
      await server.close(force: true);
      rethrow;
    }
  }

  void accept(String transferId, String saveDirectory) {
    final pending = _pending[transferId];
    if (pending == null || pending.declined) return;
    pending.accepted = true;
    pending.saveDirectory = saveDirectory;
    _emit(pending, TransferStatus.queued);
  }

  void decline(String transferId) =>
      _endTransfer(transferId, TransferStatus.declined, 'declined');

  void cancel(String transferId) =>
      _endTransfer(transferId, TransferStatus.cancelled, 'cancelled');

  void _endTransfer(
    String transferId,
    TransferStatus status,
    String statusText,
  ) {
    final pending = _pending.remove(transferId);
    if (pending == null) return;
    pending
      ..declined = true
      ..endStatus = statusText
      ..endedAt = DateTime.now();
    _ended[transferId] = pending;
    _pruneEnded();
    _deleteStaging(pending);
    _emitTransfer(
      Transfer(
        id: transferId,
        direction: TransferDirection.incoming,
        peerId: pending.manifest.senderId,
        peerName: pending.manifest.senderName,
        files: pending.manifest.entries,
        totalBytes: pending.manifest.totalBytes,
        createdAt: DateTime.now(),
        status: status,
        finishedAt: DateTime.now(),
      ),
    );
  }

  void _pruneEnded() {
    final cutoff = DateTime.now().subtract(_endedTransferLifetime);
    _ended.removeWhere(
      (_, pending) => (pending.endedAt ?? cutoff).isBefore(cutoff),
    );
    while (_ended.length >= _maxEndedTransfers) {
      final now = DateTime.now();
      final oldest = _ended.entries.reduce((a, b) {
        final aTime = a.value.endedAt ?? now;
        final bTime = b.value.endedAt ?? now;
        return aTime.isBefore(bTime) ? a : b;
      }).key;
      _ended.remove(oldest);
    }
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> dispose() async {
    await stop();
    await _offers.close();
    await _updates.close();
    await _pairings.close();
    await _pairRequestStream.close();
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      switch (request.method) {
        case 'GET' when request.uri.path == '/info':
          _writeJson(response, 200, {
            'id': identity.id,
            'name': identity.name,
            'fingerprint': identity.fingerprint,
            'version': WiProtocol.version,
          });
        case 'POST' when request.uri.path == '/pair':
          await _pair(request, response);
        case 'POST' when request.uri.path == '/pair-request':
          await _requestPair(request, response);
        case 'GET' when request.uri.path == '/pair-request/status':
          _pairRequestStatus(request, response);
        case 'POST' when request.uri.path == '/request':
          await _offer(request, response);
        case 'GET' when request.uri.path == '/status':
          _status(request, response);
        case 'PUT' when request.uri.path == '/chunk':
          await _chunk(request, response);
        case 'POST' when request.uri.path == '/complete':
          await _complete(request, response);
        case 'POST' when request.uri.path == '/cancel':
          await _localAction(request, response);
        default:
          _writeJson(response, 404, {'error': 'Not found'});
      }
    } on _PayloadTooLarge catch (_) {
      _writeJson(response, 413, {'error': 'Request body too large'});
    } on FormatException catch (error) {
      _writeJson(response, 400, {'error': error.message});
    } on Object catch (error) {
      _writeJson(response, 500, {'error': error.toString()});
    }
  }

  String? _authorized(HttpRequest request) {
    final id = request.headers.value(WiProtocol.headerDeviceId);
    final token = request.headers.value(WiProtocol.headerToken);
    if (id == null || token == null) return null;
    if (_tokens[id] != token) return null;
    // Treat this as "last seen": active tokens stay alive, idle ones expire.
    _tokenTouched[id] = DateTime.now();
    return id;
  }

  void _pruneTokens() {
    final now = DateTime.now();
    _pinAttempts.removeWhere(
      (_, entry) => entry.attempts == 0 && entry.lockedUntil.isBefore(now),
    );
    final cutoff = now.subtract(_tokenLifetime);
    final expired = _tokenTouched.entries
        .where((entry) => entry.value.isBefore(cutoff))
        .map((entry) => entry.key)
        .toList();
    for (final id in expired) {
      _tokens.remove(id);
      _tokenTouched.remove(id);
    }
    while (_tokens.length >= _maxTokens) {
      final oldest = _tokenTouched.entries
          .reduce((a, b) => a.value.isBefore(b.value) ? a : b)
          .key;
      _tokens.remove(oldest);
      _tokenTouched.remove(oldest);
    }
  }

  Future<void> _pair(HttpRequest request, HttpResponse response) async {
    final body = await _readJson(request);
    final id = body['id'] as String?;
    if (id == null || !isValidTransferId(id)) {
      _writeJson(response, 400, {'error': 'Invalid device id'});
      return;
    }
    final now = DateTime.now();
    final attempt = _pinAttempts[id];
    if (attempt != null && attempt.lockedUntil.isAfter(now)) {
      _writeJson(response, 429, {
        'error': 'Too many incorrect PINs; try again in a minute',
      });
      return;
    }
    final pin = body['pin'] as String?;
    if (_pin == null || pin == null || pin != _pin) {
      final count = (attempt?.attempts ?? 0) + 1;
      final locked = count >= _maxPinAttempts;
      _pinAttempts[id] = (
        attempts: locked ? 0 : count,
        lockedUntil: locked
            ? now.add(_pinLockout)
            : DateTime.fromMillisecondsSinceEpoch(0),
      );
      _writeJson(response, 403, {'error': 'Incorrect pairing PIN'});
      return;
    }
    _pinAttempts.remove(id);
    // PIN pairing keeps its historical behaviour: a missing fingerprint is
    // recorded as null rather than rejecting the request.
    final fingerprint = _observedSenderFingerprint(request);
    final token = _issueToken(id);
    _pin = null; // single-use PIN
    _pairings.add({
      'id': id,
      'name': body['name'] ?? 'Wishare device',
      'fingerprint': fingerprint,
    });
    _writeJson(response, 200, {
      'token': token,
      'fingerprint': identity.fingerprint,
    });
  }

  /// No-code path: a nearby sender asks and the receiver approves in the UI.
  Future<void> _requestPair(HttpRequest request, HttpResponse response) async {
    final body = await _readJson(request);
    final id = body['id'] as String?;
    if (id == null || !isValidTransferId(id)) {
      _writeJson(response, 400, {'error': 'Invalid device id'});
      return;
    }
    // Prefer what TLS actually saw. A self-reported header is still accepted
    // for compatibility, but is marked unverified so the approval UI can
    // tell the user to confirm it out of band.
    final tlsFingerprint = _tlsSenderFingerprint(request);
    final fingerprint = tlsFingerprint ?? _headerFingerprint(request);
    if (fingerprint == null) {
      _writeJson(response, 400, {'error': 'Missing sender fingerprint'});
      return;
    }
    final claimedName = body['name'] as String?;
    final name =
        claimedName != null &&
            claimedName.trim().isNotEmpty &&
            claimedName.length <= 80
        ? claimedName.trim()
        : 'Wishare device';
    _prunePairRequests();
    final pending = PairRequest(
      id: id,
      name: name,
      fingerprint: fingerprint,
      createdAt: DateTime.now(),
      fingerprintVerified: tlsFingerprint != null,
    );
    _pairRequests[id] = pending;
    _declinedPairRequests.remove(id);
    _pairRequestStream.add(pending);
    _writeJson(response, 202, {'status': 'pending'});
  }

  void _pairRequestStatus(HttpRequest request, HttpResponse response) {
    final id = request.uri.queryParameters['id'];
    if (id == null || !isValidTransferId(id)) {
      _writeJson(response, 400, {'error': 'Invalid device id'});
      return;
    }
    _prunePairRequests();
    final token = _tokens[id];
    if (token != null) {
      _writeJson(response, 200, {
        'status': 'approved',
        'token': token,
        'fingerprint': identity.fingerprint,
      });
      return;
    }
    if (_declinedPairRequests.containsKey(id)) {
      _writeJson(response, 200, {'status': 'declined'});
      return;
    }
    if (_pairRequests.containsKey(id)) {
      _writeJson(response, 200, {'status': 'pending'});
      return;
    }
    _writeJson(response, 404, {'error': 'No pairing request for this device'});
  }

  /// Called by the receiver's UI. Issuing the token only here means nobody is
  /// paired until a human explicitly approves the request.
  void approvePairRequest(String id) {
    final pending = _pairRequests.remove(id);
    if (pending == null) return;
    _issueToken(id);
    _pairings.add({
      'id': id,
      'name': pending.name,
      'fingerprint': pending.fingerprint,
      'method': 'request',
    });
  }

  void declinePairRequest(String id) {
    _pairRequests.remove(id);
    _declinedPairRequests[id] = DateTime.now();
    _prunePairRequests();
  }

  String _issueToken(String id) {
    final token = const Uuid4().newId();
    // Re-pairing replaces the old token and prunes stale sessions.
    _tokens.remove(id);
    _tokenTouched.remove(id);
    _pruneTokens();
    _tokens[id] = token;
    _tokenTouched[id] = DateTime.now();
    return token;
  }

  void _prunePairRequests() {
    final cutoff = DateTime.now().subtract(_pairRequestLifetime);
    _pairRequests.removeWhere((_, value) => value.createdAt.isBefore(cutoff));
    _declinedPairRequests.removeWhere((_, value) => value.isBefore(cutoff));
    while (_pairRequests.length >= _maxPairRequests) {
      final oldest = _pairRequests.entries.reduce(
        (a, b) => a.value.createdAt.isBefore(b.value.createdAt) ? a : b,
      );
      _pairRequests.remove(oldest.key);
    }
  }

  /// Prefer the TLS client certificate; fall back to a validated header when
  /// no client cert is presented (a common situation with self-signed certs).
  String? _tlsSenderFingerprint(HttpRequest request) {
    try {
      final certificate = request.certificate;
      if (certificate != null) {
        final observed = normaliseFingerprint(
          sha256.convert(certificate.der).toString(),
        );
        if (isValidFingerprint(observed)) return observed;
      }
    } on Object {
      // Certificate access is best-effort; callers use a fallback if needed.
    }
    return null;
  }

  String? _observedSenderFingerprint(HttpRequest request) =>
      _tlsSenderFingerprint(request) ?? _headerFingerprint(request);

  String? _headerFingerprint(HttpRequest request) {
    final value = request.headers.value(WiProtocol.headerFingerprint);
    if (value == null || !isValidFingerprint(value)) return null;
    return normaliseFingerprint(value);
  }

  Future<void> _offer(HttpRequest request, HttpResponse response) async {
    final id = _authorized(request);
    if (id == null) {
      _writeJson(response, 401, {'error': 'Not paired'});
      return;
    }
    final body = await _readJson(request);
    final transferId = body['transferId'] as String?;
    if (transferId == null || !isValidTransferId(transferId)) {
      throw const FormatException('Invalid transfer id');
    }
    if (_pending.containsKey(transferId) || _ended.containsKey(transferId)) {
      throw const FormatException('Duplicate transfer id');
    }

    final manifest = TransferManifest.fromJson(body);
    if (manifest.senderId != id) {
      _writeJson(response, 403, {'error': 'Identity mismatch'});
      return;
    }
    if (manifest.entries.length > _maxEntries) {
      throw FormatException('Too many entries (limit $_maxEntries)');
    }
    if (manifest.totalBytes < 0 || manifest.totalBytes > _maxTotalBytes) {
      throw const FormatException('Transfer size out of range');
    }
    final safePaths = <String>[];
    for (final entry in manifest.entries) {
      final relative = SafePath.sanitise(entry.relativePath);
      if (relative.isEmpty || relative.length > _maxPathLength) {
        throw const FormatException('Unsafe or overlong path');
      }
      if (entry.size < 0) {
        throw const FormatException('Invalid file size');
      }
      safePaths.add(relative);
    }

    final staging =
        '$downloadDirectory/.staging/${SafePath.sanitise(transferId)}';
    await Directory(staging).create(recursive: true);
    for (var i = 0; i < manifest.entries.length; i++) {
      if (!manifest.entries[i].isDirectory) continue;
      await Directory('$staging/${safePaths[i]}').create(recursive: true);
    }
    _pending[transferId] = PendingTransfer(
      manifest: manifest,
      stagingDirectory: staging,
    );
    _offers.add(manifest);
    _writeJson(response, 202, {'transferId': manifest.transferId});
  }

  void _status(HttpRequest request, HttpResponse response) {
    final id = _authorized(request);
    if (id == null) {
      _writeJson(response, 401, {'error': 'Not paired'});
      return;
    }
    final transferId = request.uri.queryParameters['transferId'];
    final path = request.uri.queryParameters['path'];
    final pending = transferId == null
        ? null
        : (_pending[transferId] ?? _ended[transferId]);
    if (pending == null || pending.manifest.senderId != id) {
      _writeJson(response, 404, {'error': 'Unknown transfer'});
      return;
    }
    var offset = 0;
    if (path != null) {
      final relative = SafePath.sanitise(decodePath(path));
      final file = File('${pending.stagingDirectory}/$relative');
      if (file.existsSync()) offset = file.lengthSync();
    }
    _writeJson(response, 200, {
      'accepted': pending.accepted,
      'transferredBytes': pending.transferredBytes,
      'offset': offset,
      'declined': pending.declined,
      'status': pending.declined
          ? (pending.endStatus ?? 'declined')
          : (pending.accepted ? 'accepted' : 'pending'),
    });
  }

  Future<void> _chunk(HttpRequest request, HttpResponse response) async {
    final id = _authorized(request);
    if (id == null) {
      _writeJson(response, 401, {'error': 'Not paired'});
      return;
    }
    final transferId = request.uri.queryParameters['transferId'];
    final path = request.uri.queryParameters['path'];
    final offset = int.tryParse(request.uri.queryParameters['offset'] ?? '');
    final pending = transferId == null ? null : _pending[transferId];
    if (pending == null || path == null || offset == null || offset < 0) {
      _writeJson(response, 400, {'error': 'Invalid chunk request'});
      return;
    }
    if (pending.manifest.senderId != id || pending.declined) {
      _writeJson(response, 403, {'error': 'Transfer not active'});
      return;
    }
    if (!pending.accepted) {
      _writeJson(response, 409, {'error': 'Transfer not accepted'});
      return;
    }
    final relativePath = SafePath.sanitise(decodePath(path));
    // Only paths declared in the accepted manifest may be written, and the
    // declared total is a hard bound on bytes actually received.
    final declared = pending.manifest.entries.any(
      (entry) =>
          !entry.isDirectory &&
          SafePath.sanitise(entry.relativePath) == relativePath,
    );
    if (!declared) {
      _writeJson(response, 400, {'error': 'Path is not part of this transfer'});
      return;
    }
    final bytes = await _readBytes(request, maxBytes: _maxChunkBytes);

    final outcome = await pending.serializeWrite(() async {
      final file = File('${pending.stagingDirectory}/$relativePath');
      await file.parent.create(recursive: true);
      final currentLength = file.existsSync() ? file.lengthSync() : 0;
      if (currentLength != offset) {
        return (mismatch: currentLength, received: 0, oversize: false);
      }
      if (pending.receivedBytes + bytes.length > pending.manifest.totalBytes) {
        return (mismatch: null, received: 0, oversize: true);
      }
      if (!file.existsSync()) await file.create(recursive: true);
      // `writeOnly` truncates on open, which would destroy resumed bytes.
      // Append mode never truncates; since offset == current file length, the
      // append point is exactly the requested offset.
      final raf = await file.open(mode: FileMode.writeOnlyAppend);
      try {
        await raf.writeFrom(bytes);
      } finally {
        await raf.close();
      }
      pending.transferredBytes += bytes.length;
      pending.receivedBytes += bytes.length;
      _emit(pending, TransferStatus.transferring);
      return (mismatch: null, received: bytes.length, oversize: false);
    });

    if (outcome.oversize) {
      _writeJson(response, 413, {'error': 'Transfer exceeds declared size'});
      return;
    }
    if (outcome.mismatch != null) {
      _writeJson(response, 409, {
        'error': 'Offset mismatch',
        'offset': outcome.mismatch,
      });
      return;
    }
    _writeJson(response, 200, {'received': outcome.received});
  }

  Future<void> _complete(HttpRequest request, HttpResponse response) async {
    final id = _authorized(request);
    if (id == null) {
      _writeJson(response, 401, {'error': 'Not paired'});
      return;
    }
    final body = await _readJson(request);
    final transferId = body['transferId'] as String?;
    final pending = transferId == null ? null : _pending[transferId];
    if (pending == null || pending.manifest.senderId != id) {
      _writeJson(response, 404, {'error': 'Unknown transfer'});
      return;
    }
    if (pending.hasPendingWrites) {
      _writeJson(response, 409, {'error': 'Writes still in progress'});
      return;
    }
    if (pending.declined) {
      _writeJson(response, 409, {'error': 'Transfer not active'});
      return;
    }
    _emit(pending, TransferStatus.verifying);

    final targetRoot = Directory(
      pending.saveDirectory.isEmpty ? downloadDirectory : pending.saveDirectory,
    );
    await targetRoot.create(recursive: true);
    final problems = <String>[];
    final files = pending.manifest.entries
        .where((entry) => !entry.isDirectory)
        .toList();
    final targets = <File?>[];

    for (final entry in files) {
      final relative = SafePath.sanitise(entry.relativePath);
      final staged = File('${pending.stagingDirectory}/$relative');
      if (!staged.existsSync()) {
        problems.add('Missing file: $relative');
        targets.add(null);
        continue;
      }
      final digest = await _checksum(staged);
      if (entry.checksum != null && digest != entry.checksum) {
        problems.add('Checksum mismatch: $relative');
        targets.add(null);
        continue;
      }
      final target = _uniqueTarget(targetRoot.path, relative);
      await target.parent.create(recursive: true);
      try {
        await staged.rename(target.path);
      } on FileSystemException {
        // Cross-device rename is not supported; stream a copy instead.
        await _copyFile(staged, target);
      }
      targets.add(target);
    }

    for (final entry in pending.manifest.entries.where((e) => e.isDirectory)) {
      final relative = SafePath.sanitise(entry.relativePath);
      await Directory('${targetRoot.path}/$relative').create(recursive: true);
    }

    // Only trust targets after re-verifying them at their final location.
    for (var i = 0; i < files.length; i++) {
      final target = targets[i];
      if (target == null) continue;
      if (!target.existsSync()) {
        problems.add('Missing target: ${files[i].relativePath}');
        continue;
      }
      if (await target.length() != files[i].size) {
        problems.add('Size mismatch: ${files[i].relativePath}');
        continue;
      }
      final checksum = files[i].checksum;
      if (checksum != null && await _checksum(target) != checksum) {
        problems.add('Checksum mismatch: ${files[i].relativePath}');
      }
    }

    if (problems.isEmpty) _deleteStaging(pending);
    _pending.remove(transferId);

    if (problems.isEmpty) {
      _emitTransfer(
        Transfer(
          id: pending.manifest.transferId,
          direction: TransferDirection.incoming,
          peerId: pending.manifest.senderId,
          peerName: pending.manifest.senderName,
          files: pending.manifest.entries,
          totalBytes: pending.manifest.totalBytes,
          createdAt: DateTime.now(),
          status: TransferStatus.completed,
          transferredBytes: pending.manifest.totalBytes,
          finishedAt: DateTime.now(),
          saveDirectory: targetRoot.path,
        ),
      );
      _writeJson(response, 200, {'verified': true});
    } else {
      _emitTransfer(
        Transfer(
          id: pending.manifest.transferId,
          direction: TransferDirection.incoming,
          peerId: pending.manifest.senderId,
          peerName: pending.manifest.senderName,
          files: pending.manifest.entries,
          totalBytes: pending.manifest.totalBytes,
          createdAt: DateTime.now(),
          status: TransferStatus.failed,
          error: problems.join('\n'),
          finishedAt: DateTime.now(),
        ),
      );
      _writeJson(response, 422, {'error': problems.join('\n')});
    }
  }

  Future<void> _localAction(HttpRequest request, HttpResponse response) async {
    final id = _authorized(request);
    if (id == null) {
      _writeJson(response, 401, {'error': 'Not paired'});
      return;
    }
    final body = await _readJson(request);
    final action = body['action'] as String?;
    final transferId = body['transferId'] as String?;
    if (transferId == null || !isValidTransferId(transferId)) {
      _writeJson(response, 400, {'error': 'Invalid transfer id'});
      return;
    }
    final pending = _pending[transferId];
    if (pending == null || pending.manifest.senderId != id) {
      _writeJson(response, 403, {'error': 'Not your transfer'});
      return;
    }
    switch (action) {
      case 'decline':
        decline(transferId);
      case 'cancel':
        cancel(transferId);
      default:
        _writeJson(response, 400, {'error': 'Unknown action'});
        return;
    }
    _writeJson(response, 200, {'ok': true});
  }

  File _uniqueTarget(String root, String relative) {
    final base = File('$root/$relative');
    if (!base.existsSync()) return base;
    final suffix = DateTime.now().microsecondsSinceEpoch;
    final dot = base.path.lastIndexOf('.');
    return dot > base.path.lastIndexOf(Platform.pathSeparator)
        ? File(
            '${base.path.substring(0, dot)}-$suffix${base.path.substring(dot)}',
          )
        : File('${base.path}-$suffix');
  }

  static Future<String> _checksum(File file) async {
    final digests = StreamController<Digest>();
    final sink = sha256.startChunkedConversion(digests.sink);
    final result = digests.stream.first.then((digest) => digest.toString());
    try {
      await for (final chunk in file.openRead()) {
        sink.add(chunk);
      }
    } finally {
      sink.close();
      await digests.close();
    }
    return result;
  }

  static Future<void> _copyFile(File source, File target) async {
    final sink = target.openWrite();
    try {
      await for (final chunk in source.openRead()) {
        sink.add(chunk);
      }
    } finally {
      await sink.close();
    }
  }

  void _deleteStaging(PendingTransfer pending) {
    final dir = Directory(pending.stagingDirectory);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }

  void _emit(PendingTransfer pending, TransferStatus status) {
    _emitTransfer(
      Transfer(
        id: pending.manifest.transferId,
        direction: TransferDirection.incoming,
        peerId: pending.manifest.senderId,
        peerName: pending.manifest.senderName,
        files: pending.manifest.entries,
        totalBytes: pending.manifest.totalBytes,
        createdAt: DateTime.now(),
        status: status,
        transferredBytes: pending.transferredBytes,
      ),
    );
  }

  void _emitTransfer(Transfer transfer) => _updates.add(transfer);

  static Future<Map<String, dynamic>> _readJson(HttpRequest request) async {
    final bytes = await _readBytes(request, maxBytes: _maxJsonBytes);
    return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  }

  static Future<Uint8List> _readBytes(
    HttpRequest request, {
    required int maxBytes,
  }) async {
    final declared = request.headers.contentLength;
    if (declared > maxBytes) {
      // Keep consuming (but discarding) the body so the client receives the
      // 413 instead of a closed socket mid-upload. This costs bandwidth but
      // never memory.
      await for (final _ in request) {}
      throw const _PayloadTooLarge();
    }
    final builder = BytesBuilder(copy: false);
    var total = 0;
    var tooLarge = false;
    await for (final chunk in request) {
      total += chunk.length;
      if (total > maxBytes) {
        tooLarge = true;
        continue;
      }
      builder.add(chunk);
    }
    if (tooLarge) throw const _PayloadTooLarge();
    return builder.takeBytes();
  }

  static void _writeJson(HttpResponse response, int status, Object body) {
    response.statusCode = status;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
    response.close();
  }
}
