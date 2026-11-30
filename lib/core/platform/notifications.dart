import 'dart:async';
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

  /// Set by main() so a tapped offer notification opens the Receive tab.
  static void Function(String? payload)? onNotificationTap;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) {
          // A tapped offer is no longer pending; clear it and open the tab.
          if (response.id != null) {
            unawaited(_plugin.cancel(id: response.id!));
          }
          onNotificationTap?.call(response.payload);
        },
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

  /// Clear the notification for one offer handled in the UI.
  static Future<void> cancelOffer(String transferId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: transferId.hashCode);
    } on Object {
      // A stale notification id must not block accepting a transfer.
    }
  }

  /// Clear all still-pending offer notifications, e.g. when returning to the
  /// foreground where the offers are visible on screen.
  static Future<void> cancelAllOffers() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } on Object {
      // Notifications are optional.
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
    if (state == AppLifecycleState.resumed) {
      // The offers are visible again; their notifications are now redundant.
      unawaited(Notifications.cancelAllOffers());
    }
  }
}
