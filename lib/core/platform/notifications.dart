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

  /// Action identifiers sent back by Android notification buttons.
  static const String acceptAction = 'accept';
  static const String declineAction = 'decline';

  /// Set by main() so a tapped offer notification opens the Receive tab.
  static void Function(String? payload)? onNotificationTap;

  /// Set by WishareApp so Accept/Decline notification buttons can reach the
  /// network controller without a BuildContext on the isolate callback.
  static void Function(String transferId, String action)? onOfferAction;

  /// The offer id travels in the payload so a notification action can address
  /// the exact transfer, while a plain tap still opens the Receive tab.
  static String offerPayload(String transferId) => '/receive?id=$transferId';

  static String? transferIdFromPayload(String? payload) {
    if (payload == null) return null;
    final id = Uri.tryParse(payload)?.queryParameters['id'];
    return (id == null || id.isEmpty) ? null : id;
  }

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) {
          // A handled offer is no longer pending; clear its notification.
          if (response.id != null) {
            unawaited(_plugin.cancel(id: response.id!));
          }
          final action = response.actionId;
          if (action == acceptAction || action == declineAction) {
            final transferId = transferIdFromPayload(response.payload);
            if (transferId != null) {
              onOfferAction?.call(transferId, action!);
            }
            return;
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
            actions: [
              AndroidNotificationAction(acceptAction, currentL10n.accept),
              AndroidNotificationAction(declineAction, currentL10n.decline),
            ],
          ),
        ),
        payload: offerPayload(transferId ?? ''),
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
