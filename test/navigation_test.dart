import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/app.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/network/protocol.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_motion.dart';
import 'package:wishare/core/theme/wishare_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sub-flows push above the shell and back restores the tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    addTearDown(() => appRouter.go('/send'));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    // History is now a top-level destination inside the same shell.
    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);

    appRouter.go('/send');
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    // Returning from Settings lands on the tab the user was on.
    appRouter.go('/receive');
    await tester.pumpAndSettle();
    appRouter.push('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(find.byType(NavigationBar, skipOffstage: false), findsOneWidget);

    appRouter.pop();
    await tester.pumpAndSettle();
    expect(find.text('Receive'), findsWidgets);
  });

  testWidgets('a settings deep link selects the requested section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => appRouter.go('/send'));
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();
    appRouter.go('/settings?section=appearance');
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      2,
    );
  });

  testWidgets('the scanner can open the QR generator for the other device', (
    tester,
  ) async {
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    addTearDown(() => appRouter.go('/send'));
    await tester.pumpWidget(
      ProviderScope(
        // path_provider is unavailable on the Linux test host.
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    appRouter.go('/scan');
    await tester.pumpAndSettle();
    expect(find.text('Scan pairing code'), findsWidgets);

    await tester.tap(find.byTooltip('Show my code'));
    await tester.pumpAndSettle();
    expect(find.text('Show pairing code'), findsWidgets);
    // The scanner is now underneath the pushed generator page.
    expect(find.byTooltip('Show my code'), findsNothing);
  });

  testWidgets('uses a navigation rail at medium widths', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => appRouter.go('/send'));

    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  test('pairing URIs keep every field when re-encoded for /scan', () {
    const fp =
        'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
    final payload = PairingPayload.fromUri(
      Uri.parse(
        'wishare://pair?host=192.168.1.10&port=45821&name=Desk&pin=123456&fp=$fp',
      ),
    );
    final target = Uri(
      path: '/scan',
      queryParameters: {
        'host': payload.host,
        'port': '${payload.port}',
        'name': payload.name,
        'pin': payload.pin,
        'fp': payload.fingerprint,
      },
    );
    expect(target.path, '/scan');
    expect(target.queryParameters['host'], '192.168.1.10');
    expect(target.queryParameters['port'], '45821');
    expect(target.queryParameters['name'], 'Desk');
    expect(target.queryParameters['pin'], '123456');
    expect(target.queryParameters['fp'], fp);
    expect(
      () => PairingPayload.fromUri(Uri.parse('wishare://pair?host=')),
      throwsFormatException,
    );
  });

  testWidgets('a pairing link prefills the manual pairing form', (
    tester,
  ) async {
    const fingerprint =
        'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    addTearDown(() => appRouter.go('/send'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    appRouter.go(
      '/scan?host=192.168.1.10&port=45821&name=Desk&pin=123456&fp=$fingerprint',
    );
    await tester.pumpAndSettle();

    final fields = tester
        .widgetList<TextField>(find.byType(TextField))
        .toList();
    expect(fields[0].controller!.text, '192.168.1.10');
    expect(fields[1].controller!.text, '45821');
    expect(fields[2].controller!.text, '123456');
    expect(fields[3].controller!.text, fingerprint);
  });

  testWidgets('unknown routes show a recoverable error page', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    addTearDown(() => appRouter.go('/send'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    appRouter.go('/not-a-real-page');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsWidgets);

    await tester.tap(find.text('Go to Send'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('transfer details are reachable as a route', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => appRouter.go('/send'));
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    appRouter.go('/history/transfer-1');
    await tester.pumpAndSettle();
    expect(find.text('Transfer details'), findsWidgets);
    expect(find.byType(NavigationBar, skipOffstage: false), findsOneWidget);

    appRouter.pop();
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);
  });

  testWidgets('the Pair FAB opens a menu with all pairing paths', (
    tester,
  ) async {
    addTearDown(() => appRouter.go('/send'));
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Scan a code'), findsOneWidget);
    expect(find.text('Show my code'), findsOneWidget);
    expect(find.text('Enter details manually'), findsOneWidget);

    await tester.tap(find.text('Show my code'));
    await tester.pumpAndSettle();
    expect(find.text('Show pairing code'), findsWidgets);
  });

  testWidgets('top-level fade waits for the outgoing screen', (tester) async {
    Widget build(double value, AnimationStatus status) => Directionality(
      textDirection: TextDirection.ltr,
      child: WiTopLevelFade(
        animation: _StoppedAnimation(value, status),
        child: const SizedBox.expand(),
      ),
    );

    // First half of the forward timeline: incoming is fully hidden.
    await tester.pumpWidget(build(0.25, AnimationStatus.forward));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

    // End of the forward timeline: incoming is fully visible.
    await tester.pumpWidget(build(1, AnimationStatus.completed));
    expect(
      tester.widget<Opacity>(find.byType(Opacity)).opacity,
      closeTo(1, 0.001),
    );

    // Reverse: the outgoing screen fades out during the first half.
    await tester.pumpWidget(build(0.75, AnimationStatus.reverse));
    final reversing = tester.widget<Opacity>(find.byType(Opacity)).opacity;
    expect(reversing, greaterThan(0));
    expect(reversing, lessThan(1));

    await tester.pumpWidget(build(0.5, AnimationStatus.reverse));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);
  });

  testWidgets('the Pair FAB label uses emphasized title medium', (
    tester,
  ) async {
    addTearDown(() => appRouter.go('/send'));
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    // The FAB supplies its label style through DefaultTextStyle rather than
    // an explicit Text.style, so read the effective inherited style.
    final style = DefaultTextStyle.of(
      tester.element(
        find.descendant(
          of: find.byType(FloatingActionButton),
          matching: find.text('Pair'),
        ),
      ),
    ).style;
    // From M3: small extended FAB label is `title medium`; the emphasized
    // token is Bold with 0.15sp tracking (same size and line height).
    expect(style.fontWeight, FontWeight.w700);
    expect(style.letterSpacing, 0.15);
    expect(style.fontSize, 16);
  });

  testWidgets('keyboard shortcuts switch top-level destinations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => appRouter.go('/send'));
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    // Ctrl+2 -> Receive, Ctrl+3 -> History, matching the documented shortcuts.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();
    expect(find.text('Receive'), findsWidgets);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);
  });
  testWidgets('Ctrl+P opens pairing', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => appRouter.go('/send'));
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp.router(routerConfig: appRouter, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();

    expect(appRouter.state.uri.path, '/pair');
  });
}

class _FixedSettingsController extends SettingsController {
  @override
  Future<AppSettings> build() async =>
      AppSettings.initial('/tmp/wishare')
          .copyWith(discoveryEnabled: false, broadcastEnabled: false);
}

class _StoppedAnimation extends AlwaysStoppedAnimation<double> {
  const _StoppedAnimation(super.value, this.statusOverride);

  final AnimationStatus statusOverride;

  @override
  AnimationStatus get status => statusOverride;
}
