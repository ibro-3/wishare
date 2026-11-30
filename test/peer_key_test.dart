import 'package:flutter_test/flutter_test.dart';
import 'package:wishare/core/models/peer.dart';

void main() {
  test('PAKE session key survives JSON round-trip', () {
    const key = <int>[1, 2, 3, 250, 251, 252];
    final peer = Peer(
      id: 'peer-1',
      name: 'Desk',
      address: '192.168.1.20',
      port: 45821,
      colorSeed: 0xFF6750A4,
      sessionToken: 'token',
      sessionKey: key,
      trustLevel: TrustLevel.paired,
    );

    final restored = Peer.fromJson(peer.toJson());
    expect(restored.sessionKey, equals(key));
    expect(restored.sessionToken, 'token');
  });

  test('malformed stored key is ignored safely', () {
    final json = {
      'id': 'peer-1',
      'name': 'Desk',
      'address': '192.168.1.20',
      'port': 45821,
      'colorSeed': 0xFF6750A4,
      'sessionKey': '%%%not-base64%%%',
      'trustLevel': 'paired',
    };
    expect(Peer.fromJson(json).sessionKey, isNull);
  });

  test('copyWith preserves the session key', () {
    const key = <int>[9, 8, 7];
    final peer = Peer(
      id: 'peer-1',
      name: 'Desk',
      address: '192.168.1.20',
      port: 45821,
      colorSeed: 0,
      sessionKey: key,
    );
    expect(peer.copyWith(name: 'Other').sessionKey, equals(key));
  });
}
