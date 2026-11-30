import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/features/transfer/receive_screen.dart';
import 'package:wishare/features/transfer/send_screen.dart';
import 'package:wishare/features/transfer/transfers_screen.dart';
import 'package:wishare/l10n/app_localizations.dart';

ThemeData _theme({
  Brightness brightness = Brightness.light,
  WiContrast contrast = WiContrast.standard,
}) => WishareTheme.build(
  WishareTheme.baseline(brightness),
  contrast: contrast,
  reduceMotion: true,
);

class _Transfers extends TransfersController {
  _Transfers(this.items);

  final List<Transfer> items;

  @override
  Future<List<Transfer>> build() async => items;
}

Widget _host(
  Widget child, {
  Brightness brightness = Brightness.light,
  WiContrast contrast = WiContrast.standard,
  TextDirection textDirection = TextDirection.ltr,
  Locale? locale,
}) => MaterialApp(
  theme: _theme(brightness: brightness, contrast: contrast),
  locale: locale,
  localizationsDelegates: locale == null
      ? null
      : const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Directionality(
    textDirection: textDirection,
    child: Scaffold(body: child),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  setUp(() {
    final binding = TestWidgetsFlutterBinding.instance;
    binding.platformDispatcher.textScaleFactorTestValue = 1.0;
    binding.platformDispatcher.platformBrightnessTestValue = Brightness.light;
  });

  testWidgets('Send empty state golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(child: _host(const SendScreen())));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SendScreen),
      matchesGoldenFile('goldens/send_empty.png'),
    );
  });

  testWidgets('Receive empty state golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(child: _host(const ReceiveScreen())));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ReceiveScreen),
      matchesGoldenFile('goldens/receive_empty.png'),
    );
  });

  testWidgets('History with a completed transfer golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final transfer = Transfer(
      id: 'history-golden',
      direction: TransferDirection.incoming,
      peerId: 'peer-1',
      peerName: 'Phone',
      files: const [TransferFileEntry(relativePath: 'photo.jpg', size: 1024)],
      totalBytes: 1024,
      transferredBytes: 1024,
      createdAt: DateTime(2026, 1, 2, 3, 4),
      status: TransferStatus.completed,
      finishedAt: DateTime(2026, 1, 2, 3, 4, 5),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transfersProvider.overrideWith(() => _Transfers([transfer])),
        ],
        child: _host(const HistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(HistoryScreen),
      matchesGoldenFile('goldens/history_completed.png'),
    );
  });

  testWidgets('Send empty state dark golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: _host(const SendScreen(), brightness: Brightness.dark),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SendScreen),
      matchesGoldenFile('goldens/send_empty_dark.png'),
    );
  });

  testWidgets('Send empty state high contrast golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: _host(const SendScreen(), contrast: WiContrast.high),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SendScreen),
      matchesGoldenFile('goldens/send_empty_high_contrast.png'),
    );
  });

  testWidgets('Send empty state Arabic golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: _host(
          const SendScreen(),
          locale: const Locale('ar'),
          textDirection: TextDirection.rtl,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SendScreen),
      matchesGoldenFile('goldens/send_empty_ar.png'),
    );
  });

  testWidgets('Send empty state Spanish golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: _host(
          const SendScreen(),
          locale: const Locale('es'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SendScreen),
      matchesGoldenFile('goldens/send_empty_es.png'),
    );
  });

  testWidgets('Receive empty state RTL golden', (tester) async {
    tester.view.physicalSize = const Size(400, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: _host(const ReceiveScreen(), textDirection: TextDirection.rtl),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ReceiveScreen),
      matchesGoldenFile('goldens/receive_empty_rtl.png'),
    );
  });
}
