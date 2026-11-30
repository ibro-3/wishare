import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/crypto/certificate_manager.dart';
import 'package:wishare/core/network/protocol.dart';
import 'package:wishare/core/network/wishare_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  late Directory temp;
  late WishareServer server;
  late int port;
  late File shared;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    temp = await Directory.systemTemp.createTemp('wishare-share-');
    shared = File('${temp.path}/report.txt');
    await shared.writeAsString('hello from wishare');
    final identity = await CertificateManager.create(name: 'Sender');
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

  Future<({int status, String body, List<int> bytes})> get(String path) async {
    final raw = Uri.parse(path);
    final request = await makeClient().getUrl(
      Uri(
        scheme: WiProtocol.scheme,
        host: '127.0.0.1',
        port: port,
        path: raw.path,
        queryParameters: raw.queryParameters,
      ),
    );
    final response = await request.close();
    final chunks = await response.toList();
    final bodyBytes = <int>[];
    for (final chunk in chunks) {
      bodyBytes.addAll(chunk);
    }
    return (
      status: response.statusCode,
      body: utf8.decode(bodyBytes),
      bytes: bodyBytes,
    );
  }

  test('share page lists files and streams their bytes', () async {
    final share = server.createShare([
      (relativePath: 'report.txt', absolutePath: shared.path),
    ]);

    final page = await get('/share/${share.id}?code=${share.code}');
    expect(page.status, 200);
    expect(page.body, contains('report.txt'));
    expect(page.body, contains('Wishare'));

    final encoded = Uri.encodeComponent(encodePath('report.txt'));
    final file = await get(
      '/share/${share.id}/file/$encoded?code=${share.code}',
    );
    expect(file.status, 200);
    expect(utf8.decode(file.bytes), 'hello from wishare');
  });

  test('a wrong code is rejected and rate limited', () async {
    final share = server.createShare([
      (relativePath: 'report.txt', absolutePath: shared.path),
    ]);

    for (var i = 0; i < 5; i++) {
      final result = await get('/share/${share.id}?code=wrong');
      expect(result.status, 403);
    }
    // The share is removed after too many attempts.
    final after = await get('/share/${share.id}?code=${share.code}');
    expect(after.status, 404);
  });

  test('unknown shares return 404', () async {
    final result = await get('/share/does-not-exist?code=123456');
    expect(result.status, 404);
  });

  test('a file outside the share cannot be downloaded', () async {
    final share = server.createShare([
      (relativePath: 'report.txt', absolutePath: shared.path),
    ]);
    final other = File('${temp.path}/secret.txt');
    await other.writeAsString('secret');
    final encoded = Uri.encodeComponent(encodePath('secret.txt'));
    final result = await get(
      '/share/${share.id}/file/$encoded?code=${share.code}',
    );
    expect(result.status, 400);
  });
}
