import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/crypto/certificate_manager.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/network/discovery.dart';
import 'package:wishare/core/network/protocol.dart';
import 'package:wishare/core/network/wishare_server.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/features/devices/pairing_screen.dart';
import 'package:wishare/features/devices/scan_screen.dart';
import 'package:wishare/features/settings/settings_screen.dart';
import 'package:wishare/features/transfer/receive_screen.dart';
import 'package:wishare/features/transfer/transfers_screen.dart';

ThemeData _theme() => WishareTheme.build(
  WishareTheme.baseline(Brightness.light),
  contrast: WiContrast.standard,
  reduceMotion: true,
);

class _FixedSettingsController extends SettingsController {
  @override
  Future<AppSettings> build() async =>
      AppSettings.initial('/tmp/wishare')
          .copyWith(discoveryEnabled: false, broadcastEnabled: false);
}

class _Transfers extends TransfersController {
  _Transfers(this.items);

  final List<Transfer> items;

  @override
  Future<List<Transfer>> build() async => items;
}

class _PairingNetwork extends NetworkController {
  @override
  Future<NetworkState> build() async {
    final identity = await CertificateManager.create(name: 'Receiver');
    return NetworkState(
      server: WishareServer(
        identity: identity,
        downloadDirectory: '/tmp/wishare',
      ),
      discovery: DiscoveryService(
        identity: identity,
        enabled: false,
        broadcast: false,
      ),
      qrPayload: const PairingPayload(
        host: '192.168.1.10',
        port: 45821,
        name: 'Receiver',
        fingerprint:
            'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
        pin: '123456',
      ),
    );
  }
}

Transfer _transfer({
  required TransferStatus status,
  required String peerName,
  TransferDirection direction = TransferDirection.incoming,
}) => Transfer(
  id: 't-${peerName.hashCode}',
  direction: direction,
  peerId: 'peer-${peerName.hashCode}',
  peerName: peerName,
  files: const [TransferFileEntry(relativePath: 'photo.jpg', size: 100)],
  totalBytes: 200,
  transferredBytes: status == TransferStatus.transferring ? 100 : 0,
  speedBytesPerSecond: status == TransferStatus.transferring ? 100 : 0,
  createdAt: DateTime(2026),
  status: status,
);

Future<void> _pumpAt(WidgetTester tester, Widget child, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsProvider.overrideWith(() => _FixedSettingsController()),
      ],
      child: MaterialApp(
        theme: _theme(),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('settings uses a navigation rail at wide widths', (tester) async {
    await _pumpAt(tester, const SettingsScreen(), const Size(1200, 900));

    expect(find.byType(NavigationRail), findsOneWidget);
    // Scope rail destination labels to the NavigationRail itself (headings
    // with the same text also appear in the detail pane).
    final rail = find.byType(NavigationRail);
    expect(
      find.descendant(of: rail, matching: find.text('This device')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('Updates')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('Appearance')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('Sharing')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rail, matching: find.text('Connection help')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings keeps a single pane at compact widths', (tester) async {
    await _pumpAt(tester, const SettingsScreen(), const Size(400, 800));

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Settings'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('receive uses two columns at wide widths', (tester) async {
    final transfers = [
      _transfer(status: TransferStatus.offered, peerName: 'Phone'),
      _transfer(status: TransferStatus.transferring, peerName: 'Laptop'),
    ];

    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
          transfersProvider.overrideWith(() => _Transfers(transfers)),
        ],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: ReceiveScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Waiting for your approval'), findsOneWidget);
    expect(find.text('Receiving now'), findsOneWidget);
    // Both sections should be visible side-by-side without scrolling.
    expect(find.text('From Phone'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings search filters sections', (tester) async {
    await _pumpAt(tester, const SettingsScreen(), const Size(400, 3000));

    final field = find.byType(TextField).first;
    await tester.enterText(field, 'keyboard');
    await tester.pumpAndSettle();

    expect(find.text('Keyboard shortcuts'), findsWidgets);
    expect(find.text('This device'), findsNothing);
    expect(find.text('Appearance'), findsNothing);

    await tester.enterText(field, 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text('No matching settings'), findsOneWidget);
  });

  testWidgets('settings keyword-only search does not show the empty state', (
    tester,
  ) async {
    await _pumpAt(tester, const SettingsScreen(), const Size(400, 3000));

    await tester.enterText(find.byType(TextField).first, 'firewall');
    await tester.pumpAndSettle();

    // "firewall" is a Connection help keyword, not part of any section title.
    expect(find.text('Connection help'), findsWidgets);
    expect(find.text('No matching settings'), findsNothing);
  });

  testWidgets('settings rail jumps to a section and tracks selection', (
    tester,
  ) async {
    await _pumpAt(tester, const SettingsScreen(), const Size(1200, 900));

    final rail = find.byType(NavigationRail);
    await tester.tap(
      find.descendant(of: rail, matching: find.text('Appearance')),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<NavigationRail>(rail).selectedIndex, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings exposes discoverable keyboard shortcuts', (
    tester,
  ) async {
    // Tall viewport so the whole settings list is built and the card is
    // reachable without scrolling (ListView builds children lazily).
    await _pumpAt(tester, const SettingsScreen(), const Size(400, 3000));

    final shortcutTile = find.widgetWithText(ListTile, 'Keyboard shortcuts');
    await tester.ensureVisible(shortcutTile);
    await tester.tap(shortcutTile);
    await tester.pumpAndSettle();

    expect(find.textContaining('Send — Ctrl/⌘ + N'), findsOneWidget);
    expect(find.textContaining('Receive — Ctrl + 2'), findsOneWidget);
    expect(find.textContaining('History — Ctrl + 3'), findsOneWidget);
    expect(find.textContaining('Settings — Ctrl + 4'), findsOneWidget);
    expect(find.textContaining('Pair — Ctrl/⌘ + P'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pairing screen shows the QR and PIN together on wide screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [networkProvider.overrideWith(() => _PairingNetwork())],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: PairingScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // On a wide window the QR code and the fallback PIN are both visible
    // side-by-side, so no scrolling is needed to reach either.
    expect(find.text('Let the other device scan this code'), findsOneWidget);
    expect(find.text('123456'), findsOneWidget);
    expect(find.text('New code'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scan manual form pairs fields side-by-side on wide screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
        ],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: ScanScreen(manual: true)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter pairing details'), findsOneWidget);
    // Two Rows each containing two TextFields: host/port and PIN/fingerprint.
    final pairedRows = find.byType(Row).evaluate().where((e) {
      return find
              .descendant(
                of: find.byWidget(e.widget),
                matching: find.byType(TextField),
              )
              .evaluate()
              .length ==
          2;
    });
    expect(pairedRows.length, greaterThanOrEqualTo(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('history two-pane follows parent width, not the whole window', (
    tester,
  ) async {
    final transfers = [
      _transfer(status: TransferStatus.completed, peerName: 'Phone'),
    ];

    // Wide parent: two-pane layout shows a divider between list and detail.
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => _FixedSettingsController()),
          transfersProvider.overrideWith(() => _Transfers(transfers)),
        ],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: HistoryScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(VerticalDivider), findsOneWidget);

    // Narrow parent: single pane, no divider. The GoRouter-dependent onTap
    // is only invoked on selection, so rendering standalone is safe here.
    tester.view.physicalSize = const Size(500, 900);
    await tester.pumpAndSettle();
    expect(find.byType(VerticalDivider), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
