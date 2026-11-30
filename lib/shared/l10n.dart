import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_ar.dart';
import '../l10n/app_localizations_de.dart';
import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_es.dart';
import '../l10n/app_localizations_fr.dart';

/// My design decision (not in the localization skill): a context without a
/// `MaterialApp` localizations delegate falls back to English. Production apps
/// always supply `AppLocalizations.delegate` through `WishareApp`; the fallback
/// keeps standalone widgets in widget tests and previews renderable.
final AppLocalizations _fallback = AppLocalizationsEn();

extension WiL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _fallback;
}

/// Resolves a [locale] to a concrete localizations instance without needing a
/// `BuildContext`. Used for values that `MaterialApp` reads above its own
/// localizations scope, such as its `title`, and for native tray/notification
/// strings that have no widget context at all.
AppLocalizations l10nForLocale(Locale? locale) =>
    switch (locale?.languageCode) {
      'ar' => AppLocalizationsAr(),
      'de' => AppLocalizationsDe(),
      'es' => AppLocalizationsEs(),
      'fr' => AppLocalizationsFr(),
      _ => _fallback,
    };

Locale? _appLocale;

/// My design decision (not in M3): publish the chosen locale so platform
/// services without a `BuildContext` can render localized text.
void setAppLocale(Locale? locale) => _appLocale = locale;

/// Localizations for the locale currently selected in the app.
AppLocalizations get currentL10n => l10nForLocale(_appLocale);

/// Parses a stored locale code such as `ar` or `zh_CN`.
Locale localeFromCode(String code) {
  final parts = code.split('_');
  return Locale(parts.first, parts.length > 1 ? parts[1] : null);
}
