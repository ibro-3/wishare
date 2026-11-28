import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wishare/app.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/shared/widgets/content_width.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final theme = WishareTheme.build(
    WishareTheme.baseline(Brightness.light),
    contrast: WiContrast.standard,
    reduceMotion: true,
  );

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
  }

  testWidgets('compact windows keep the bottom bar and cap content', (
    tester,
  ) async {
    await pumpAt(tester, const Size(400, 800));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(
      tester.widget<WiContentWidth>(find.byType(WiContentWidth)).maxWidth,
      960,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('medium and wide windows switch to the rail', (tester) async {
    await pumpAt(tester, const Size(800, 900));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FixedSettingsController extends SettingsController {
  @override
  Future<AppSettings> build() async =>
      AppSettings.initial('/tmp/wishare')
          .copyWith(discoveryEnabled: false, broadcastEnabled: false);
}
