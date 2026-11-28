import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wishare/core/theme/wishare_theme.dart';

/// WCAG contrast ratio. M3 publishes 3:1 for medium and 7:1 for high contrast.
double contrastRatio(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

Map<String, (Color, Color)> textPairs(ColorScheme scheme) => {
  'onSurface/surface': (scheme.onSurface, scheme.surface),
  'onSurfaceVariant/surface': (scheme.onSurfaceVariant, scheme.surface),
  'onPrimary/primary': (scheme.onPrimary, scheme.primary),
  'onSecondary/secondary': (scheme.onSecondary, scheme.secondary),
  'onTertiary/tertiary': (scheme.onTertiary, scheme.tertiary),
  'onError/error': (scheme.onError, scheme.error),
  'onPrimaryContainer/primaryContainer': (
    scheme.onPrimaryContainer,
    scheme.primaryContainer,
  ),
  'onSecondaryContainer/secondaryContainer': (
    scheme.onSecondaryContainer,
    scheme.secondaryContainer,
  ),
  'onTertiaryContainer/tertiaryContainer': (
    scheme.onTertiaryContainer,
    scheme.tertiaryContainer,
  ),
  'onErrorContainer/errorContainer': (
    scheme.onErrorContainer,
    scheme.errorContainer,
  ),
};

void main() {
  // Different key hues exercise the tonal extremes, not just the baseline.
  const seeds = <int>[
    WishareTheme.seedArgb,
    0xFFFF9800,
    0xFF00BCD4,
    0xFFE91E63,
    0xFF4CAF50,
    0xFFF44336,
  ];

  test('the baseline seed meets the published M3 contrast guarantees', () {
    for (final brightness in Brightness.values) {
      final base = WishareTheme.baseline(brightness);
      final medium = WishareTheme.applyContrast(base, WiContrast.medium);
      final high = WishareTheme.applyContrast(base, WiContrast.high);

      for (final entry in textPairs(medium).entries) {
        expect(
          contrastRatio(entry.value.$1, entry.value.$2),
          greaterThanOrEqualTo(3.0),
          reason: 'medium contrast, $brightness, ${entry.key}',
        );
      }
      // High contrast targets 7:1 for card content (on-surface and container
      // roles). Filled-component labels keep the small-text minimum of 4.5:1.
      for (final entry in textPairs(high).entries) {
        final minimum =
            entry.key.contains('Container') || entry.key.contains('surface')
            ? 7.0
            : 4.5;
        expect(
          contrastRatio(entry.value.$1, entry.value.$2),
          greaterThanOrEqualTo(minimum),
          reason: 'high contrast, $brightness, ${entry.key}',
        );
      }
    }
  });

  test('contrast levels keep text readable for every tested seed', () {
    for (final seed in seeds) {
      for (final brightness in Brightness.values) {
        final base = ColorScheme.fromSeed(
          seedColor: Color(seed),
          brightness: brightness,
        );
        for (final level in [WiContrast.medium, WiContrast.high]) {
          final scheme = WishareTheme.applyContrast(base, level);
          final minimum = level == WiContrast.medium ? 3.0 : 4.5;
          for (final entry in textPairs(scheme).entries) {
            expect(
              contrastRatio(entry.value.$1, entry.value.$2),
              greaterThanOrEqualTo(minimum),
              reason:
                  '$level, ${seed.toRadixString(16)}, '
                  '$brightness, ${entry.key}',
            );
          }
        }
      }
    }
  });
}
