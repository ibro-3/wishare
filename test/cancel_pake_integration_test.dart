import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/crypto/certificate_manager.dart';
import 'package:wishare/core/models/peer.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/network/transfer_coordinator.dart';
import 'package:wishare/core/network/wishare_client.dart';
import 'package:wishare/core/network/wishare_server.dart';
import 'package:wishare/core/state/providers.dart';

/// Fixed peers list without touching shared preferences.
class _Peers extends PeersController {
  _Peers(this.list);

  final List<Peer> list;

  @override
  Future<List<Peer>> build() async => list;
}

/// Records upserts without persisting through the store.
class _RecordingTransfers extends TransfersController {
  final upserts = <Transfer>[];

  @override
  Future<List<Transfer>> build() async => const <Transfer>[];

  @override
  Future<void> upsert(Transfer transfer) async => upserts.add(transfer);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  test('outgoing cancelTransfer authenticates with the PAKE session key '
      'against a real PAKE-paired server', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('wishare-cancel-pake-');
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    addTearDown(() => temp.deleteSync(recursive: true));

    final receiverIdentity = await CertificateManager.create(name: 'Receiver');
    final server = WishareServer(
      identity: receiverIdentity,
      downloadDirectory: downloadDir,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    addTearDown(() => server.dispose());

    final sender = await CertificateManager.create(name: 'Sender');
    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));

    // A real file so buildManifest has content to describe.
    final payload = File('${temp.path}${Platform.pathSeparator}a.txt');
    await payload.writeAsString('a');
    final entries = <SelectedEntry>[
      SelectedEntry(relativePath: 'a.txt', absolutePath: payload.path, size: 1),
    ];
    final manifest = await coordinator.buildManifest(
      entries: entries,
      identity: sender,
      transferId: 't-cancel-pake',
    );

    final client = WishareClient(
      host: '127.0.0.1',
      port: server.port,
      expectedFingerprint: receiverIdentity.fingerprint,
      senderId: sender.id,
    );
    final token = await client.pair(id: sender.id, name: 'Sender', pin: pin);
    // PAKE pairing must have produced a bound session key.
    expect(client.sessionKey, isNotNull);
    expect(token, isNotEmpty);
    addTearDown(client.dispose);

    await client.sendManifest(manifest);
    server.accept(manifest.transferId, downloadDir);

    final peer = Peer(
      id: sender.id,
      name: 'Sender',
      address: '127.0.0.1',
      port: server.port,
      colorSeed: 0xFF6750A4,
      certificateFingerprint: receiverIdentity.fingerprint,
      sessionToken: token,
      // The fix under test: forward the SRP session key so /cancel can be
      // proof-authenticated. Without it the receiver returns 401.
      sessionKey: client.sessionKey,
      trustLevel: TrustLevel.paired,
    );

    final recording = _RecordingTransfers();
    final container = ProviderContainer(
      overrides: [
        peersProvider.overrideWith(() => _Peers([peer])),
        identityProvider.overrideWith((ref) async => sender),
        transfersProvider.overrideWith(() => recording),
      ],
    );
    addTearDown(container.dispose);

    final transfer = Transfer(
      id: manifest.transferId,
      direction: TransferDirection.outgoing,
      peerId: peer.id,
      peerName: peer.name,
      files: manifest.entries,
      totalBytes: manifest.totalBytes,
      createdAt: DateTime(2026),
      status: TransferStatus.transferring,
    );

    // Ensure the peers list has resolved before reading `.value`.
    await container.read(peersProvider.future);

    // No exception: not a 401. A second client must not be needed to prove
    // possession of the same session key the pairing bound.
    await container.read(networkProvider.notifier).cancelTransfer(transfer);

    expect(
      recording.upserts.any((t) => t.status == TransferStatus.cancelled),
      isTrue,
    );
    // The server actually cancelled the pending transfer and dropped staging.
    expect(
      Directory('$downloadDir/.staging/${manifest.transferId}').existsSync(),
      isFalse,
    );
  });
}
