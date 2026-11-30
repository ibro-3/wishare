import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/features/settings/settings_screen.dart';
import 'package:wishare/features/transfer/receive_screen.dart';
import 'package:wishare/features/transfer/send_screen.dart';
import 'package:wishare/features/transfer/transfers_screen.dart';

class _Settings extends SettingsController {
  @override
  Future<AppSettings> build() async => AppSettings.initial('/tmp/wishare');
}

class _Transfers extends TransfersController {
  @override
  Future<List<Transfer>> build() async => [
    Transfer(
      id: 't1',
      direction: TransferDirection.incoming,
      peerId: 'p1',
      peerName: 'Living room PC',
      files: const [TransferFileEntry(relativePath: 'photo.jpg', size: 100)],
      totalBytes: 100,
      createdAt: DateTime.now(),
      status: TransferStatus.completed,
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final theme = WishareTheme.build(
    WishareTheme.baseline(Brightness.light),
    contrast: WiContrast.standard,
    reduceMotion: true,
  );

  Future<void> pumpScaled(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _Settings()),
          transfersProvider.overrideWith(() => _Transfers()),
        ],
        child: MaterialApp(
          theme: theme,
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(400, 800),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(body: child),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final entry in {
    'send': const SendScreen(),
    'receive': const ReceiveScreen(),
    'history': const HistoryScreen(),
    'settings': const SettingsScreen(),
  }.entries) {
    testWidgets('${entry.key} handles 200% text scaling', (tester) async {
      await pumpScaled(tester, entry.value);
      expect(tester.takeException(), isNull);
    });
  }
}
