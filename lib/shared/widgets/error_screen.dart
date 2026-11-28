import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

/// Fallback for unknown routes and malformed deep links. Keeps the user in the
/// app instead of showing a blank screen or a raw exception.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({this.error, super.key});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pageNotFound)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outlined,
                size: 56,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(l10n.pageNotFound, style: text.titleMedium),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  '$error',
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.goNamed('send'),
                child: Text(l10n.goToSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
