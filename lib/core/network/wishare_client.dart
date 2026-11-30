import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../crypto/pake.dart';
import '../models/manifest.dart';
import 'protocol.dart';

/// Thrown by [WishareClient.waitForAccept] when the receiver declines or
/// cancels an offer instead of accepting it. The UI should finalize the
/// outgoing transfer rather than treating this as a generic failure.
class TransferDeclinedException implements Exception {
  const TransferDeclinedException(this.transferId, {this.status});

  final String transferId;
  final String? status;

  @override
  String toString() => status == null || status!.isEmpty
      ? 'Transfer $transferId was declined'
      : 'Transfer $transferId ended with status $status';
}

/// Thrown when the receiver declines or drops a no-code pairing request.
class PairRequestException implements Exception {
  const PairRequestException(this.status);

  final String status;

  @override
  String toString() => switch (status) {
    'declined' => 'The other device declined the pairing request',
    'cancelled' => 'Pairing request cancelled',
    _ => 'Pairing request $status',
  };
}

/// Thrown by [WishareClient.sendChunk] when the receiver's offset differs from
/// the offset the sender used. Carries the receiver's actual byte offset so
/// the transfer driver can resume from the right position instead of failing.
class ChunkOffsetMismatchException implements Exception {
  const ChunkOffsetMismatchException(this.offset);

  final int offset;

  @override
  String toString() => 'Chunk offset mismatch; receiver is at $offset bytes';
}

/// HTTPS sender. A peer's certificate fingerprint is verified on every
/// connection (TOFU after pairing). Pairing additionally requires the PIN.
class WishareClient {
  WishareClient({
    required this.host,
    required this.port,
    required this.expectedFingerprint,
    this.senderId = '',
    this.token = '',
    this.senderFingerprint = '',
    this.sessionKey,
    this.onReconnect,
  });

  final String host;
  final int port;
  final String expectedFingerprint;

  /// Our own certificate fingerprint, sent to the receiver during pairing so
  /// it can pin our identity rather than its own.
  final String senderFingerprint;
  String senderId;
  String token;

  /// SRP-derived key, present only after PAKE pairing. Used to prove session
  /// possession on every authenticated request. Carried across reconnects so
  /// a fresh client can resume a transfer with the same paired session.
  List<int>? sessionKey;

  /// Notified when a dropped connection triggers a retry, so the UI can show
  /// a "reconnecting" phase instead of a generic failure.
  final void Function()? onReconnect;

  static const int _maxRetries = 3;

  /// Set by [cancelPairWait] so the UI can abort a long approval poll.
  bool _pairWaitCancelled = false;

  /// One client per peer/transfer: Dart reuses HTTP/1.1 connections, so this
  /// avoids a full TLS handshake (and certificate check) for every 256 KiB
  /// chunk. Call [dispose] when the client is no longer needed.
  HttpClient? _sharedClient;

  void cancelPairWait() => _pairWaitCancelled = true;

  /// Close the reused connection. Safe to call more than once.
  void dispose() => _sharedClient?.close(force: true);

  /// Drop the pooled connection so the next request renegotiates TLS and
  /// re-verifies the pinned certificate after a network interruption.
  void _reconnect() {
    _sharedClient?.close(force: true);
    _sharedClient = null;
  }

  /// Retry idempotent requests a bounded number of times with backoff. Chunk
  /// offset mismatches are rethrown immediately so the coordinator can resume.
  Future<T> _withRetry<T>(Future<T> Function() action) async {
    Object? lastError;
    for (var attempt = 0; attempt <= _maxRetries; attempt++) {
      try {
        return await action();
      } on ChunkOffsetMismatchException {
        rethrow;
      } on SocketException catch (error) {
        lastError = error;
      } on TimeoutException catch (error) {
        lastError = error;
      }
      if (attempt >= _maxRetries) break;
      onReconnect?.call();
      _reconnect();
      await Future<void>.delayed(Duration(milliseconds: 250 * (1 << attempt)));
    }
    throw lastError!;
  }

  Uri _uri(String path, [Map<String, String>? query]) => Uri(
    scheme: WiProtocol.scheme,
    host: host,
    port: port,
    path: path,
    queryParameters: query,
  );

  HttpClient get _client {
    final existing = _sharedClient;
    if (existing != null) return existing;
    final client = HttpClient()
      ..connectionTimeout = WiProtocol.requestTimeout
      ..idleTimeout = const Duration(seconds: 30);
    client.badCertificateCallback = (certificate, host, port) {
      final observed = sha256.convert(certificate.der).toString().toUpperCase();
      return normaliseFingerprint(observed) ==
          normaliseFingerprint(expectedFingerprint);
    };
    _sharedClient = client;
    return client;
  }

  Future<Map<String, dynamic>> info() async {
    final request = await _client.getUrl(_uri('/info'));
    final response = await request.close();
    return jsonDecode(utf8.decode(await _bytes(response)))
        as Map<String, dynamic>;
  }

  /// Fetch a fingerprint for manual pairing. The user must compare it with
  /// the fingerprint shown on the receiver before calling [pair].
  static Future<String> fetchFingerprint(String host, int port) async {
    final client = HttpClient()
      ..connectionTimeout = WiProtocol.requestTimeout
      ..badCertificateCallback = (cert, host, port) => true;
    try {
      final request = await client.getUrl(
        Uri(scheme: WiProtocol.scheme, host: host, port: port, path: '/info'),
      );
      final response = await request.close();
      final body = jsonDecode(
        utf8.decode(await _bytes(response)),
      ) as Map<String, dynamic>;
      return normaliseFingerprint(body['fingerprint'] as String? ?? '');
    } finally {
      client.close(force: true);
    }
  }

  Future<String> pair({
    required String id,
    required String name,
    required String pin,
  }) async {
    senderId = id;
    final remoteInfo = await info();
    final Map<String, dynamic> result;
    if (remoteInfo['pake'] == true) {
      result = await _pairWithPake(id: id, name: name, pin: pin);
    } else {
      // Older receivers still expect the raw PIN; keep them working.
      result = await _jsonRequest(
        'POST',
        '/pair',
        body: {'id': id, 'name': name, 'pin': pin},
      );
    }
    token = result['token'] as String;
    final returnedFingerprint = normaliseFingerprint(
      result['fingerprint'] as String? ?? '',
    );
    if (returnedFingerprint != normaliseFingerprint(expectedFingerprint)) {
      throw const FormatException('Certificate fingerprint mismatch');
    }
    return token;
  }

  Future<Map<String, dynamic>> _pairWithPake({
    required String id,
    required String name,
    required String pin,
  }) async {
    final challenge = await _jsonRequest('GET', '/pair-challenge');
    final client = WiPake.newClient();
    final salt = WiPake.decodeHex(challenge['salt'] as String? ?? '');
    final A = client.generateClientCredentials(
      salt,
      WiPake.identity,
      utf8.encode(pin),
    );
    final B = WiPake.parsePublic(challenge['B'] as String? ?? '');
    client.calculateSecret(B);
    final m1 = client.calculateClientEvidenceMessage();
    if (A == null || m1 == null) {
      throw const FormatException('Could not create pairing proof');
    }
    final result = await _jsonRequest(
      'POST',
      '/pair',
      body: {
        'id': id,
        'name': name,
        'sid': challenge['sid'] as String? ?? '',
        'A': WiPake.encodePublic(A),
        'M1': WiPake.encodePublic(m1),
      },
    );
    final m2 = WiPake.parsePublic(result['M2'] as String? ?? '');
    if (!client.verifyServerEvidenceMessage(m2)) {
      throw const FormatException('Pairing server could not be authenticated');
    }
    final key = client.calculateSessionKey();
    if (key == null) throw const FormatException('Missing pairing session key');
    sessionKey = WiPake.sessionKey(key);
    return result;
  }

  /// Ask a nearby receiver to approve pairing without a QR code or PIN.
  Future<void> requestPair({
    required String id,
    required String name,
    required String fingerprint,
  }) async {
    senderId = id;
    await _jsonRequest(
      'POST',
      '/pair-request',
      body: {'id': id, 'name': name, 'fingerprint': fingerprint},
    );
  }

  /// Poll until the receiver approves or declines. The returned token is only
  /// issued on approval; the receiver fingerprint is re-verified here too.
  Future<String> waitForPairApproval(
    String id, {
    Duration timeout = const Duration(minutes: 2),
  }) async {
    _pairWaitCancelled = false;
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_pairWaitCancelled) {
        throw const PairRequestException('cancelled');
      }
      Map<String, dynamic> result;
      try {
        result = await _jsonRequest(
          'GET',
          '/pair-request/status',
          query: {'id': id},
        );
      } on PairRequestException {
        rethrow;
      } on Object {
        // A dropped Wi-Fi packet or a brief server hiccup must not abort a
        // pairing that is still waiting for a human to tap Approve.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        continue;
      }
      if (_pairWaitCancelled) {
        throw const PairRequestException('cancelled');
      }
      switch (result['status']) {
        case 'approved':
          final returned = normaliseFingerprint(
            result['fingerprint'] as String? ?? '',
          );
          if (returned != normaliseFingerprint(expectedFingerprint)) {
            throw const FormatException('Certificate fingerprint mismatch');
          }
          token = result['token'] as String? ?? '';
          if (token.isEmpty) {
            throw const FormatException('Missing session token');
          }
          return token;
        case 'declined':
          throw const PairRequestException('declined');
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    throw TimeoutException('The other device did not respond', timeout);
  }

  Future<void> sendManifest(TransferManifest manifest) async {
    await _jsonRequest('POST', '/request', body: manifest.toJson());
  }

  Future<
    ({
      bool accepted,
      int transferredBytes,
      int offset,
      bool declined,
      bool paused,
      String? status,
    })
  >
  status(String transferId, {String? relativePath}) => _withRetry(() async {
    final query = <String, String>{'transferId': transferId};
    if (relativePath != null) query['path'] = encodePath(relativePath);
    final result = await _jsonRequest('GET', '/status', query: query);
    return (
      accepted: result['accepted'] is bool ? result['accepted'] as bool : false,
      transferredBytes: _asInt(result['transferredBytes']),
      offset: _asInt(result['offset']),
      declined: result['declined'] is bool ? result['declined'] as bool : false,
      paused: result['paused'] is bool ? result['paused'] as bool : false,
      status: result['status'] as String?,
    );
  });

  static int _asInt(Object? value) =>
      value is int ? value : (value is num ? value.toInt() : 0);

  Future<void> waitForAccept(
    String transferId, {
    Duration timeout = const Duration(minutes: 5),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      late final ({
        bool accepted,
        int transferredBytes,
        int offset,
        bool declined,
        bool paused,
        String? status,
      })
      state;
      try {
        state = await status(transferId);
      } on TransferDeclinedException {
        rethrow;
      } on Object {
        // A brief Wi-Fi hiccup must not abort a transfer a human may still
        // accept. Retry until the deadline, matching pair-approval polling.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        continue;
      }
      if (state.declined) {
        throw TransferDeclinedException(transferId, status: state.status);
      }
      if (state.accepted) return;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    throw TimeoutException('Receiver did not accept the transfer', timeout);
  }

  /// Send one file chunk. Returns the number of bytes acknowledged by the
  /// receiver; a 409 response means the receiver's offset differs (resume).
  Future<int> sendChunk({
    required String transferId,
    required String relativePath,
    required int offset,
    required Uint8List bytes,
  }) => _withRetry(
    () => _sendChunkOnce(
      transferId: transferId,
      relativePath: relativePath,
      offset: offset,
      bytes: bytes,
    ),
  );

  Future<int> _sendChunkOnce({
    required String transferId,
    required String relativePath,
    required int offset,
    required Uint8List bytes,
  }) async {
    final request = await _client.putUrl(
      _uri('/chunk', {
        'transferId': transferId,
        'path': encodePath(relativePath),
        'offset': '$offset',
      }),
    );
    _applyHeaders(request);
    // Chunk bodies are raw bytes, not JSON.
    request.headers.contentType = ContentType('application', 'octet-stream');
    request.add(bytes);
    final response = await request.close();
    final body = await _bytes(response);
    Map<String, dynamic> decoded;
    try {
      decoded = body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
    } on Object {
      decoded = <String, dynamic>{};
    }
    // A 409 carries the receiver's real offset. Surface it as a typed
    // exception so the sender can resume rather than abort the transfer.
    if (response.statusCode == 409 && decoded['offset'] is int) {
      throw ChunkOffsetMismatchException(decoded['offset'] as int);
    }
    if (response.statusCode != 200) {
      throw HttpException(
        decoded['error'] as String? ?? utf8.decode(body),
        uri: request.uri,
      );
    }
    return decoded['received'] as int? ?? bytes.length;
  }

  Future<void> complete(String transferId) =>
      _jsonRequest('POST', '/complete', body: {'transferId': transferId});

  Future<void> cancel(String transferId) => _jsonRequest(
    'POST',
    '/cancel',
    body: {'transferId': transferId, 'action': 'cancel'},
  );

  void _applyHeaders(HttpClientRequest request) {
    request.headers.set(WiProtocol.headerDeviceId, senderId);
    request.headers.set(WiProtocol.headerToken, token);
    request.headers.set(
      WiProtocol.headerFingerprint,
      senderFingerprint.isEmpty ? expectedFingerprint : senderFingerprint,
    );
    final key = sessionKey;
    if (key != null) {
      request.headers.set(WiProtocol.headerProof, WiPake.proof(key, token));
    }
  }

  Future<Map<String, dynamic>> _jsonRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final request = await (switch (method) {
      'GET' => _client.getUrl(_uri(path, query)),
      'POST' => _client.postUrl(_uri(path, query)),
      _ => throw ArgumentError('Unsupported method $method'),
    });
    _applyHeaders(request);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.add(jsonBytes(body));
    }
    final response = await request.close();
    final bytes = await _bytes(response);
    final decoded = bytes.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw HttpException(
        decoded['error'] as String? ??
            'Request failed (${response.statusCode})',
        uri: request.uri,
      );
    }
    return decoded;
  }

  static Future<Uint8List> _bytes(HttpClientResponse response) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }
}
