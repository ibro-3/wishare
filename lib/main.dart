// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart' show initializeDateFormatting;
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';
import 'package:windows_single_instance/windows_single_instance.dart';

import 'app.dart';
import 'core/platform/android_background.dart';
import 'core/platform/desktop_platform.dart';
import 'core/platform/notifications.dart';
import 'core/platform/pairing_links.dart';
import 'core/platform/share_intent.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  DesktopPlatform.openRoute = (route) => appRouter.go(route);
  // History date headings format with the active locale; initialise the data
  // for every supported locale instead of relying on the delegate to do it.
  for (final locale in const ['en', 'es', 'ar']) {
    await initializeDateFormatting(locale);
  }
  await DesktopPlatform.initialize();
  await AndroidBackground.initialize();
  if (Platform.isWindows) {
    await WindowsSingleInstance.ensureSingleInstance(
      const [],
      'wishare_single_instance',
      onSecondWindow: (_) {
        windowManager.show();
        windowManager.focus();
      },
    );
  }
  WidgetsBinding.instance.addObserver(AppLifecycle());
  Notifications.onNotificationTap = (payload) {
    final path = Uri.tryParse(payload ?? '')?.path;
    if (path != null && path.startsWith('/')) {
      // Ignore the transfer id query: a plain tap just opens the Receive tab.
      appRouter.go(path);
    }
  };
  await Notifications.initialize();
  ShareIntents.onFiles = (_) => appRouter.goNamed('send');
  runApp(const ProviderScope(child: WishareApp()));
  await PairingLinks(appRouter).initialize();
  await ShareIntents.initialize();
}
