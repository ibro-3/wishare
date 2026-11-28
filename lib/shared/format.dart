String formatSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

/// Human-readable transfer rate. Returns an empty string until the first
/// progress update, so callers can hide the separator until there is a value.
String formatSpeed(double bytesPerSecond, {String secondsUnit = 's'}) =>
    bytesPerSecond.isFinite && bytesPerSecond > 0
    ? '${formatSize(bytesPerSecond.toInt())}/$secondsUnit'
    : '';

/// Compact " · phase · rate · ETA" suffix shared by the send progress row and
/// the transfer detail sheet. [leading] is used where byte counts are shown.
String formatProgressDetails({
  required double speed,
  required int remainingBytes,
  String? phase,
  String? leading,
  String etaLabel = 'ETA',
  String secondsUnit = 's',
  String minutesUnit = 'm',
  String hoursUnit = 'h',
}) {
  final rate = formatSpeed(speed, secondsUnit: secondsUnit);
  final eta = formatEta(
    remainingBytes,
    speed,
    secondsUnit: secondsUnit,
    minutesUnit: minutesUnit,
    hoursUnit: hoursUnit,
  );
  return [
    if (leading != null && leading.isNotEmpty) leading,
    if (phase != null && phase.isNotEmpty) phase,
    if (rate.isNotEmpty) rate,
    if (eta.isNotEmpty) '$etaLabel $eta',
  ].map((part) => ' · $part').join();
}

/// Estimated time to transfer [remainingBytes] at [bytesPerSecond].
/// Returns an empty string when there is not enough information to estimate.
String formatEta(
  int remainingBytes,
  double bytesPerSecond, {
  String secondsUnit = 's',
  String minutesUnit = 'm',
  String hoursUnit = 'h',
}) {
  if (remainingBytes <= 0 || !bytesPerSecond.isFinite || bytesPerSecond <= 0) {
    return '';
  }
  final seconds = (remainingBytes / bytesPerSecond).ceil();
  if (seconds < 60) return '$seconds$secondsUnit';
  final minutes = seconds ~/ 60;
  if (minutes < 60) {
    return '$minutes$minutesUnit ${seconds % 60}$secondsUnit';
  }
  return '${minutes ~/ 60}$hoursUnit ${minutes % 60}$minutesUnit';
}
