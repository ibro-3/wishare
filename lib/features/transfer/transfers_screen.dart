import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/models/transfer.dart';
import '../../core/network/transfer_coordinator.dart' show SelectedEntry;
import '../../core/state/providers.dart';
import '../../core/theme/wishare_shape.dart';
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

enum _HistorySort { newest, oldest, largest }

extension _HistorySortLabel on _HistorySort {
  String label(BuildContext context) => switch (this) {
    _HistorySort.newest => context.l10n.sortNewest,
    _HistorySort.oldest => context.l10n.sortOldest,
    _HistorySort.largest => context.l10n.sortLargest,
  };
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedId;
  _HistoryFilter _filter = _HistoryFilter.all;
  _HistorySort _sort = _HistorySort.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(transfersProvider).value ?? const <Transfer>[];
    final transfers =
        all.where((transfer) {
          final directionMatches = switch (_filter) {
            _HistoryFilter.all => true,
            _HistoryFilter.sent =>
              transfer.direction == TransferDirection.outgoing,
            _HistoryFilter.received =>
              transfer.direction == TransferDirection.incoming,
          };
          if (!directionMatches || _query.isEmpty) return directionMatches;
          // Match the peer and the file names, so searching a filename finds the
          // transfer that carried it.
          return transfer.peerName.toLowerCase().contains(_query) ||
              transfer.files.any(
                (file) => file.relativePath.toLowerCase().contains(_query),
              );
        }).toList()..sort(switch (_sort) {
          _HistorySort.newest => (a, b) => b.createdAt.compareTo(a.createdAt),
          _HistorySort.oldest => (a, b) => a.createdAt.compareTo(b.createdAt),
          _HistorySort.largest => (a, b) => b.totalBytes.compareTo(
            a.totalBytes,
          ),
        });
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Transfer? selected;
    for (final transfer in transfers) {
      if (transfer.id == _selectedId) selected = transfer;
    }
    selected ??= transfers.isEmpty ? null : transfers.first;

    // From the responsive-layout skill: read the parent's allocated width
    // with LayoutBuilder, not the whole window. Inside the shell a navigation
    // rail already consumes space, so a MediaQuery-based decision would pick
    // the two-pane layout while the content area is actually too narrow.
    Widget buildBody(bool twoPane, String emptyMessage, bool groupByDate) {
      if (twoPane) {
        return Row(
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
                emptyMessage,
                groupByDate,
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
      }
      return _list(
        context,
        transfers,
        text,
        scheme,
        ref,
        (transfer) => context.goNamed(
          'transferDetail',
          pathParameters: {'id': transfer.id},
        ),
        emptyMessage,
        groupByDate,
      );
    }

    // From M3: the selected filter is a selection, so its label uses the
    // emphasized type style rather than the baseline one.
    final filters = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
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
          ),
          const SizedBox(width: 4),
          // From M3: a trailing icon button opens the overflow menu instead of
          // adding a fourth segment that would not fit on compact widths.
          PopupMenuButton<_HistorySort>(
            tooltip: context.l10n.sortHistory,
            icon: const Icon(Icons.sort),
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (menuContext) => [
              for (final option in _HistorySort.values)
                PopupMenuItem(
                  value: option,
                  child: Text(option.label(menuContext)),
                ),
            ],
          ),
        ],
      ),
    );

    // From M3: the same contained search bar used in Settings, kept compact
    // above the direction filter. My design decision: matching peer names and
    // file names, case-insensitively.
    final search = Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (value) =>
            setState(() => _query = value.trim().toLowerCase()),
        decoration: InputDecoration(
          hintText: context.l10n.searchHistory,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.l10n.clearAll,
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: scheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(WiRadius.full),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );

    final emptyMessage = _query.isEmpty
        ? _emptyMessage
        : context.l10n.noTransfersFound;

    // Hosted inside the app shell, which supplies the app bar and safe area.
    return Column(
      children: [
        search,
        filters,
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => buildBody(
              constraints.maxWidth >= 840,
              emptyMessage,
              _sort != _HistorySort.largest,
            ),
          ),
        ),
      ],
    );
  }

  /// Date headings use local calendar days so "Today" means today for the
  /// user, not a rolling 24 hours. Older dates use the locale's own format.
  String _groupLabel(BuildContext context, DateTime createdAt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
    if (day == today) return context.l10n.today;
    if (day == DateTime(today.year, today.month, today.day - 1)) {
      return context.l10n.yesterday;
    }
    // MaterialLocalizations formats with the active locale and works without
    // tests having to initialise intl locale data themselves.
    return MaterialLocalizations.of(context).formatCompactDate(createdAt);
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
    bool groupByDate,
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
    // Date headings only make sense for date-ordered lists. With "largest
    // first", days can interleave and the same heading would repeat.
    final rows = <Object>[];
    if (!groupByDate) {
      rows.addAll(transfers);
    } else {
      String? previousGroup;
      for (final transfer in transfers) {
        final group = _groupLabel(context, transfer.createdAt);
        if (group != previousGroup) {
          rows.add(group);
          previousGroup = group;
        }
        rows.add(transfer);
      }
    }

    return ListView.separated(
      key: const PageStorageKey<String>('history'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: rows.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(row, style: context.emphasizedText.titleSmall),
          );
        }
        final transfer = row as Transfer;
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
      TransferStatus.paused => (
        context.l10n.phasePaused,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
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
        borderRadius: BorderRadius.circular(WiRadius.small),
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

Future<bool> confirmCancel(
  BuildContext context,
  WidgetRef ref,
  Transfer transfer, {
  VoidCallback? onConfirmed,
}) async {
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
  if (confirmed != true || !context.mounted) return false;
  // Let the caller tag an in-flight sender loop before the server cancel
  // makes its next chunk fail, so that failure is not reported as an error.
  onConfirmed?.call();
  await ref.read(networkProvider.notifier).cancelTransfer(transfer);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.transferCancelled)));
  }
  return true;
}

/// Re-queue received files for sending. The original download directory is
/// the only place their absolute paths can be recovered from History.
Future<void> _resend(
  BuildContext context,
  WidgetRef ref,
  Transfer transfer,
) async {
  final root = Directory(transfer.saveDirectory!);
  final entries = <SelectedEntry>[];
  for (final file in transfer.files) {
    if (file.isDirectory) continue;
    final absolute = p.join(root.path, file.relativePath);
    final saved = File(absolute);
    if (!saved.existsSync()) continue;
    entries.add(
      SelectedEntry(
        relativePath: file.relativePath,
        absolutePath: absolute,
        size: saved.lengthSync(),
      ),
    );
  }
  if (entries.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.resendFilesMissing)));
    return;
  }
  ref.read(resendFilesProvider.notifier).queue(entries);
  context.go('/send');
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
            if (transfer.direction == TransferDirection.incoming &&
                transfer.saveDirectory != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _resend(context, ref, transfer),
                icon: const Icon(Icons.send_outlined),
                label: Text(l10n.sendAgain),
              ),
            ],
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
