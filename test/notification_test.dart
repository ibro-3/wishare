import 'package:flutter_test/flutter_test.dart';
import 'package:wishare/core/platform/notifications.dart';

void main() {
  test(
    'offer payload round-trips the transfer id for notification actions',
    () {
      const id = 'transfer-42';
      final payload = Notifications.offerPayload(id);

      expect(payload, '/receive?id=transfer-42');
      expect(Notifications.transferIdFromPayload(payload), id);
      expect(Notifications.transferIdFromPayload('/receive'), isNull);
      expect(Notifications.transferIdFromPayload('/receive?id='), isNull);
      expect(Notifications.transferIdFromPayload(null), isNull);
    },
  );

  test('accept and decline action ids are distinct', () {
    expect(Notifications.acceptAction, isNot(Notifications.declineAction));
  });
}
