import 'package:material_ui/material_ui.dart';

import '../../core/theme/wishare_shape.dart';
import '../format.dart';
import '../l10n.dart';

/// Exceptional transfer phases get a small semantic chip; the ordinary
/// transferring phase stays text-only so long transfers remain calm.
enum WiTransferPhaseTone { none, paused, attention, error }

/// One progress row shared by the Send and Receive screens.
///
/// From M3: the indicator uses `primary`, the track uses `secondary container`
/// and `label small` is the supporting-text style (all set in WishareTheme).
/// My design decision (not in M3): fold the percentage, byte counts, phase,
/// rate and ETA into a single two-line row so both screens describe a transfer
/// in exactly the same way.
class TransferProgress extends StatelessWidget {
  const TransferProgress({
    required this.progress,
    required this.transferredBytes,
    required this.totalBytes,
    this.speed = 0,
    this.phase,
    this.phaseTone = WiTransferPhaseTone.none,
    this.semanticsLabel,
    this.action,
    super.key,
  });

  final double progress;
  final int transferredBytes;
  final int totalBytes;
  final double speed;
  final String? phase;
  final WiTransferPhaseTone phaseTone;
  final String? semanticsLabel;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final action = this.action;
    // Colour reinforces the text and icon; it is never the only signal.
    final showChip = phase != null && phaseTone != WiTransferPhaseTone.none;
    final details = formatProgressDetails(
      speed: speed,
      remainingBytes: totalBytes - transferredBytes,
      phase: showChip ? null : phase,
      etaLabel: l10n.etaPrefix,
      secondsUnit: l10n.etaSecondsUnit,
      minutesUnit: l10n.etaMinutesUnit,
      hoursUnit: l10n.etaHoursUnit,
    );
    final byteCounts = l10n.progressBytes(
      formatSize(transferredBytes),
      formatSize(totalBytes),
    );
    final percent = (progress * 100).round();

    Widget? phaseChip;
    if (showChip) {
      final (
        Color background,
        Color foreground,
        IconData icon,
      ) = switch (phaseTone) {
        WiTransferPhaseTone.paused => (
          scheme.tertiaryContainer,
          scheme.onTertiaryContainer,
          Icons.pause_circle_outlined,
        ),
        WiTransferPhaseTone.attention => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          Icons.sync,
        ),
        WiTransferPhaseTone.error => (
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.error_outline,
        ),
        WiTransferPhaseTone.none => (
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
          Icons.info_outline,
        ),
      };
      phaseChip = Semantics(
        label: phase,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(WiRadius.small),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 4),
              Text(
                phase ?? '',
                style: text.labelSmall?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('$percent% · $byteCounts', style: text.bodySmall),
            ),
            if (phaseChip != null) ...[phaseChip, const SizedBox(width: 8)],
            ?action,
          ],
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(details, style: text.labelSmall),
        ],
        const SizedBox(height: 8),
        Semantics(
          label: semanticsLabel ?? l10n.transferProgress,
          value: '$percent percent, $byteCounts$details',
          child: LinearProgressIndicator(value: progress),
        ),
      ],
    );
  }
}
