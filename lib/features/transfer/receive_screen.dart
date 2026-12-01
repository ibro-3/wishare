import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/transfer.dart';
import '../../core/platform/haptics.dart';
import '../../core/state/providers.dart';
import '../../core/theme/wishare_type.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/transfer_empty_state.dart';
import '../../shared/widgets/transfer_progress.dart';
import 'transfers_screen.dart' show confirmCancel;

class ReceiveScreen extends ConsumerStatefulWidget {
  const ReceiveScreen({super.key});

  @override
  ConsumerState<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends ConsumerState<ReceiveScreen> {
  final _busyIds = <String>{};

  /// Decide an offer once, with a busy state on the card until the network
  /// call settles. Guards against a double tap issuing two decisions.
  Future<void> _decide(Transfer transfer, {required bool accept}) async {
    if (!mounted || _busyIds.contains(transfer.id)) return;
    setState(() => _busyIds.add(transfer.id));
    try {
      if (accept) {
        WiHaptics.confirm();
        await ref
            .read(networkProvider.notifier)
            .acceptTransfer(
              transfer.id,
              ref.read(settingsProvider).value?.downloadDirectory ?? '',
            );
      } else {
        WiHaptics.warning();
        await ref.read(networkProvider.notifier).declineTransfer(transfer.id);
      }
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.networkError(error))));
    } finally {
      if (mounted) setState(() => _busyIds.remove(transfer.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final transfers = ref.watch(transfersProvider).value ?? const <Transfer>[];
    final pending = transfers
        .where((transfer) => transfer.status == TransferStatus.offered)
        .toList();
    final active = transfers.where((transfer) {
      return transfer.direction == TransferDirection.incoming &&
          transfer.isActive &&
          transfer.status != TransferStatus.offered;
    }).toList();

    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (pending.isEmpty && active.isEmpty) {
      // The screen is also mounted in widget tests without a GoRouter, so the
      // pairing shortcut is only offered when a router is actually available.
      final router = GoRouter.maybeOf(context);
      return TransferEmptyState(
        icon: Icons.inbox_outlined,
        title: context.l10n.nothingToReceive,
        message: context.l10n.receiveEmptyMessage,
        actionLabel: router == null ? null : context.l10n.pairADevice,
        onAction: router == null ? null : () => router.pushNamed('pair'),
      );
    }

    // From the responsive-layout skill: use LayoutBuilder to read the parent's
    // allocated width and switch to a two-column layout on wide screens. My
    // design decision: 840dp breakpoint and equal-width columns.
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumn = constraints.maxWidth >= 840;

        Widget buildPending() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pending.isNotEmpty) ...[
              Text(
                context.l10n.waitingApproval,
                style: context.emphasizedText.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final transfer in pending)
                // From M3: containment marks the one card on this screen that
                // needs a decision. No spring reveal — that would be a third
                // hero moment, which this product deliberately does not have.
                Card(
                  color: scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: scheme.tertiaryContainer,
                              foregroundColor: scheme.onTertiaryContainer,
                              child: const Icon(Icons.download),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.l10n.fromPeer(transfer.peerName),
                                style: text.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _fileSummary(context, transfer),
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_busyIds.contains(transfer.id)) ...[
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: WiLoadingIndicator(size: 24),
                              ),
                              const SizedBox(width: 12),
                            ],
                            TextButton(
                              onPressed: _busyIds.contains(transfer.id)
                                  ? null
                                  : () => _decide(transfer, accept: false),
                              child: Text(context.l10n.decline),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                textStyle: context.emphasizedText.labelLarge,
                              ),
                              onPressed: _busyIds.contains(transfer.id)
                                  ? null
                                  : () => _decide(transfer, accept: true),
                              child: Text(context.l10n.accept),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ],
        );

        Widget buildActive() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active.isNotEmpty) ...[
              Text(
                context.l10n.receivingNow,
                style: context.emphasizedText.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final transfer in active)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: scheme.tertiaryContainer,
                              foregroundColor: scheme.onTertiaryContainer,
                              child: const Icon(Icons.download),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                transfer.peerName,
                                style: text.titleMedium,
                              ),
                            ),
                            if (transfer.status ==
                                    TransferStatus.transferring ||
                                transfer.status == TransferStatus.paused)
                              IconButton(
                                tooltip:
                                    transfer.status == TransferStatus.paused
                                    ? context.l10n.resumeTransfer
                                    : context.l10n.pauseTransfer,
                                icon: Icon(
                                  transfer.status == TransferStatus.paused
                                      ? Icons.play_arrow
                                      : Icons.pause,
                                ),
                                onPressed: () => ref
                                    .read(networkProvider.notifier)
                                    .pauseTransfer(
                                      transfer.id,
                                      transfer.status != TransferStatus.paused,
                                    ),
                              ),
                            IconButton(
                              tooltip: context.l10n.cancelTransfer,
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  confirmCancel(context, ref, transfer),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TransferProgress(
                          progress: transfer.progress,
                          transferredBytes: transfer.transferredBytes,
                          totalBytes: transfer.totalBytes,
                          speed: transfer.speedBytesPerSecond,
                          phase: transfer.status == TransferStatus.paused
                              ? context.l10n.phasePaused
                              : context.l10n.phaseReceiving,
                          phaseTone: transfer.status == TransferStatus.paused
                              ? WiTransferPhaseTone.paused
                              : WiTransferPhaseTone.none,
                          semanticsLabel: context.l10n.receivingProgress(
                            transfer.peerName,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        );

        final Widget content;
        if (twoColumn && pending.isNotEmpty && active.isNotEmpty) {
          content = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: buildPending()),
              const SizedBox(width: 16),
              Expanded(child: buildActive()),
            ],
          );
        } else {
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [buildPending(), buildActive()],
          );
        }

        return WiContentWidth(
          maxWidth: twoColumn ? 1200 : 720,
          child: ListView(
            key: const PageStorageKey<String>('receive'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [content],
          ),
        );
      },
    );
  }

  /// Show the actual files being offered, with an overflow count for large
  /// transfers, followed by the total size.
  String _fileSummary(BuildContext context, Transfer transfer) {
    final names = transfer.files.map((entry) => entry.relativePath).toList();
    final preview = names.take(3).toList();
    final hidden = names.length - preview.length;
    return [
      if (preview.isNotEmpty) preview.join(', '),
      if (hidden > 0) context.l10n.moreItems(hidden),
      formatSize(transfer.totalBytes),
    ].join(' · ');
  }
}
