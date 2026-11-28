import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wishare/core/models/settings.dart';
import 'package:wishare/core/state/providers.dart';
import 'package:wishare/features/settings/settings_screen.dart';
import 'package:wishare/l10n/app_localizations.dart';
import 'package:wishare/l10n/app_localizations_ar.dart';
import 'package:wishare/shared/format.dart';
import 'package:wishare/shared/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every ARB key is translated in every locale', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final ar = jsonDecode(
      File('lib/l10n/app_ar.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final englishKeys = en.keys.where((key) => !key.startsWith('@')).toSet();
    final arabicKeys = ar.keys.where((key) => !key.startsWith('@')).toSet();
    expect(arabicKeys, equals(englishKeys));
  });

  test('locale round-trips through settings JSON, including clearing it', () {
    final settings = AppSettings.initial('/tmp/wishare').copyWith(locale: 'ar');
    expect(settings.locale, 'ar');
    expect(AppSettings.fromJson(settings.toJson(), '/tmp').locale, 'ar');

    final system = settings.copyWith(locale: null);
    expect(system.locale, isNull);
    expect(AppSettings.fromJson(system.toJson(), '/tmp').locale, isNull);
  });

  test('ETA formatting uses locale-supplied units', () {
    final ar = AppLocalizationsAr();
    final details = formatProgressDetails(
      speed: 1024,
      remainingBytes: 60 * 1024,
      etaLabel: ar.etaPrefix,
      secondsUnit: ar.etaSecondsUnit,
      minutesUnit: ar.etaMinutesUnit,
      hoursUnit: ar.etaHoursUnit,
    );
    expect(details, contains('د'));
    expect(details, contains('ث'));
    expect(details, isNot(contains('ETA')));
  });

  testWidgets('Arabic locale resolves Arabic strings and RTL direction', (
    tester,
  ) async {
    late TextDirection direction;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            direction = Directionality.of(context);
            return Text(context.l10n.navSend);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('إرسال'), findsOneWidget);
    expect(direction, TextDirection.rtl);
  });

  testWidgets('language picker persists the selected locale', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = _CapturingSettingsController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith(() => controller)],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    await tester.ensureVisible(find.text('العربية'));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(controller.latest.locale, 'ar');
    expect(l10nForLocale(const Locale('ar')).navSend, 'إرسال');
  });
}

class _CapturingSettingsController extends SettingsController {
  AppSettings _current = AppSettings.initial('/tmp/wishare');

  AppSettings get latest => _current;

  @override
  Future<AppSettings> build() async => _current;

  @override
  Future<void> updateSettings(
    AppSettings Function(AppSettings current) change,
  ) async {
    _current = change(_current);
    state = AsyncData(_current);
  }
}
