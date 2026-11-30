import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../l10n.dart';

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
    this.semanticsLabel,
    this.action,
    super.key,
  });

  final double progress;
  final int transferredBytes;
  final int totalBytes;
  final double speed;
  final String? phase;
  final String? semanticsLabel;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final action = this.action;
    final details = formatProgressDetails(
      speed: speed,
      remainingBytes: totalBytes - transferredBytes,
      phase: phase,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('$percent% · $byteCounts', style: text.bodySmall),
            ),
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
