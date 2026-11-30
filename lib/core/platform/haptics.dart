import 'package:flutter/services.dart';

/// Subtle, opt-out haptic feedback for meaningful interactions.
///
/// From M3: nothing — Material does not specify haptics. My design decision:
/// selection is a light click, confirmations are medium, completion is heavy,
/// and errors use a short vibrate. Every call is a no-op when disabled and on
/// platforms without a haptic engine (desktop, web, tests).
abstract final class WiHaptics {
  static bool _enabled = true;

  static void configure(bool enabled) => _enabled = enabled;

  static void selection() {
    if (_enabled) HapticFeedback.selectionClick();
  }

  static void confirm() {
    if (_enabled) HapticFeedback.mediumImpact();
  }

  static void success() {
    if (_enabled) HapticFeedback.heavyImpact();
  }

  static void warning() {
    if (_enabled) HapticFeedback.vibrate();
  }
}
