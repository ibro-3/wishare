import 'dart:async';
import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/crypto/certificate_manager.dart';
import '../../core/models/peer.dart';
import '../../core/models/transfer.dart';
import '../../core/network/discovery.dart';
import '../../core/network/protocol.dart';
import '../../core/network/transfer_coordinator.dart';
import '../../core/network/wishare_client.dart';
import '../../core/platform/share_intent.dart';
import '../../core/state/providers.dart';
import '../../core/theme/wishare_motion.dart';
import '../../core/theme/wishare_shape.dart';
import '../../core/theme/wishare_theme.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/browser_share_dialog.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/directional_icon.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/selected_files_card.dart';
import '../../shared/widgets/spring_reveal.dart';
import '../../shared/widgets/transfer_progress.dart';
import 'transfers_screen.dart' show confirmCancel;

class SendScreen extends ConsumerStatefulWidget {
  // The router passes this in; looking up GoRouterState.of(context) from
  // initState is illegal (it depends on the modal scope before mount).
  const SendScreen({this.peerId, super.key});

  final String? peerId;

  @override
  ConsumerState<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends ConsumerState<SendScreen> {
  // Marks where the single-column Send layout splits into two panes on wide
  // windows; keeping one widget list avoids drifting intake/device sections.
  static const _deviceSectionKey = Key('send-device-section');

  final _selected = <SelectedEntry>[];
  final _pairingIds = <String>{};
  String? _requestedPeerId;
  String? _celebratedPeerId;
  bool _busy = false;
  bool _scanning = false;
  bool _dragging = false;
  DateTime? _lastScan;
  double _progress = 0;
  int _transferred = 0;
  int _totalBytes = 0;
  double _speed = 0;
  String? _error;
  String? _status;
  WiTransferPhaseTone _phaseTone = WiTransferPhaseTone.none;
  String? _retryTransferId;
  Peer? _lastPeer;
  Transfer? _activeTransfer;
  Completer<void>? _pauseCompleter;
  bool get _paused => _pauseCompleter != null;
  // A server-side cancel makes the in-flight chunk fail. Tag that expected
  // failure so it is reported as a deliberate cancellation, not an error.
  bool _cancelRequested = false;

  @override
  void initState() {
    super.initState();
    // peersProvider is usually still AsyncLoading here, so only remember the
    // requested id and resolve it against the paired list in build().
    _requestedPeerId = widget.peerId;
    final queued = ref.read(resendFilesProvider);
    if (queued.isNotEmpty) {
      _addEntries(
        queued.where((entry) => File(entry.absolutePath).existsSync()),
      );
      ref.read(resendFilesProvider.notifier).clear();
    }
    for (final path in ShareIntents.takePending()) {
      if (!File(path).existsSync()) continue;
      _selected.add(
        SelectedEntry(
          relativePath: path.split(Platform.pathSeparator).last,
          absolutePath: path,
          size: File(path).lengthSync(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // "Send again" from History can arrive while this branch is already
    // mounted, so listen as well as seeding on first mount.
    ref.listen(resendFilesProvider, (previous, next) {
      if (next.isEmpty || !mounted) return;
      setState(
        () => _addEntries(
          next.where((entry) => File(entry.absolutePath).existsSync()),
        ),
      );
      ref.read(resendFilesProvider.notifier).clear();
    });
    final peersAsync = ref.watch(peersProvider);
    final peers = peersAsync.value ?? const <Peer>[];
    // Loading and "nothing found" are different states: on a cold start the
    // empty list only means discovery has not reported back yet.
    final peersLoading = peersAsync.isLoading && peers.isEmpty;
    final networkError = ref.watch(networkProvider).value?.error;
    // One list for every known device: paired first, then the peer requested
    // by a share shortcut, then most-recently-seen. Unpaired devices follow
    // with an inline Pair action.
    final devices = peers.toList()
      ..sort((a, b) {
        final pairedOrder = (a.isPaired ? 0 : 1).compareTo(b.isPaired ? 0 : 1);
        if (pairedOrder != 0) return pairedOrder;
        final requestedOrder = (a.id == _requestedPeerId ? 0 : 1).compareTo(
          b.id == _requestedPeerId ? 0 : 1,
        );
        if (requestedOrder != 0) return requestedOrder;
        final seenA = a.lastSeen?.millisecondsSinceEpoch ?? 0;
        final seenB = b.lastSeen?.millisecondsSinceEpoch ?? 0;
        return seenB.compareTo(seenA);
      });
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final total = _selected.fold<int>(0, (sum, entry) => sum + entry.size);
    // Hero moment (the second of two): the first peer that appears. Once per
    // session, keyed by peer id; disabled under reduced motion.
    _celebratedPeerId ??= devices.isEmpty ? null : devices.first.id;
    final reduceMotion = context.wiReduceMotion;

    // One ordered widget list drives both layouts. The marker below is where
    // the device section starts, so the wide layout can split it into two
    // panes without duplicating any of the intake or device widgets.
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.filesAndFolders, style: text.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickFiles,
                icon: const Icon(Icons.attach_file),
                label: Text(context.l10n.files),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickFolder,
                icon: const Icon(Icons.folder_open),
                label: Text(context.l10n.folder),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_selected.isEmpty)
          _dropZone(scheme: scheme, text: text)
        else
          SelectedFilesCard(
            entries: _selected,
            enabled: !_busy,
            onRemove: _removeSelected,
            onClear: _clearSelected,
          ),
        const SizedBox(height: 12),
        Text(context.l10n.totalSize(formatSize(total)), style: text.labelLarge),
        if (_selected.isNotEmpty && !_busy) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _shareViaBrowser,
            icon: const Icon(Icons.language),
            label: Text(context.l10n.shareViaBrowser),
          ),
        ],
        if (_progress > 0) ...[
          const SizedBox(height: 20),
          TransferProgress(
            progress: _progress,
            transferredBytes: _transferred,
            totalBytes: _totalBytes,
            speed: _speed,
            phase: _status,
            phaseTone: _phaseTone,
            semanticsLabel: context.l10n.sendingProgress,
            action: _busy
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: _paused
                            ? context.l10n.resumeTransfer
                            : context.l10n.pauseTransfer,
                        icon: Icon(
                          _paused ? Icons.play_arrow : Icons.pause,
                          color: scheme.primary,
                        ),
                        onPressed: _togglePause,
                      ),
                      IconButton(
                        tooltip: context.l10n.cancelTransfer,
                        icon: Icon(Icons.close, color: scheme.error),
                        onPressed: _cancelActiveTransfer,
                      ),
                    ],
                  )
                : null,
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          _errorBanner(scheme: scheme, text: text),
        ],
        if (_selected.isNotEmpty && !_busy) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.tapDeviceHint,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
        Row(
          key: _deviceSectionKey,
          children: [
            Text(context.l10n.sendTo, style: text.titleMedium),
            const Spacer(),
            IconButton(
              tooltip: context.l10n.scanAgain,
              icon: _scanning
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.radar_outlined),
              onPressed: _scanning ? null : _scanAgain,
            ),
          ],
        ),
        if (_scanning)
          Semantics(
            label: context.l10n.scanningDevicesSemantics,
            child: Text(context.l10n.scanningDevices, style: text.bodySmall),
          )
        else if (_lastScan != null)
          Text(
            context.l10n.lastScan(
              DateFormat.jm(context.l10n.localeName).format(_lastScan!),
            ),
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SizedBox(height: 8),
        if (networkError != null && networkError.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                context.l10n.discoveryError(networkError),
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          ),
        if (networkError != null && networkError.isNotEmpty)
          const SizedBox(height: 8),
        if (devices.isEmpty && peersLoading)
          Semantics(
            label: context.l10n.searchingDevices,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: WiLoadingIndicator(size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.searchingDevices,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (devices.isEmpty)
          Semantics(
            label: context.l10n.noDevicesSemantics,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.l10n.noDevices, style: text.titleSmall),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.noDevicesHint,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: _scanAgain,
                          icon: const Icon(Icons.radar_outlined),
                          label: Text(context.l10n.scanAgain),
                        ),
                        TextButton.icon(
                          onPressed: () => context.pushNamed(
                            'settings',
                            queryParameters: {'section': 'connection'},
                          ),
                          icon: const Icon(Icons.help_outline),
                          label: Text(context.l10n.openConnectionHelp),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              // From the responsive-layout skill: use a lazy grid when
              // the parent has room, so peers do not stretch into one
              // full-width row each. My design decision: 840dp and a
              // 320dp max cross-axis extent.
              if (constraints.maxWidth < 840) {
                return Column(
                  children: [
                    for (final peer in devices)
                      _deviceCard(
                        peer,
                        scheme: scheme,
                        text: text,
                        reveal: peer.id == _celebratedPeerId && !reduceMotion,
                      ),
                  ],
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 320,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.5,
                ),
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final peer = devices[index];
                  return _deviceCard(
                    peer,
                    scheme: scheme,
                    text: text,
                    reveal: peer.id == _celebratedPeerId && !reduceMotion,
                  );
                },
              );
            },
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // From the responsive-layout skill: read the parent's allocated width
        // so a navigation rail is accounted for. My design decision: 840dp
        // matches the split used by Receive, History and Settings.
        final twoPane = constraints.maxWidth >= 840;
        final split = content.children.indexWhere(
          (widget) => widget.key == _deviceSectionKey,
        );
        final Widget body = twoPane && split > 0
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: content.children.sublist(0, split),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: content.children.sublist(split),
                    ),
                  ),
                ],
              )
            : content;

        return DropTarget(
          // The plugin keeps listening even when a page is pushed on top, so
          // the target is disabled behind sub-flows and during a transfer.
          enable: !_busy && (ModalRoute.of(context)?.isCurrent ?? true),
          onDragEntered: (_) => setState(() => _dragging = true),
          onDragExited: (_) => setState(() => _dragging = false),
          onDragDone: _addDropped,
          child: Stack(
            children: [
              WiContentWidth(
                maxWidth: twoPane ? 1280 : 960,
                child: SingleChildScrollView(
                  key: const PageStorageKey<String>('send'),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
                  child: body,
                ),
              ),
              if (_dragging)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: scheme.primaryContainer.withValues(alpha: 0.40),
                      child: Center(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              context.l10n.dropOverlay,
                              style: text.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Expand dropped paths with the same collector used by the pickers, so
  /// dropped folders are traversed with the configured depth/file limits.
  Future<void> _addDropped(DropDoneDetails details) async {
    final paths = details.files
        .map((item) => item.path)
        .whereType<String>()
        .toList();
    if (paths.isEmpty) return;
    final settings = await ref.read(settingsProvider.future);
    if (!mounted) return;
    try {
      final entries = await TransferCoordinator(settings).collect(paths);
      if (!mounted) return;
      setState(() {
        _dragging = false;
        _addEntries(entries);
        _error = null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _dragging = false;
        _error = context.l10n.dropReadError(error);
      });
    }
  }

  /// From M3: a low-emphasis container groups the intake affordance so it is
  /// visible before anything is selected. My design decision (not in M3):
  /// the 20dp corner step (largeIncreased) makes this hero intake surface
  /// feel distinct and expressive, per M3 Expressive shape scale.
  Widget _dropZone({required ColorScheme scheme, required TextTheme text}) {
    // From M3: a low-emphasis container groups the intake affordance. My
    // design decision: make the whole surface tappable as well as a drop
    // target, so mouse and keyboard users get the same "add files" affordance.
    return Semantics(
      label: context.l10n.dropZoneSemantics,
      button: true,
      // Self-contained Material also lets the screen mount in tests without a
      // Scaffold ancestor; transparent so the custom surface is unchanged.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: _pickFiles,
          borderRadius: BorderRadius.circular(WiRadius.largeIncreased),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(WiRadius.largeIncreased),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.upload_file,
                  size: 32,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.dropZoneText,
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.dropZoneBrowseHint,
                  style: text.labelSmall?.copyWith(color: scheme.primary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// From M3: validation errors use the `error container` role pair, not a
  /// bare coloured label. My design decision (not in M3): the 8dp corner step.
  Widget _errorBanner({required ColorScheme scheme, required TextTheme text}) {
    return Semantics(
      label: context.l10n.errorSemantics,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(WiRadius.small),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 20, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _error ?? '',
                style: text.bodySmall?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
            if (_retryTransferId != null && _lastPeer != null && !_busy)
              TextButton(
                onPressed: () => _send(_lastPeer!),
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onErrorContainer,
                ),
                child: Text(context.l10n.retryTransfer),
              ),
          ],
        ),
      ),
    );
  }

  /// Adding the same file twice (drag-drop, picker or folder collection) used
  /// to create duplicate rows. Key on the absolute path, which is unique per
  /// file even when the relative paths differ across folders.
  void _addEntries(Iterable<SelectedEntry> entries) {
    final known = _selected.map((entry) => entry.absolutePath).toSet();
    for (final entry in entries) {
      if (known.add(entry.absolutePath)) _selected.add(entry);
    }
  }

  /// Pause holds the sender just before the next chunk, so the receiver only
  /// sees a slow sender (no protocol change). The transfer keeps its id, and
  /// resuming continues from the exact byte offset already acknowledged.
  Future<void> _togglePause() async {
    final wasPaused = _paused;
    setState(() {
      if (wasPaused) {
        _pauseCompleter!.complete();
        _pauseCompleter = null;
        _status = context.l10n.phaseTransferring;
        _phaseTone = WiTransferPhaseTone.none;
      } else {
        _pauseCompleter = Completer<void>();
        _status = context.l10n.phasePaused;
        _phaseTone = WiTransferPhaseTone.paused;
      }
    });
    final transfer = _activeTransfer;
    if (transfer != null) {
      await ref
          .read(transfersProvider.notifier)
          .upsert(
            transfer.copyWith(
              status: wasPaused
                  ? TransferStatus.transferring
                  : TransferStatus.paused,
              transferredBytes: _transferred,
              speedBytesPerSecond: wasPaused ? _speed : 0,
            ),
          );
    }
  }

  /// Cancel the in-flight send. The server-side cancel makes the next chunk
  /// fail, so set a flag before that happens and classify the resulting error
  /// as a deliberate cancellation instead of a failed transfer.
  Future<void> _cancelActiveTransfer() async {
    final transfer = _activeTransfer;
    if (transfer == null || !mounted) return;
    try {
      await confirmCancel(
        context,
        ref,
        transfer,
        onConfirmed: () => _cancelRequested = true,
      );
    } on Object {
      // Cancelling failed; clear the tag so a later send error is not
      // misclassified as a deliberate cancellation. confirmCancel reports it.
      _cancelRequested = false;
    }
  }

  void _removeSelected(int index) {
    setState(() {
      if (index < _selected.length) _selected.removeAt(index);
    });
  }

  void _clearSelected() {
    // From M3: clearing a selection is reversible, so offer Undo rather than
    // interrupting the user with a confirmation dialog.
    final cleared = List<SelectedEntry>.from(_selected);
    setState(_selected.clear);
    if (!mounted) return;
    // Snackbar needs a Scaffold ancestor; degrade quietly in bare mounts.
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(context.l10n.selectionCleared),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () {
            if (!mounted) return;
            setState(() => _addEntries(cleared));
          },
        ),
      ),
    );
  }

  /// Host the selected files on this device's HTTPS server and show a QR/link
  /// that a browser on the same LAN can open — no app needed on the receiver.
  Future<void> _shareViaBrowser() async {
    final files = _selected
        .where((entry) => !entry.isDirectory)
        .map(
          (entry) => (
            relativePath: entry.relativePath,
            absolutePath: entry.absolutePath,
          ),
        )
        .toList();
    if (files.isEmpty) return;
    try {
      final state = await ref.read(networkProvider.future);
      final identity = await ref.read(identityProvider.future);
      final address = state.discovery.localAddress == '127.0.0.1'
          ? await DiscoveryService.preferredLocalAddress()
          : state.discovery.localAddress;
      final share = state.server.createShare(files);
      final url =
          '${WiProtocol.scheme}://$address:${state.server.port}'
          '/share/${share.id}?code=${share.code}';
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (_) =>
            BrowserShareDialog(url: url, fingerprint: identity.fingerprint),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = context.l10n.networkError(error));
    }
  }

  Widget _deviceCard(
    Peer peer, {
    required ColorScheme scheme,
    required TextTheme text,
    required bool reveal,
  }) {
    // Explain why a paired card is disabled while its transfer runs.
    final activeHere = _busy && _activeTransfer?.peerId == peer.id;
    final card = Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: peer.isPaired
              ? scheme.primaryContainer
              : scheme.secondaryContainer,
          foregroundColor: peer.isPaired
              ? scheme.onPrimaryContainer
              : scheme.onSecondaryContainer,
          child: const Icon(Icons.devices_other),
        ),
        title: Semantics(
          label:
              '${peer.name}, '
              '${peer.isPaired ? context.l10n.pairedDevice : context.l10n.nearbyDevice}',
          child: Text(peer.name, style: text.titleMedium),
        ),
        subtitle: Semantics(
          label: context.l10n.deviceAddress(peer.endpoint),
          child: Text(peer.endpoint, style: text.bodySmall),
        ),
        // Paired rows send on tap; unpaired rows pair inline.
        trailing: activeHere
            ? Semantics(
                label: context.l10n.phaseTransferring,
                child: const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : peer.isPaired
            ? const WiDirectionalIcon(Icons.send)
            : _pairingIds.contains(peer.id)
            ? OutlinedButton.icon(
                // Waiting on a human at the other end: let the sender bail out.
                onPressed: () => _cancelPair(),
                icon: const Icon(Icons.close, size: 16),
                label: Text(context.l10n.cancel),
              )
            : OutlinedButton(
                // No QR and no PIN: the receiver approves a request in its UI.
                // Only one request at a time, so Cancel has an unambiguous
                // target.
                onPressed: _pairingIds.isNotEmpty
                    ? null
                    : () => _requestPair(peer),
                child: Text(context.l10n.pair),
              ),
        onTap: peer.isPaired && !_busy && _pairingIds.isEmpty
            ? () => _choose(peer)
            : null,
      ),
    );
    if (!reveal) return card;
    return WiSpringReveal(
      key: ValueKey<String>('peer-reveal-${peer.id}'),
      spatial: WiSpring.fastSpatial,
      effects: WiSpring.fastEffects,
      child: card,
    );
  }

  Future<void> _scanAgain() async {
    setState(() => _scanning = true);
    try {
      await ref.read(networkProvider.notifier).rescan();
      if (!mounted) return;
      setState(() => _lastScan = DateTime.now());
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = context.l10n.scanFailed(error));
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _cancelPair() {
    ref.read(networkProvider.notifier).cancelPairRequest();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.pairingCancelled)));
  }

  Future<void> _requestPair(Peer peer) async {
    final fingerprint = peer.certificateFingerprint;
    final messenger = ScaffoldMessenger.of(context);
    if (fingerprint == null || !isValidFingerprint(fingerprint)) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.noVerifiedFingerprint)),
      );
      return;
    }
    setState(() => _pairingIds.add(peer.id));
    try {
      await ref.read(networkProvider.notifier).requestPairWith(peer);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.pairedWith(peer.name))),
      );
    } on PairRequestException catch (error) {
      if (!mounted || error.status == 'cancelled') return;
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotPair(error))),
      );
    } on Object catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotPair(error))),
      );
    } finally {
      if (mounted) setState(() => _pairingIds.remove(peer.id));
    }
  }

  Future<void> _pickFiles() async {
    final files = await FilePicker.pickFiles();
    if (files.isEmpty || !mounted) return;
    setState(() {
      _addEntries([
        for (final file in files)
          if (file.path != null)
            SelectedEntry(
              relativePath: file.name,
              absolutePath: file.path!,
              size: file.lengthSync() ?? 0,
            ),
      ]);
    });
  }

  Future<void> _pickFolder() async {
    final uri = await FilePicker.pickDirectory();
    final path = uri != null && uri.scheme == 'file' ? uri.toFilePath() : null;
    if (path == null || !mounted) return;
    final settings = await ref.read(settingsProvider.future);
    if (!mounted) return;
    final coordinator = TransferCoordinator(settings);
    try {
      final entries = await coordinator.collect([path]);
      if (!mounted) return;
      setState(() => _addEntries(entries));
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = context.l10n.folderReadError(error));
    }
  }

  void _choose(Peer peer) {
    if (_selected.isEmpty) {
      setState(() => _error = context.l10n.chooseFilesFirst);
      return;
    }
    _send(peer);
  }

  Future<void> _send(Peer peer) async {
    setState(() {
      _busy = true;
      _cancelRequested = false;
      _lastPeer = peer;
      _error = null;
      _progress = 0;
      _transferred = 0;
      _totalBytes = 0;
      _speed = 0;
      _status = context.l10n.phaseConnecting;
      _phaseTone = WiTransferPhaseTone.attention;
      _activeTransfer = null;
      _pauseCompleter?.complete();
      _pauseCompleter = null;
    });
    Transfer? transfer;
    WishareClient? client;
    try {
      final identity = await ref.read(identityProvider.future);
      final settings = await ref.read(settingsProvider.future);
      final coordinator = TransferCoordinator(settings);
      // Reuse the failed transfer id so the receiver can resume from staged
      // bytes instead of starting a fresh transfer.
      final transferId = _retryTransferId ?? const Uuid4().newId();
      final manifest = await coordinator.buildManifest(
        entries: _selected,
        identity: identity,
        transferId: transferId,
      );
      if (!mounted) return;
      setState(() => _totalBytes = manifest.totalBytes);
      client = WishareClient(
        host: peer.address,
        port: peer.port,
        expectedFingerprint: peer.certificateFingerprint ?? '',
        senderId: identity.id,
        token: peer.sessionToken ?? '',
        sessionKey: peer.sessionKey,
        onReconnect: () {
          if (mounted) {
            setState(() {
              _status = context.l10n.reconnecting;
              _phaseTone = WiTransferPhaseTone.attention;
            });
          }
        },
      );
      // Keep one Transfer instance so createdAt never churns; every later
      // update is a copyWith of this original object.
      final activeTransfer = Transfer(
        id: transferId,
        direction: TransferDirection.outgoing,
        peerId: peer.id,
        peerName: peer.name,
        files: manifest.entries,
        totalBytes: manifest.totalBytes,
        createdAt: DateTime.now(),
        status: TransferStatus.connecting,
      );
      transfer = activeTransfer;
      _activeTransfer = activeTransfer;
      await ref.read(transfersProvider.notifier).upsert(activeTransfer);
      await client.sendManifest(manifest);
      if (!mounted) return;
      setState(() {
        _status = context.l10n.phaseWaitingReceiver;
        _phaseTone = WiTransferPhaseTone.attention;
      });
      await client.waitForAccept(transferId);
      if (!mounted) return;
      setState(() {
        _status = context.l10n.phaseTransferring;
        _phaseTone = WiTransferPhaseTone.none;
      });
      ref
          .read(transfersProvider.notifier)
          .upsert(activeTransfer.copyWith(status: TransferStatus.transferring));
      await coordinator.send(
        client: client,
        manifest: manifest,
        entries: _selected,
        onProgress: (transferred, speed) {
          if (!mounted) return;
          setState(() {
            _progress = manifest.totalBytes == 0
                ? 1
                : transferred / manifest.totalBytes;
            _transferred = transferred;
            _speed = speed;
          });
          ref
              .read(transfersProvider.notifier)
              .upsert(
                activeTransfer.copyWith(
                  status: _paused
                      ? TransferStatus.paused
                      : TransferStatus.transferring,
                  transferredBytes: transferred,
                  speedBytesPerSecond: speed,
                ),
              );
        },
        onResume: (_) {
          if (mounted) {
            setState(() {
              _status = context.l10n.resuming;
              _phaseTone = WiTransferPhaseTone.attention;
            });
          }
        },
        waitBeforeChunk: () => _pauseCompleter?.future ?? Future<void>.value(),
      );
      // If a cancel was requested, the shared helper already marked the
      // transfer cancelled; never record a completion in that case.
      if (!_cancelRequested) {
        await ref
            .read(transfersProvider.notifier)
            .upsert(
              activeTransfer.copyWith(
                status: TransferStatus.completed,
                transferredBytes: manifest.totalBytes,
                finishedAt: DateTime.now(),
              ),
            );
      }
      // The shell's transfer listener shows the completion dialog, so stay on
      // Send and clear the selection instead of bouncing to another tab.
      if (!mounted) return;
      setState(() {
        _busy = false;
        _cancelRequested = false;
        _selected.clear();
        _progress = 0;
        _transferred = 0;
        _speed = 0;
        _status = null;
        _phaseTone = WiTransferPhaseTone.none;
        _retryTransferId = null;
        _activeTransfer = null;
        _pauseCompleter?.complete();
        _pauseCompleter = null;
      });
    } on Object catch (error) {
      if (_cancelRequested) {
        // Expected: the server-side cancel makes the current chunk fail.
        // Keep the selection so the user can send it again, but clear the
        // progress and do not record a false failure.
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = null;
          _progress = 0;
          _transferred = 0;
          _speed = 0;
          _status = null;
          _phaseTone = WiTransferPhaseTone.none;
          _retryTransferId = null;
          _activeTransfer = null;
          _cancelRequested = false;
          _pauseCompleter?.complete();
          _pauseCompleter = null;
        });
        return;
      }
      final message = _transferErrorMessage(error);
      final failed = transfer?.copyWith(
        status: TransferStatus.failed,
        error: message,
        finishedAt: DateTime.now(),
      );
      if (failed != null) {
        await ref.read(transfersProvider.notifier).upsert(failed);
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.transferFailed(message);
        _phaseTone = WiTransferPhaseTone.error;
        // Keep the id so Retry resumes the receiver's staged bytes.
        _retryTransferId = transfer?.id;
        _activeTransfer = null;
        _pauseCompleter?.complete();
        _pauseCompleter = null;
      });
    } finally {
      client?.dispose();
    }
  }

  String _transferErrorMessage(Object error) {
    if (error is TransferDeclinedException) {
      return error.status == 'cancelled'
          ? context.l10n.receiverCancelled
          : context.l10n.receiverDeclined;
    }
    return error.toString();
  }
}
