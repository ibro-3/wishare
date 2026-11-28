import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/transfer.dart';
import '../../core/state/providers.dart';
import '../../core/theme/wishare_type.dart';
import '../../shared/format.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/content_width.dart';
import '../../shared/widgets/open_transfer_actions.dart';

enum _HistoryFilter { all, sent, received }

extension _HistoryFilterLabel on _HistoryFilter {
  String label(BuildContext context) => switch (this) {
    _HistoryFilter.all => context.l10n.filterAll,
    _HistoryFilter.sent => context.l10n.filterSent,
    _HistoryFilter.received => context.l10n.filterReceived,
  };
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _selectedId;
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(transfersProvider).value ?? const <Transfer>[];
    final transfers = all.where((transfer) {
      return switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.sent => transfer.direction == TransferDirection.outgoing,
        _HistoryFilter.received =>
          transfer.direction == TransferDirection.incoming,
      };
    }).toList();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final twoPane = MediaQuery.sizeOf(context).width >= 840;

    Transfer? selected;
    for (final transfer in transfers) {
      if (transfer.id == _selectedId) selected = transfer;
    }
    selected ??= transfers.isEmpty ? null : transfers.first;

    final Widget body;
    if (twoPane) {
      body = Row(
        children: [
          SizedBox(
            width: 360,
            child: _list(
              context,
              transfers,
              text,
              scheme,
              ref,
              (transfer) => setState(() => _selectedId = transfer.id),
              _emptyMessage,
            ),
          ),
          VerticalDivider(width: 1, color: scheme.outlineVariant),
          Expanded(
            child: selected == null
                ? Center(
                    child: Text(
                      context.l10n.selectTransfer,
                      style: text.bodySmall,
                    ),
                  )
                : WiContentWidth(
                    child: TransferDetail(transfer: selected, ref: ref),
                  ),
          ),
        ],
      );
    } else {
      body = _list(
        context,
        transfers,
        text,
        scheme,
        ref,
        (transfer) => context.goNamed(
          'transferDetail',
          pathParameters: {'id': transfer.id},
        ),
        _emptyMessage,
      );
    }

    // From M3: the selected filter is a selection, so its label uses the
    // emphasized type style rather than the baseline one.
    final filters = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SegmentedButton<_HistoryFilter>(
        segments: [
          for (final filter in _HistoryFilter.values)
            ButtonSegment(
              value: filter,
              label: Text(
                filter.label(context),
                style: filter == _filter
                    ? context.emphasizedText.labelLarge
                    : text.labelLarge,
              ),
            ),
        ],
        selected: {_filter},
        onSelectionChanged: (value) {
          if (value.isNotEmpty) setState(() => _filter = value.first);
        },
      ),
    );

    // Hosted inside the app shell, which supplies the app bar and safe area.
    return Column(
      children: [
        filters,
        Expanded(child: body),
      ],
    );
  }

  String get _emptyMessage => switch (_filter) {
    _HistoryFilter.all => context.l10n.noTransfers,
    _HistoryFilter.sent => context.l10n.noSentTransfers,
    _HistoryFilter.received => context.l10n.noReceivedTransfers,
  };

  Widget _list(
    BuildContext context,
    List<Transfer> transfers,
    TextTheme text,
    ColorScheme scheme,
    WidgetRef ref,
    void Function(Transfer) onSelected,
    String emptyMessage,
  ) {
    if (transfers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 56,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(emptyMessage, style: text.titleMedium),
          ],
        ),
      );
    }
    return ListView.separated(
      key: const PageStorageKey<String>('history'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: transfers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final transfer = transfers[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: transfer.direction == TransferDirection.incoming
                  ? scheme.tertiaryContainer
                  : scheme.primaryContainer,
              foregroundColor: transfer.direction == TransferDirection.incoming
                  ? scheme.onTertiaryContainer
                  : scheme.onPrimaryContainer,
              child: Icon(
                transfer.direction == TransferDirection.incoming
                    ? Icons.download
                    : Icons.upload,
              ),
            ),
            title: Text(
              transfer.peerName,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  context.l10n.historyItemSummary(
                    transfer.files.length,
                    formatSize(transfer.totalBytes),
                  ),
                  style: text.bodySmall,
                ),
                if (transfer.isActive)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      label: context.l10n.transferProgress,
                      value: '${(transfer.progress * 100).round()} percent',
                      child: LinearProgressIndicator(value: transfer.progress),
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _statusChip(context, transfer, scheme, text),
                if (transfer.isActive)
                  IconButton(
                    tooltip: context.l10n.cancelTransfer,
                    icon: const Icon(Icons.close),
                    onPressed: () => confirmCancel(context, ref, transfer),
                  ),
              ],
            ),
            onTap: () => onSelected(transfer),
          ),
        );
      },
    );
  }

  Widget _statusChip(
    BuildContext context,
    Transfer transfer,
    ColorScheme scheme,
    TextTheme text,
  ) {
    final (
      String label,
      Color background,
      Color foreground,
    ) = switch (transfer.status) {
      TransferStatus.completed => (
        context.l10n.statusDone,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      TransferStatus.failed => (
        context.l10n.statusFailed,
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      TransferStatus.declined || TransferStatus.cancelled => (
        context.l10n.statusStopped,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      _ => (
        context.l10n.statusActive,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Semantics(
        label: context.l10n.statusSemantics(label),
        child: Text(
          label,
          style: context.emphasizedText.labelSmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

Future<void> confirmCancel(
  BuildContext context,
  WidgetRef ref,
  Transfer transfer,
) async {
  final scheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.cancelTransferQuestion),
      content: Text(dialogContext.l10n.cancelTransferBody(transfer.peerName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(dialogContext.l10n.keepGoing),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(dialogContext.l10n.cancelTransfer),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await ref.read(networkProvider.notifier).cancelTransfer(transfer);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.transferCancelled)));
  }
}

class TransferDetail extends StatelessWidget {
  const TransferDetail({
    required this.transfer,
    required this.ref,
    this.controller,
    super.key,
  });

  final Transfer transfer;
  final WidgetRef ref;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final byteCounts = l10n.progressBytes(
      formatSize(transfer.transferredBytes),
      formatSize(transfer.totalBytes),
    );
    final progressDetails = formatProgressDetails(
      speed: transfer.speedBytesPerSecond,
      remainingBytes: transfer.totalBytes - transfer.transferredBytes,
      leading: byteCounts,
      etaLabel: l10n.etaPrefix,
      secondsUnit: l10n.etaSecondsUnit,
      minutesUnit: l10n.etaMinutesUnit,
      hoursUnit: l10n.etaHoursUnit,
    );
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.transferDetails, style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(
            '${transfer.peerName} · ${formatSize(transfer.totalBytes)}',
            style: text.bodySmall,
          ),
          if (transfer.isActive) ...[
            const SizedBox(height: 16),
            Semantics(
              label: context.l10n.transferProgress,
              value:
                  '${(transfer.progress * 100).round()} percent'
                  '$progressDetails',
              child: LinearProgressIndicator(value: transfer.progress),
            ),
            const SizedBox(height: 8),
            Text(
              '${(transfer.progress * 100).round()}%$progressDetails',
              style: text.bodySmall,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => confirmCancel(context, ref, transfer),
              icon: const Icon(Icons.cancel_outlined),
              label: Text(context.l10n.cancelTransfer),
            ),
          ],
          if (transfer.status == TransferStatus.completed) ...[
            const SizedBox(height: 8),
            OpenTransferActions(transfer: transfer),
          ],
          if (transfer.error != null) ...[
            const SizedBox(height: 16),
            Text(
              transfer.error!,
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
          const SizedBox(height: 16),
          for (final file in transfer.files)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                file.isDirectory
                    ? Icons.folder_outlined
                    : Icons.description_outlined,
                color: scheme.onSurfaceVariant,
              ),
              title: Text(file.relativePath, style: text.bodyMedium),
              trailing: file.isDirectory
                  ? null
                  : Text(formatSize(file.size), style: text.bodySmall),
            ),
        ],
      ),
    );
  }
}

/// Route target for `/history/:id`. Deep links and system Back now work for
/// transfer details on compact screens; the two-pane layout selects inline.
class TransferDetailScreen extends ConsumerWidget {
  const TransferDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transfers = ref.watch(transfersProvider).value ?? const <Transfer>[];
    Transfer? transfer;
    for (final candidate in transfers) {
      if (candidate.id == id) transfer = candidate;
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.transferDetails)),
      body: SafeArea(
        child: transfer == null
            ? Center(child: Text(context.l10n.noTransfers))
            : WiContentWidth(
                child: TransferDetail(transfer: transfer, ref: ref),
              ),
      ),
    );
  }
}
