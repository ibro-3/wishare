import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wishare/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches on device and exposes the Send tab', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: WishareApp()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    // Shell + Send screen render on a real device, no missing Material/l10n.
    expect(find.byType(NavigationBar), findsWidgets);
    expect(find.text('Send to'), findsWidgets);
    expect(find.text('Pair'), findsWidgets);
    // New drop-zone hint is present on a real Android build.
    expect(find.text('or click to browse'), findsOneWidget);
  });
}
