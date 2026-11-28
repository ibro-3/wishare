import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../shared/l10n.dart';

/// Local notifications for incoming transfer offers while the app is not in
/// the foreground. My design decision: single high-importance channel,
/// notification only when the offer was not handled on screen.
abstract final class Notifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      if (Platform.isAndroid) {
        const channel = AndroidNotificationChannel(
          'wishare_offers',
          'Incoming transfers',
          description: 'Someone wants to send you files',
          importance: Importance.high,
        );
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(channel);
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
      _initialized = true;
    } on Object {
      // Notifications are optional; the in-app offer sheet is authoritative.
    }
  }

  /// [transferId] makes the notification id stable and unique per offer.
  /// It is optional so older positional call sites keep working.
  static Future<void> showIncomingOffer(
    String sender,
    int itemCount, {
    String? transferId,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: (transferId == null || transferId.isEmpty)
            ? itemCount.hashCode
            : transferId.hashCode,
        title: currentL10n.notificationIncoming(sender),
        body: currentL10n.notificationBody(itemCount),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'wishare_offers',
            currentL10n.notificationChannelName,
            channelDescription: currentL10n.notificationChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: '/receive',
      );
    } on Object {
      // Never let a notification failure interrupt discovery.
    }
  }
}

/// Tracks app lifecycle so offers can be notified only when backgrounded.
class AppLifecycle extends WidgetsBindingObserver {
  static final ValueNotifier<AppLifecycleState> state = ValueNotifier(
    AppLifecycleState.resumed,
  );

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AppLifecycle.state.value = state;
  }
}
