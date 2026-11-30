import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/crypto/certificate_manager.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/network/discovery.dart';
import 'package:wishare/core/network/transfer_coordinator.dart';
import 'package:wishare/core/network/wishare_server.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/features/transfer/receive_screen.dart';
import 'package:wishare/features/transfer/send_screen.dart';
import 'package:wishare/shared/widgets/selected_files_card.dart';
import 'package:wishare/shared/widgets/transfer_empty_state.dart';
import 'package:wishare/shared/widgets/transfer_progress.dart';

ThemeData _theme() => WishareTheme.build(
  WishareTheme.baseline(Brightness.light),
  contrast: WiContrast.standard,
  reduceMotion: true,
);

Widget _host(Widget child) => MaterialApp(
  theme: _theme(),
  home: Scaffold(body: child),
);

SelectedEntry _entry(String name, [int size = 100]) =>
    SelectedEntry(relativePath: name, absolutePath: '/tmp/$name', size: size);

class _Transfers extends TransfersController {
  _Transfers(this.items);

  final List<Transfer> items;

  @override
  Future<List<Transfer>> build() async => items;
}

/// Fake network controller: records receiver decisions without binding a port.
class _Network extends NetworkController {
  _Network([List<String>? calls]) : calls = calls ?? <String>[];

  final List<String> calls;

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
    );
  }

  @override
  Future<void> acceptTransfer(String id, String saveDirectory) async =>
      calls.add('accept:$id');

  @override
  Future<void> declineTransfer(String id) async => calls.add('decline:$id');

  @override
  Future<void> pauseTransfer(String id, bool paused) async =>
      calls.add('pause:$id:$paused');
}

Transfer _transfer({
  required TransferStatus status,
  List<TransferFileEntry> files = const [
    TransferFileEntry(relativePath: 'photo.jpg', size: 100),
  ],
  int totalBytes = 200,
  int transferredBytes = 0,
  double speed = 0,
}) => Transfer(
  id: 't1',
  direction: TransferDirection.incoming,
  peerId: 'peer-1',
  peerName: 'Phone',
  files: files,
  totalBytes: totalBytes,
  transferredBytes: transferredBytes,
  speedBytesPerSecond: speed,
  createdAt: DateTime(2026),
  status: status,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('transfer progress exposes speed and ETA to semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        const TransferProgress(
          progress: 0.5,
          transferredBytes: 100,
          totalBytes: 200,
          speed: 100,
          phase: 'Transferring',
          semanticsLabel: 'Sending progress',
        ),
      ),
    );

    expect(find.text('50% · 100 B of 200 B'), findsOneWidget);
    expect(find.textContaining('ETA 1s'), findsOneWidget);
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'^Sending progress$')),
    );
    expect(node.value, contains('50 percent'));
    expect(node.value, contains('ETA 1s'));
    semantics.dispose();
  });

  testWidgets('selected files can be removed and cleared', (tester) async {
    final removed = <int>[];
    var clears = 0;
    await tester.pumpWidget(
      _host(
        SelectedFilesCard(
          entries: [_entry('a.txt'), _entry('b.txt')],
          onRemove: removed.add,
          onClear: () => clears++,
        ),
      ),
    );

    expect(find.text('Clear all'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove a.txt'));
    expect(removed, [0]);
    await tester.tap(find.text('Clear all'));
    expect(clears, 1);
  });

  testWidgets('selected files show an overflow count past 12 items', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SingleChildScrollView(
          child: SelectedFilesCard(
            entries: [for (var i = 0; i < 13; i++) _entry('file-$i.txt')],
            onRemove: (_) {},
            onClear: () {},
          ),
        ),
      ),
    );
    expect(find.text('+ 1 more'), findsOneWidget);
  });

  testWidgets('empty state offers an action only when given one', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        const TransferEmptyState(
          icon: Icons.inbox_outlined,
          title: 'Nothing here',
          message: 'Files appear here.',
        ),
      ),
    );
    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);

    await tester.pumpWidget(
      _host(
        TransferEmptyState(
          icon: Icons.inbox_outlined,
          title: 'Nothing here',
          message: 'Files appear here.',
          actionLabel: 'Pair a device',
          onAction: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Pair a device'));
    expect(taps, 1);
  });

  testWidgets('pending transfers list the offered file names', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transfersProvider.overrideWith(
            () => _Transfers([
              _transfer(
                status: TransferStatus.offered,
                files: const [
                  TransferFileEntry(relativePath: 'photo.jpg', size: 100),
                  TransferFileEntry(relativePath: 'doc.pdf', size: 100),
                ],
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: ReceiveScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('photo.jpg, doc.pdf'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });

  testWidgets('the receive screen can pause and resume an active transfer', (
    tester,
  ) async {
    final calls = <String>[];
    Future<void> pumpStatus(TransferStatus status) async {
      // A new ProviderScope only applies new overrides when it is freshly
      // mounted, so unmount the previous tree first.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transfersProvider.overrideWith(
              () => _Transfers([
                _transfer(status: status, transferredBytes: 100, speed: 100),
              ]),
            ),
            networkProvider.overrideWith(() => _Network(calls)),
          ],
          child: MaterialApp(
            theme: _theme(),
            home: const Scaffold(body: ReceiveScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpStatus(TransferStatus.transferring);
    await tester.tap(find.byTooltip('Pause transfer'));
    expect(calls, contains('pause:t1:true'));

    await pumpStatus(TransferStatus.paused);
    expect(find.textContaining('Paused'), findsOneWidget);
    await tester.tap(find.byTooltip('Resume transfer'));
    expect(calls, contains('pause:t1:false'));
  });

  testWidgets('active receive labels progress with the peer name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transfersProvider.overrideWith(
            () => _Transfers([
              _transfer(
                status: TransferStatus.transferring,
                transferredBytes: 100,
                speed: 100,
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: ReceiveScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final label = find.bySemanticsLabel(RegExp(r'Receiving from Phone'));
    expect(label, findsOneWidget);
    expect(tester.getSemantics(label).value, contains('ETA 1s'));
    semantics.dispose();
  });

  testWidgets('send screen shows a visible drop target when empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SendScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Drag files or folders here'), findsOneWidget);
    expect(find.text('Send to'), findsOneWidget);
  });

  testWidgets('send screen picks up files queued while it is mounted', (
    tester,
  ) async {
    final temp = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('wishare-live-resend-'),
    ))!;
    addTearDown(() => temp.deleteSync(recursive: true));
    final file = File('${temp.path}${Platform.pathSeparator}photo.jpg');
    await tester.runAsync(() => file.writeAsString('x'));

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SendScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Drag files or folders here'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SendScreen)),
    );
    container.read(resendFilesProvider.notifier).queue([
      SelectedEntry(
        relativePath: 'photo.jpg',
        absolutePath: file.path,
        size: 1,
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('photo.jpg'), findsOneWidget);
    expect(container.read(resendFilesProvider), isEmpty);
  });

  testWidgets('pending offers can be accepted and declined', (tester) async {
    final network = _Network();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transfersProvider.overrideWith(
            () => _Transfers([_transfer(status: TransferStatus.offered)]),
          ),
          networkProvider.overrideWith(() => network),
        ],
        child: MaterialApp(
          theme: _theme(),
          home: const Scaffold(body: ReceiveScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(network.calls, ['decline:t1', 'accept:t1']);
  });
}
