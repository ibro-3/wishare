import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/features/transfer/transfers_screen.dart';

Transfer _transfer(String id, TransferDirection direction, String peerName) =>
    Transfer(
      id: id,
      direction: direction,
      peerId: 'peer-$id',
      peerName: peerName,
      files: const [TransferFileEntry(relativePath: 'file.txt', size: 5)],
      totalBytes: 5,
      createdAt: DateTime(2026),
      status: TransferStatus.completed,
    );

class _TwoTransfers extends TransfersController {
  @override
  Future<List<Transfer>> build() async => [
    _transfer('in', TransferDirection.incoming, 'Laptop'),
    _transfer('out', TransferDirection.outgoing, 'Phone'),
  ];
}

class _HistoryTransfers extends TransfersController {
  _HistoryTransfers(this.items);

  final List<Transfer> items;

  @override
  Future<List<Transfer>> build() async => items;
}

class _NoTransfers extends TransfersController {
  @override
  Future<List<Transfer>> build() async => const [];
}

class _DatedTransfers extends TransfersController {
  @override
  Future<List<Transfer>> build() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 12);
    Transfer dated(String id, String peer, DateTime at, int bytes) => Transfer(
      id: id,
      direction: TransferDirection.outgoing,
      peerId: 'peer-$id',
      peerName: peer,
      files: const [TransferFileEntry(relativePath: 'file.txt', size: 5)],
      totalBytes: bytes,
      createdAt: at,
      status: TransferStatus.completed,
    );
    return [
      dated('old', 'OldPeer', today.subtract(const Duration(days: 1)), 100),
      dated('today', 'TodayPeer', today, 1000),
      dated('later', 'LaterPeer', today.add(const Duration(hours: 1)), 10),
    ];
  }
}

class _SearchableTransfers extends TransfersController {
  @override
  Future<List<Transfer>> build() async => [
    _transfer('in', TransferDirection.incoming, 'Laptop'),
    _transfer('out', TransferDirection.outgoing, 'Phone'),
    Transfer(
      id: 'doc',
      direction: TransferDirection.outgoing,
      peerId: 'peer-doc',
      peerName: 'Desktop',
      files: const [TransferFileEntry(relativePath: 'report.pdf', size: 5)],
      totalBytes: 5,
      createdAt: DateTime(2026),
      status: TransferStatus.completed,
    ),
  ];
}

Widget _screen(TransfersController controller) => ProviderScope(
  overrides: [transfersProvider.overrideWith(() => controller)],
  // The app shell normally supplies the Scaffold/Material; supply one here so
  // the history search field has a Material ancestor in isolation too.
  child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('filters the history list by direction', (tester) async {
    await tester.pumpWidget(_screen(_TwoTransfers()));
    await tester.pumpAndSettle();

    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);

    await tester.tap(find.text('Sent'));
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Laptop'), findsNothing);
    final sentStyle = tester.widget<Text>(find.text('Sent')).style;
    expect(sentStyle?.fontWeight, FontWeight.w700);

    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('Phone'), findsNothing);
  });

  testWidgets('searches history by peer name and file name', (tester) async {
    await tester.pumpWidget(_screen(_SearchableTransfers()));
    await tester.pumpAndSettle();
    final field = find.byType(TextField).first;

    await tester.enterText(field, 'phone');
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Laptop'), findsNothing);
    expect(find.text('Desktop'), findsNothing);

    await tester.enterText(field, 'report.pdf');
    await tester.pumpAndSettle();
    expect(find.text('Desktop'), findsOneWidget);
    expect(find.text('Phone'), findsNothing);

    await tester.enterText(field, 'no-such-file');
    await tester.pumpAndSettle();
    expect(find.text('No matching transfers'), findsOneWidget);
  });

  String? firstPeer(WidgetTester tester) {
    final tile = tester.widget<ListTile>(find.byType(ListTile).first);
    return (tile.title as Text?)?.data;
  }

  testWidgets('sorts history and groups transfers by calendar day', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(_DatedTransfers()));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(firstPeer(tester), 'LaterPeer');

    await tester.tap(find.byTooltip('Sort history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oldest first'));
    await tester.pumpAndSettle();
    expect(firstPeer(tester), 'OldPeer');

    await tester.tap(find.byTooltip('Sort history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Largest first'));
    await tester.pumpAndSettle();
    expect(firstPeer(tester), 'TodayPeer');
    // Size ordering interleaves days, so date headings are suppressed.
    expect(find.text('Today'), findsNothing);
    expect(find.text('Yesterday'), findsNothing);
  });

  testWidgets('send again queues received files and opens the Send tab', (
    tester,
  ) async {
    // Real file I/O must escape the fake-async test zone.
    final (temp, saved) = (await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('wishare-resend-');
      final file = File('${dir.path}${Platform.pathSeparator}photo.jpg');
      await file.writeAsString('x');
      return (dir, file);
    }))!;
    addTearDown(() => temp.deleteSync(recursive: true));
    final transfer = Transfer(
      id: 'resend-1',
      direction: TransferDirection.incoming,
      peerId: 'peer-1',
      peerName: 'Phone',
      files: const [TransferFileEntry(relativePath: 'photo.jpg', size: 1)],
      totalBytes: 1,
      createdAt: DateTime.now(),
      status: TransferStatus.completed,
      saveDirectory: temp.path,
    );
    final theme = WishareTheme.build(
      WishareTheme.baseline(Brightness.light),
      contrast: WiContrast.standard,
      reduceMotion: true,
    );
    final container = ProviderContainer(
      overrides: [
        transfersProvider.overrideWith(() => _HistoryTransfers([transfer])),
      ],
    );
    addTearDown(container.dispose);
    // A minimal router avoids booting the real app's network services just to
    // verify the handoff from History to the Send branch.
    final router = GoRouter(
      initialLocation: '/detail',
      routes: [
        GoRoute(
          path: '/detail',
          builder: (context, state) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) =>
                  TransferDetail(transfer: transfer, ref: ref),
            ),
          ),
        ),
        GoRoute(
          path: '/send',
          builder: (_, _) => const Scaffold(body: Text('Send target')),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router, theme: theme),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send again'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/send');
    final queued = container.read(resendFilesProvider);
    expect(queued.single.relativePath, 'photo.jpg');
    expect(queued.single.absolutePath, saved.path);
  });

  testWidgets('shows a filter-specific empty state', (tester) async {
    await tester.pumpWidget(_screen(_NoTransfers()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    expect(find.text('No received transfers yet'), findsOneWidget);
  });
}
