import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/network/protocol.dart';
import '../../core/state/providers.dart';
import '../../core/theme/wishare_type.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/loading_indicator.dart';

class PairingScreen extends ConsumerWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final network = ref.watch(networkProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.showPairingCode)),
      body: network.when(
        loading: () => const WiLoadingIndicator(),
        error: (error, _) =>
            Center(child: Text(context.l10n.networkError(error))),
        data: (state) {
          final payload = state.qrPayload;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.letOtherScan,
                      style: text.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.pairingIntro,
                      style: text.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (payload == null)
                      FilledButton(
                        onPressed: () => ref
                            .read(networkProvider.notifier)
                            .generatePairingCode(),
                        child: Text(context.l10n.generatePairingCode),
                      )
                    else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: payload.toQrUri(),
                          version: QrVersions.auto,
                          size: 220,
                          backgroundColor: scheme.surfaceContainerLow,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        context.l10n.orEnterPin,
                        style: text.labelLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        payload.pin,
                        style: context.emphasizedText.headlineLarge?.copyWith(
                          letterSpacing: 8,
                          color: scheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.certificateFingerprintShort(
                          abbreviateFingerprint(payload.fingerprint),
                        ),
                        style: text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: () => ref
                            .read(networkProvider.notifier)
                            .generatePairingCode(),
                        icon: const Icon(Icons.refresh),
                        label: Text(context.l10n.newCode),
                      ),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: Text(context.l10n.done),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
