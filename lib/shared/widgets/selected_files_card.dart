import 'package:material_ui/material_ui.dart';

import '../../core/network/transfer_coordinator.dart';
import '../format.dart';
import '../l10n.dart';

/// The sender's file selection, with per-item removal and a clear-all action.
///
/// From M3: list tiles carry the file name and supporting size text; icon
/// buttons are the standard way to expose a compact row action. My design
/// decisions (not in M3): the 12-item preview limit, the overflow count and
/// placing "Clear all" at the end of the card.
class SelectedFilesCard extends StatelessWidget {
  const SelectedFilesCard({
    required this.entries,
    required this.onRemove,
    required this.onClear,
    this.enabled = true,
    super.key,
  });

  final List<SelectedEntry> entries;
  final void Function(int index) onRemove;
  final VoidCallback onClear;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entries.length > 1)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: TextButton(
                  onPressed: enabled ? onClear : null,
                  child: Text(context.l10n.clearAll),
                ),
              ),
            ),
          for (var index = 0; index < entries.length && index < 12; index++)
            ListTile(
              leading: Icon(
                entries[index].isDirectory
                    ? Icons.folder
                    : Icons.insert_drive_file_outlined,
                color: scheme.onSurfaceVariant,
              ),
              title: Text(
                entries[index].relativePath,
                style: text.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: SizedBox(
                width: 120,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!entries[index].isDirectory)
                      Text(
                        formatSize(entries[index].size),
                        style: text.bodySmall,
                      ),
                    IconButton(
                      tooltip: context.l10n.removeItem(
                        entries[index].relativePath,
                      ),
                      icon: const Icon(Icons.close),
                      onPressed: enabled ? () => onRemove(index) : null,
                    ),
                  ],
                ),
              ),
            ),
          if (entries.length > 12)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                context.l10n.moreItems(entries.length - 12),
                style: text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
