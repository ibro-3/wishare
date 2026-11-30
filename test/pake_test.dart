import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/crypto/certificate_manager.dart';
import 'package:wishare/core/crypto/pake.dart';
import 'package:wishare/core/network/protocol.dart';
import 'package:wishare/core/network/wishare_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  const pin = '123456';
  const deviceId = 'sender-device';

  test('SRP-6a client and server agree on a session key', () {
    final verifier = WiPake.createVerifier(pin);
    final server = WiPake.newServer(verifier.verifier);
    final client = WiPake.newClient();

    final A = client.generateClientCredentials(
      verifier.salt,
      WiPake.identity,
      utf8.encode(pin),
    )!;
    final B = server.generateServerCredentials()!;
    client.calculateSecret(B);
    server.calculateSecret(A);

    final m1 = client.calculateClientEvidenceMessage()!;
    expect(server.verifyClientEvidenceMessage(m1), isTrue);

    final m2 = server.calculateServerEvidenceMessage()!;
    expect(client.verifyServerEvidenceMessage(m2), isTrue);

    final clientKey = WiPake.sessionKey(client.calculateSessionKey()!);
    final serverKey = WiPake.sessionKey(server.calculateSessionKey()!);
    expect(clientKey, equals(serverKey));

    final proof = WiPake.proof(clientKey, 'a-token');
    expect(WiPake.proofMatches(proof, proof), isTrue);
    expect(WiPake.proofMatches(proof, 'wrong'), isFalse);
  });

  test('a wrong PIN fails client evidence verification', () {
    final verifier = WiPake.createVerifier(pin);
    final server = WiPake.newServer(verifier.verifier);
    final client = WiPake.newClient();

    final A = client.generateClientCredentials(
      verifier.salt,
      WiPake.identity,
      utf8.encode('654321'), // wrong PIN
    )!;
    final B = server.generateServerCredentials()!;
    client.calculateSecret(B);
    server.calculateSecret(A);

    final m1 = client.calculateClientEvidenceMessage()!;
    expect(server.verifyClientEvidenceMessage(m1), isFalse);
  });

  group('server PAKE exchange', () {
    late Directory temp;
    late WishareServer server;
    late int port;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      temp = await Directory.systemTemp.createTemp('wishare-pake-');
      final identity = await CertificateManager.create(name: 'Receiver');
      server = WishareServer(
        identity: identity,
        downloadDirectory: '${temp.path}${Platform.pathSeparator}downloads',
      );
      await server.start(port: 0);
      port = server.port;
    });

    tearDown(() async {
      await server.dispose();
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    HttpClient makeClient() => HttpClient()
      ..connectionTimeout = WiProtocol.requestTimeout
      ..badCertificateCallback = (_, _, _) => true;

    Future<({int status, Map<String, dynamic> body})> post(
      String path,
      Map<String, dynamic> body, {
      Map<String, String> headers = const {},
    }) async {
      final request = await makeClient().postUrl(
        Uri(
          scheme: WiProtocol.scheme,
          host: '127.0.0.1',
          port: port,
          path: path,
        ),
      );
      for (final entry in headers.entries) {
        request.headers.set(entry.key, entry.value);
      }
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      return (
        status: response.statusCode,
        body: text.isEmpty
            ? const <String, dynamic>{}
            : jsonDecode(text) as Map<String, dynamic>,
      );
    }

    Future<({int status, Map<String, dynamic> body})> get(
      String path, {
      Map<String, String> headers = const {},
    }) async {
      final request = await makeClient().getUrl(
        Uri(
          scheme: WiProtocol.scheme,
          host: '127.0.0.1',
          port: port,
          path: path,
        ),
      );
      for (final entry in headers.entries) {
        request.headers.set(entry.key, entry.value);
      }
      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      return (
        status: response.statusCode,
        body: text.isEmpty
            ? const <String, dynamic>{}
            : jsonDecode(text) as Map<String, dynamic>,
      );
    }

    Future<({String token, List<int> key})> pakePair(String pin) async {
      final challenge = await get('/pair-challenge');
      expect(challenge.status, 200);

      final client = WiPake.newClient();
      final A = client.generateClientCredentials(
        WiPake.decodeHex(challenge.body['salt'] as String),
        WiPake.identity,
        utf8.encode(pin),
      )!;
      final B = WiPake.parsePublic(challenge.body['B'] as String);
      client.calculateSecret(B);
      final m1 = client.calculateClientEvidenceMessage()!;

      final result = await post('/pair', {
        'id': deviceId,
        'name': 'Sender',
        'sid': challenge.body['sid'],
        'A': WiPake.encodePublic(A),
        'M1': WiPake.encodePublic(m1),
      });
      expect(result.status, 200);
      final m2 = WiPake.parsePublic(result.body['M2'] as String);
      expect(client.verifyServerEvidenceMessage(m2), isTrue);
      return (
        token: result.body['token'] as String,
        key: WiPake.sessionKey(client.calculateSessionKey()!),
      );
    }

    test('PAKE pairing issues a token bound to the session key', () async {
      final generatedPin = server.generatePin();
      final paired = await pakePair(generatedPin);

      // Without a proof the paired token is useless.
      final noProof = await post(
        '/cancel',
        {'transferId': 'any-transfer', 'action': 'cancel'},
        headers: {
          WiProtocol.headerDeviceId: deviceId,
          WiProtocol.headerToken: paired.token,
        },
      );
      expect(noProof.status, 401);

      // A valid proof authenticates the request.
      final withProof = await post(
        '/cancel',
        {'transferId': 'any-transfer', 'action': 'cancel'},
        headers: {
          WiProtocol.headerDeviceId: deviceId,
          WiProtocol.headerToken: paired.token,
          WiProtocol.headerProof: WiPake.proof(paired.key, paired.token),
        },
      );
      expect(withProof.status, isNot(401));
    });

    test('a wrong PIN cannot complete PAKE pairing', () async {
      server.generatePin();
      final challenge = await get('/pair-challenge');
      final client = WiPake.newClient();
      final A = client.generateClientCredentials(
        WiPake.decodeHex(challenge.body['salt'] as String),
        WiPake.identity,
        utf8.encode('wrong-pin'),
      )!;
      final B = WiPake.parsePublic(challenge.body['B'] as String);
      client.calculateSecret(B);
      final m1 = client.calculateClientEvidenceMessage()!;

      final result = await post('/pair', {
        'id': deviceId,
        'name': 'Sender',
        'sid': challenge.body['sid'],
        'A': WiPake.encodePublic(A),
        'M1': WiPake.encodePublic(m1),
      });
      expect(result.status, 403);
    });

    test(
      '/info advertises PAKE capability only while a PIN is active',
      () async {
        final before = await get('/info');
        expect(before.body['pake'], isFalse);
        server.generatePin();
        final after = await get('/info');
        expect(after.body['pake'], isTrue);
      },
    );
  });
}
