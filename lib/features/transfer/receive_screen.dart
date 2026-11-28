import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/transfer.dart';
import '../../core/state/providers.dart';
import '../../core/theme/wishare_type.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/transfer_empty_state.dart';
import '../../shared/widgets/transfer_progress.dart';
import 'transfers_screen.dart' show confirmCancel;

class ReceiveScreen extends ConsumerWidget {
  const ReceiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    return WiContentWidth(
      child: ListView(
        key: const PageStorageKey<String>('receive'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          if (pending.isNotEmpty) ...[
            Text(
              context.l10n.waitingApproval,
              style: context.emphasizedText.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final transfer in pending)
              Card(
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
                          TextButton(
                            onPressed: () => ref
                                .read(networkProvider.notifier)
                                .declineTransfer(transfer.id),
                            child: Text(context.l10n.decline),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              textStyle: context.emphasizedText.labelLarge,
                            ),
                            onPressed: () => ref
                                .read(networkProvider.notifier)
                                .acceptTransfer(
                                  transfer.id,
                                  ref
                                          .read(settingsProvider)
                                          .value
                                          ?.downloadDirectory ??
                                      '',
                                ),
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
                        phase: context.l10n.phaseReceiving,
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
      ),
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
