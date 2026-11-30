import 'package:flutter/services.dart';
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

          // From the responsive-layout skill: read the parent's allocated width
          // and switch to a two-column layout on wide screens. My design
          // decision: 840dp breakpoint and a 420dp cap on each pane.
          Widget qrSurface() => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: QrImageView(
              data: payload!.toQrUri(),
              version: QrVersions.auto,
              size: 220,
              backgroundColor: scheme.surfaceContainerLow,
            ),
          );

          Widget pinDetails() => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.orEnterPin,
                style: text.labelLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                payload!.pin,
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
                onPressed: () =>
                    ref.read(networkProvider.notifier).generatePairingCode(),
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.newCode),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: payload.toQrUri()),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.linkCopied)),
                  );
                },
                icon: const Icon(Icons.copy),
                label: Text(context.l10n.copyLink),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(context.l10n.done),
              ),
            ],
          );

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 680;
                    if (payload == null) {
                      return Column(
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
                          FilledButton(
                            onPressed: () => ref
                                .read(networkProvider.notifier)
                                .generatePairingCode(),
                            child: Text(context.l10n.generatePairingCode),
                          ),
                        ],
                      );
                    }
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 320,
                                ),
                                child: qrSurface(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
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
                                pinDetails(),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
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
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: qrSurface(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        pinDetails(),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
