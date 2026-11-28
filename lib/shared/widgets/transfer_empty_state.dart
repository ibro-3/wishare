import 'package:material_ui/material_ui.dart';

import '../../core/theme/wishare_shape.dart';
import '../../core/theme/wishare_type.dart';

/// Consistent "nothing here yet" state for the transfer screens.
///
/// From M3: headlines use the emphasized type scale and the icon sits in a
/// `primary container` role. My design decisions (not in M3): the 40dp circle
/// around the icon and the optional trailing action button.
class TransferEmptyState extends StatelessWidget {
  const TransferEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // From M3: abstract shapes are decoration only, never behind
            // text-heavy containers. My design decision: a static, low-emphasis
            // silhouette behind the icon.
            Stack(
              alignment: Alignment.center,
              children: [
                IgnorePointer(
                  child: Opacity(
                    opacity: 0.35,
                    child: Transform.rotate(
                      angle: -0.12,
                      child: Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          color: scheme.tertiaryContainer,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(WiRadius.extraLarge),
                            bottomRight: Radius.circular(WiRadius.full),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: Icon(icon, size: 40),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: context.emphasizedText.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, style: text.bodySmall, textAlign: TextAlign.center),
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(WiRadius.full),
                  ),
                  textStyle: context.emphasizedText.labelLarge,
                ),
                onPressed: onAction,
                icon: const Icon(Icons.link),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
