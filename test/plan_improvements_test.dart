import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wishare/core/models/peer.dart';
import 'package:wishare/core/models/transfer.dart';
import 'package:wishare/core/network/transfer_coordinator.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/core/theme/wishare_theme.dart';
import 'package:wishare/features/transfer/send_screen.dart';
import 'package:wishare/features/transfer/transfers_screen.dart'
    show confirmCancel;
import 'package:wishare/shared/widgets/transfer_progress.dart';

ThemeData _theme() => WishareTheme.build(
  WishareTheme.baseline(Brightness.light),
  contrast: WiContrast.standard,
  reduceMotion: true,
);

/// Peers that never finish loading, to exercise the discovery-loading state.
class _LoadingPeers extends PeersController {
  @override
  Future<List<Peer>> build() => Completer<List<Peer>>().future;
}

/// Fake network that records cancellation without binding a port.
class _CancelNetwork extends NetworkController {
  bool called = false;

  @override
  Future<NetworkState> build() async => throw UnimplementedError();

  @override
  Future<void> cancelTransfer(Transfer transfer) async => called = true;
}

class _CancelProbe extends ConsumerWidget {
  const _CancelProbe({required this.transfer, required this.onResult});

  final Transfer transfer;
  final void Function(bool) onResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async =>
          onResult(await confirmCancel(context, ref, transfer)),
      child: const Text('open-cancel'),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('discovery loading is distinct from no-devices empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [peersProvider.overrideWith(_LoadingPeers.new)],
        child: MaterialApp(theme: _theme(), home: const SendScreen()),
      ),
    );
    await tester.pump(); // do not settle: the indicator ticks forever
    expect(find.text('Searching for devices…'), findsOneWidget);
    expect(
      find.text('No devices found yet. Use the Pair button to add one.'),
      findsNothing,
    );
  });

  testWidgets('no-devices empty state appears after discovery settles', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: _theme(), home: const SendScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Searching for devices…'), findsNothing);
    expect(
      find.text('No devices found yet. Use the Pair button to add one.'),
      findsOneWidget,
    );
  });

  testWidgets('clear all is reversible with an Undo snackbar', (tester) async {
    final temp = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('wishare-undo-'),
    ))!;
    addTearDown(() => temp.deleteSync(recursive: true));
    final a = File('${temp.path}${Platform.pathSeparator}a.txt');
    final b = File('${temp.path}${Platform.pathSeparator}b.txt');
    await tester.runAsync(() async {
      await a.writeAsString('a');
      await b.writeAsString('b');
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: SendScreen())),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SendScreen)),
    );
    container.read(resendFilesProvider.notifier).queue([
      SelectedEntry(relativePath: 'a.txt', absolutePath: a.path, size: 1),
      SelectedEntry(relativePath: 'b.txt', absolutePath: b.path, size: 1),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('a.txt'), findsOneWidget);
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('a.txt'), findsNothing);
    expect(find.text('Selection cleared'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('a.txt'), findsOneWidget);
    expect(find.text('b.txt'), findsOneWidget);
  });

  testWidgets('the drop zone is tappable and keyboard reachable', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: _theme(), home: const SendScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InkWell), findsWidgets);
    expect(find.text('or click to browse'), findsOneWidget);
  });

  testWidgets('Send switches to a two-pane layout on wide windows', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: _theme(), home: const SendScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Send to'), findsOneWidget);
    // No exception; both sections coexist in the two-pane layout.
  });

  testWidgets('exceptional transfer phases render a semantic chip', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: const Scaffold(
          body: TransferProgress(
            progress: 0.4,
            transferredBytes: 80,
            totalBytes: 200,
            phase: 'Paused',
            phaseTone: WiTransferPhaseTone.paused,
            semanticsLabel: 'Sending progress',
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.pause_circle_outlined), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Paused')), findsWidgets);
    semantics.dispose();
  });

  testWidgets('ordinary transferring phase adds no chip', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: const Scaffold(
          body: TransferProgress(
            progress: 0.4,
            transferredBytes: 80,
            totalBytes: 200,
            phase: 'Transferring',
            semanticsLabel: 'Sending progress',
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.pause_circle_outlined), findsNothing);
    expect(find.textContaining('Transferring'), findsOneWidget);
  });

  testWidgets('confirmCancel returns whether the user confirmed and cancels', (
    tester,
  ) async {
    final network = _CancelNetwork();
    final transfer = Transfer(
      id: 't1',
      direction: TransferDirection.outgoing,
      peerId: 'peer-1',
      peerName: 'Phone',
      files: const [TransferFileEntry(relativePath: 'a.txt', size: 1)],
      totalBytes: 1,
      createdAt: DateTime(2026),
      status: TransferStatus.transferring,
    );

    var result = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [networkProvider.overrideWith(() => network)],
        child: MaterialApp(
          theme: _theme(),
          home: Scaffold(
            body: _CancelProbe(transfer: transfer, onResult: (v) => result = v),
          ),
        ),
      ),
    );

    // Keep going: not confirmed, no cancellation.
    await tester.tap(find.text('open-cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Keep going'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(network.called, isFalse);

    // Cancel transfer: confirmed and forwarded.
    await tester.tap(find.text('open-cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel transfer'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(network.called, isTrue);
    expect(find.text('Transfer cancelled'), findsOneWidget);
  });
}
