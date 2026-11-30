import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/crypto/certificate_manager.dart';
import 'package:wishare/core/models/manifest.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/network/protocol.dart';
import 'package:wishare/core/network/transfer_coordinator.dart';
import 'package:wishare/core/network/wishare_client.dart';
import 'package:wishare/core/network/wishare_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  test(
    'pairs over TLS and transfers a folder with checksum verification',
    () async {
      SharedPreferences.setMockInitialValues({});
      final temp = await Directory.systemTemp.createTemp('wishare-e2e-');
      final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
      final sourceDir = Directory(
        '${temp.path}${Platform.pathSeparator}source',
      );
      await Directory('${sourceDir.path}/nested').create(recursive: true);
      await File('${sourceDir.path}/root.txt').writeAsString('root contents');
      await File('${sourceDir.path}/nested/deep.txt')
          .writeAsString('nested contents');

      final manager = CertificateManager(await SharedPreferences.getInstance());
      final identity = await manager.generate(name: 'Receiver');

      final server = WishareServer(
        identity: identity,
        downloadDirectory: downloadDir,
      );
      final pin = server.generatePin();
      await server.start(port: 0);
      final testPort = server.port;
      addTearDown(() async {
        await server.dispose();
        temp.deleteSync(recursive: true);
      });

      final settings = AppSettings.initial(downloadDir);
      final coordinator = TransferCoordinator(settings);
      final senderIdentity = await CertificateManager.create(name: 'Sender');
      final entries = await coordinator.collect([sourceDir.path]);
      final manifest = await coordinator.buildManifest(
        entries: entries,
        identity: senderIdentity,
        transferId: 'e2e-transfer',
      );

      final observedFingerprint = await WishareClient.fetchFingerprint(
        '127.0.0.1',
        testPort,
      );
      expect(observedFingerprint, identity.fingerprint);

      final client = WishareClient(
        host: '127.0.0.1',
        port: testPort,
        expectedFingerprint: identity.fingerprint,
      );
      await client.pair(id: senderIdentity.id, name: 'Sender', pin: pin);
      await client.sendManifest(manifest);
      server.accept(manifest.transferId, downloadDir);
      await client.waitForAccept(manifest.transferId);

      await coordinator.send(
        client: client,
        manifest: manifest,
        entries: entries,
        onProgress: (bytes, speed) {},
      );

      final root = File('$downloadDir/${entries.first.relativePath}/root.txt');
      final nested = File(
        '$downloadDir/${entries.first.relativePath}/nested/deep.txt',
      );
      expect(root.existsSync(), isTrue);
      expect(nested.existsSync(), isTrue);
      expect(root.readAsStringSync(), 'root contents');
      expect(nested.readAsStringSync(), 'nested contents');
    },
  );
  test(
    'cancel removes staging files and reports a cancelled transfer',
    () async {
      SharedPreferences.setMockInitialValues({});
      final temp = await Directory.systemTemp.createTemp('wishare-cancel-');
      final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
      await File('${temp.path}/payload.txt').writeAsString('payload');

      final manager = CertificateManager(await SharedPreferences.getInstance());
      final identity = await manager.generate(name: 'Receiver');
      final server = WishareServer(
        identity: identity,
        downloadDirectory: downloadDir,
      );
      final pin = server.generatePin();
      await server.start(port: 0);
      final testPort = server.port;
      addTearDown(() async {
        await server.dispose();
        temp.deleteSync(recursive: true);
      });

      final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
      final sender = await CertificateManager.create(name: 'Sender');
      final entries = await coordinator.collect(['${temp.path}/payload.txt']);
      final manifest = await coordinator.buildManifest(
        entries: entries,
        identity: sender,
        transferId: 'cancel-transfer',
      );

      final client = WishareClient(
        host: '127.0.0.1',
        port: testPort,
        expectedFingerprint: identity.fingerprint,
      );
      await client.pair(id: sender.id, name: 'Sender', pin: pin);

      final cancelled = Completer<Transfer>();
      final subscription = server.updates.listen((transfer) {
        if (transfer.status == TransferStatus.cancelled &&
            !cancelled.isCompleted) {
          cancelled.complete(transfer);
        }
      });
      addTearDown(subscription.cancel);

      await client.sendManifest(manifest);
      server.cancel(manifest.transferId);
      final transfer = await cancelled.future.timeout(
        const Duration(seconds: 5),
      );

      expect(transfer.id, 'cancel-transfer');
      expect(
        Directory('$downloadDir/.staging/${manifest.transferId}').existsSync(),
        isFalse,
      );
    },
  );
  test('resumes an interrupted transfer from the receiver offset', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('wishare-resume-');
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    final source = File('${temp.path}${Platform.pathSeparator}resume.txt');
    final content = Uint8List.fromList(
      List<int>.generate(4096, (index) => index % 256),
    );
    await source.writeAsBytes(content);

    final manager = CertificateManager(await SharedPreferences.getInstance());
    final identity = await manager.generate(name: 'Receiver');
    final server = WishareServer(
      identity: identity,
      downloadDirectory: downloadDir,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    final testPort = server.port;
    addTearDown(() async {
      await server.dispose();
      temp.deleteSync(recursive: true);
    });

    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
    final sender = await CertificateManager.create(name: 'Sender');
    final entries = await coordinator.collect([source.path]);
    final manifest = await coordinator.buildManifest(
      entries: entries,
      identity: sender,
      transferId: 'resume-transfer',
    );
    final relativePath = entries.first.relativePath;

    final client = WishareClient(
      host: '127.0.0.1',
      port: testPort,
      expectedFingerprint: identity.fingerprint,
    );
    await client.pair(id: sender.id, name: 'Sender', pin: pin);
    await client.sendManifest(manifest);
    server.accept(manifest.transferId, downloadDir);
    await client.waitForAccept(manifest.transferId);

    final split = content.length ~/ 2;
    await client.sendChunk(
      transferId: manifest.transferId,
      relativePath: relativePath,
      offset: 0,
      bytes: content.sublist(0, split),
    );

    // Simulate a dropped connection: a fresh client resumes from the offset
    // acknowledged by the receiver.
    final resumed = WishareClient(
      host: '127.0.0.1',
      port: testPort,
      expectedFingerprint: identity.fingerprint,
      senderId: sender.id,
      token: client.token,
      sessionKey: client.sessionKey,
    );
    final status = await resumed.status(
      manifest.transferId,
      relativePath: relativePath,
    );
    expect(status.offset, split);
    await resumed.sendChunk(
      transferId: manifest.transferId,
      relativePath: relativePath,
      offset: status.offset,
      bytes: content.sublist(split),
    );
    await resumed.complete(manifest.transferId);

    expect(File('$downloadDir/$relativePath').readAsBytesSync(), content);
  });

  test('sendChunk exposes the receiver offset on a 409', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('wishare-409-');
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    await File('${temp.path}/chunk.txt').writeAsString('initial payload');

    final manager = CertificateManager(await SharedPreferences.getInstance());
    final identity = await manager.generate(name: 'Receiver');
    final server = WishareServer(
      identity: identity,
      downloadDirectory: downloadDir,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    addTearDown(() async {
      await server.dispose();
      temp.deleteSync(recursive: true);
    });

    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
    final sender = await CertificateManager.create(name: 'Sender');
    final entries = await coordinator.collect(['${temp.path}/chunk.txt']);
    final manifest = TransferManifest(
      transferId: 'offset-409',
      senderId: sender.id,
      senderName: 'Sender',
      rootName: 'chunk.txt',
      entries: [
        TransferFileEntry(relativePath: entries.first.relativePath, size: 16),
      ],
      totalBytes: 1024,
    );
    final client = WishareClient(
      host: '127.0.0.1',
      port: server.port,
      expectedFingerprint: identity.fingerprint,
    );
    await client.pair(id: sender.id, name: 'Sender', pin: pin);
    await client.sendManifest(manifest);
    server.accept(manifest.transferId, downloadDir);
    await client.waitForAccept(manifest.transferId);

    await client.sendChunk(
      transferId: manifest.transferId,
      relativePath: entries.first.relativePath,
      offset: 0,
      bytes: Uint8List.fromList(List<int>.filled(16, 1)),
    );

    expect(
      () => client.sendChunk(
        transferId: manifest.transferId,
        relativePath: entries.first.relativePath,
        offset: 0,
        bytes: Uint8List.fromList(List<int>.filled(16, 2)),
      ),
      throwsA(
        isA<ChunkOffsetMismatchException>().having(
          (error) => error.offset,
          'offset',
          16,
        ),
      ),
    );
  });

  test('sends a file larger than one chunk through the coordinator', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('wishare-large-');
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    final source = File('${temp.path}/large.bin');
    final content = Uint8List.fromList(
      List<int>.generate(
        WiProtocol.chunkSize * 2 + 12345,
        (index) => index % 251,
      ),
    );
    await source.writeAsBytes(content);

    final manager = CertificateManager(await SharedPreferences.getInstance());
    final identity = await manager.generate(name: 'Receiver');
    final server = WishareServer(
      identity: identity,
      downloadDirectory: downloadDir,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    addTearDown(() async {
      await server.dispose();
      temp.deleteSync(recursive: true);
    });

    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
    final sender = await CertificateManager.create(name: 'Sender');
    final entries = await coordinator.collect([source.path]);
    final manifest = await coordinator.buildManifest(
      entries: entries,
      identity: sender,
      transferId: 'large-transfer',
    );
    final client = WishareClient(
      host: '127.0.0.1',
      port: server.port,
      expectedFingerprint: identity.fingerprint,
    );
    await client.pair(id: sender.id, name: 'Sender', pin: pin);
    await client.sendManifest(manifest);
    server.accept(manifest.transferId, downloadDir);
    await client.waitForAccept(manifest.transferId);

    final progress = <int>[];
    await coordinator.send(
      client: client,
      manifest: manifest,
      entries: entries,
      onProgress: (bytes, speed) => progress.add(bytes),
    );

    final received = File('$downloadDir/${entries.first.relativePath}');
    expect(received.existsSync(), isTrue);
    expect(await received.length(), content.length);
    expect(await received.readAsBytes(), content);
    expect(progress.isNotEmpty, isTrue);
    expect(progress.last, content.length);
  });

  test(
    'a paused sender stops between chunks and resumes at the same offset',
    () async {
      SharedPreferences.setMockInitialValues({});
      final temp = await Directory.systemTemp.createTemp('wishare-pause-');
      final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
      final source = File('${temp.path}${Platform.pathSeparator}large.bin');
      final content = Uint8List.fromList(
        List<int>.generate(
          WiProtocol.chunkSize * 2 + 12345,
          (index) => index % 251,
        ),
      );
      await source.writeAsBytes(content);

      final manager = CertificateManager(await SharedPreferences.getInstance());
      final identity = await manager.generate(name: 'Receiver');
      final server = WishareServer(
        identity: identity,
        downloadDirectory: downloadDir,
      );
      final pin = server.generatePin();
      await server.start(port: 0);
      addTearDown(() async {
        await server.dispose();
        temp.deleteSync(recursive: true);
      });

      final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
      final sender = await CertificateManager.create(name: 'Sender');
      final entries = await coordinator.collect([source.path]);
      final manifest = await coordinator.buildManifest(
        entries: entries,
        identity: sender,
        transferId: 'pause-transfer',
      );
      final client = WishareClient(
        host: '127.0.0.1',
        port: server.port,
        expectedFingerprint: identity.fingerprint,
      );
      addTearDown(client.dispose);
      await client.pair(id: sender.id, name: 'Sender', pin: pin);
      await client.sendManifest(manifest);
      server.accept(manifest.transferId, downloadDir);
      await client.waitForAccept(manifest.transferId);

      final paused = Completer<void>();
      var chunksAllowed = 0;
      final progress = <int>[];
      final sending = coordinator.send(
        client: client,
        manifest: manifest,
        entries: entries,
        onProgress: (bytes, _) => progress.add(bytes),
        waitBeforeChunk: () {
          // Let the first chunk through, then hold the sender paused.
          if (chunksAllowed++ == 0) return Future<void>.value();
          return paused.future;
        },
      );

      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(progress.length, 1, reason: 'the second chunk must be held');
      paused.complete();
      await sending;

      final received = File('$downloadDir/${entries.first.relativePath}');
      expect(await received.readAsBytes(), content);
      expect(progress.last, content.length);
    },
  );

  test(
    'receiver pause holds chunks and resumes from the staged bytes',
    () async {
      SharedPreferences.setMockInitialValues({});
      final temp = await Directory.systemTemp.createTemp('wishare-rpause-');
      final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
      final source = File('${temp.path}${Platform.pathSeparator}large.bin');
      final content = Uint8List.fromList(
        List<int>.generate(
          WiProtocol.chunkSize * 2 + 12345,
          (index) => index % 251,
        ),
      );
      await source.writeAsBytes(content);

      final manager = CertificateManager(await SharedPreferences.getInstance());
      final identity = await manager.generate(name: 'Receiver');
      final server = WishareServer(
        identity: identity,
        downloadDirectory: downloadDir,
      );
      final pin = server.generatePin();
      await server.start(port: 0);
      addTearDown(() async {
        await server.dispose();
        temp.deleteSync(recursive: true);
      });

      final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
      final sender = await CertificateManager.create(name: 'Sender');
      final entries = await coordinator.collect([source.path]);
      const transferId = 'receiver-pause-transfer';
      final manifest = await coordinator.buildManifest(
        entries: entries,
        identity: sender,
        transferId: transferId,
      );
      final client = WishareClient(
        host: '127.0.0.1',
        port: server.port,
        expectedFingerprint: identity.fingerprint,
      );
      addTearDown(client.dispose);
      await client.pair(id: sender.id, name: 'Sender', pin: pin);
      await client.sendManifest(manifest);
      server.accept(transferId, downloadDir);
      await client.waitForAccept(transferId);

      // The receiver pauses before the sender starts; the first chunk request
      // is held open, so no bytes are staged until it resumes.
      server.setPaused(transferId, true);
      final progress = <int>[];
      final sending = coordinator.send(
        client: client,
        manifest: manifest,
        entries: entries,
        onProgress: (bytes, _) => progress.add(bytes),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect((await client.status(transferId)).paused, isTrue);
      expect(progress, isEmpty, reason: 'a paused receiver writes no chunks');

      server.setPaused(transferId, false);
      await sending;

      final received = File('$downloadDir/${entries.first.relativePath}');
      expect(await received.readAsBytes(), content);
      expect(progress.last, content.length);
    },
  );

  test('cancelling a paused transfer releases the held chunk', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp(
      'wishare-rpause-cancel-',
    );
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    final source = File('${temp.path}${Platform.pathSeparator}large.bin');
    await source.writeAsBytes(
      Uint8List.fromList(
        List<int>.generate(WiProtocol.chunkSize + 1, (index) => index % 251),
      ),
    );

    final manager = CertificateManager(await SharedPreferences.getInstance());
    final identity = await manager.generate(name: 'Receiver');
    final server = WishareServer(
      identity: identity,
      downloadDirectory: downloadDir,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    addTearDown(() async {
      await server.dispose();
      temp.deleteSync(recursive: true);
    });

    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
    final sender = await CertificateManager.create(name: 'Sender');
    final entries = await coordinator.collect([source.path]);
    const transferId = 'paused-cancel-transfer';
    final manifest = await coordinator.buildManifest(
      entries: entries,
      identity: sender,
      transferId: transferId,
    );
    final client = WishareClient(
      host: '127.0.0.1',
      port: server.port,
      expectedFingerprint: identity.fingerprint,
    );
    addTearDown(client.dispose);
    await client.pair(id: sender.id, name: 'Sender', pin: pin);
    await client.sendManifest(manifest);
    server.accept(transferId, downloadDir);
    await client.waitForAccept(transferId);

    server.setPaused(transferId, true);
    final sending = coordinator.send(
      client: client,
      manifest: manifest,
      entries: entries,
      onProgress: (_, _) {},
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
    server.cancel(transferId);

    // The held request must be released with an error, never hang forever.
    await expectLater(sending, throwsA(isA<HttpException>()));
  });

  test('auto-accept admits only already-paired senders', () async {
    SharedPreferences.setMockInitialValues({});
    final temp = await Directory.systemTemp.createTemp('wishare-autoaccept-');
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    final source = File('${temp.path}${Platform.pathSeparator}note.txt');
    await source.writeAsString('paired sender');
    addTearDown(() => temp.deleteSync(recursive: true));

    final manager = CertificateManager(await SharedPreferences.getInstance());
    final identity = await manager.generate(name: 'Receiver');
    final server = WishareServer(
      identity: identity,
      downloadDirectory: downloadDir,
      autoAcceptPaired: true,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    addTearDown(server.dispose);

    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
    final sender = await CertificateManager.create(name: 'Sender');
    final entries = await coordinator.collect([source.path]);
    const transferId = 'auto-accept-transfer';
    final manifest = await coordinator.buildManifest(
      entries: entries,
      identity: sender,
      transferId: transferId,
    );
    final client = WishareClient(
      host: '127.0.0.1',
      port: server.port,
      expectedFingerprint: identity.fingerprint,
    );
    addTearDown(client.dispose);
    await client.pair(id: sender.id, name: 'Sender', pin: pin);
    await client.sendManifest(manifest);

    // No explicit accept() call: the paired sender is admitted immediately.
    expect((await client.status(transferId)).accepted, isTrue);
    await coordinator.send(
      client: client,
      manifest: manifest,
      entries: entries,
      onProgress: (_, _) {},
    );
    expect(
      File('$downloadDir/${entries.first.relativePath}').readAsStringSync(),
      'paired sender',
    );
  });

  test('transfers over the actual LAN address, not only loopback', () async {
    SharedPreferences.setMockInitialValues({});
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    if (interfaces.isEmpty || interfaces.first.addresses.isEmpty) {
      return; // No LAN interface in this environment.
    }
    final host = interfaces.first.addresses.first.address;
    final temp = await Directory.systemTemp.createTemp('wishare-lan-');
    final downloadDir = '${temp.path}${Platform.pathSeparator}downloads';
    final source = File('${temp.path}${Platform.pathSeparator}lan.txt');
    await source.writeAsString('over the LAN');

    final manager = CertificateManager(await SharedPreferences.getInstance());
    final identity = await manager.generate(name: 'Receiver');
    final server = WishareServer(
      identity: identity,
      downloadDirectory: downloadDir,
    );
    final pin = server.generatePin();
    await server.start(port: 0);
    final testPort = server.port;
    addTearDown(() async {
      await server.dispose();
      temp.deleteSync(recursive: true);
    });

    final coordinator = TransferCoordinator(AppSettings.initial(downloadDir));
    final sender = await CertificateManager.create(name: 'Sender');
    final entries = await coordinator.collect([source.path]);
    final manifest = await coordinator.buildManifest(
      entries: entries,
      identity: sender,
      transferId: 'lan-transfer',
    );
    final client = WishareClient(
      host: host,
      port: testPort,
      expectedFingerprint: identity.fingerprint,
    );
    await client.pair(id: sender.id, name: 'Sender', pin: pin);
    await client.sendManifest(manifest);
    server.accept(manifest.transferId, downloadDir);
    await client.waitForAccept(manifest.transferId);
    await coordinator.send(
      client: client,
      manifest: manifest,
      entries: entries,
      onProgress: (transferred, speed) {},
    );

    expect(
      File('$downloadDir/${entries.first.relativePath}').readAsStringSync(),
      'over the LAN',
    );
  });
}
