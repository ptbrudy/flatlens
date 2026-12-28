import 'package:flatlens/main.dart';
import 'package:flatlens/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('FlatLens boots, loads sample visits, opens Compare radar, and switches all 6 locales', (
    tester,
  ) async {
    final controller = AppController();
    await controller.initialize();

    await tester.pumpWidget(FlatLensApp(controller: controller));
    await tester.pumpAndSettle();

    // Empty state visible with Load 3 Sample Flats button
    expect(find.text('FlatLens'), findsOneWidget);
    expect(find.text('Load 3 Sample Flats'), findsOneWidget);

    await tester.tap(find.text('Load 3 Sample Flats'));
    await tester.pumpAndSettle();

    expect(find.text('Sunny Quiet Loft'), findsOneWidget);
    expect(find.text('Central Avenue Studio'), findsOneWidget);

    // Navigate to Compare tab
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('Radar Comparator'), findsOneWidget);
    expect(find.text('SELECT UP TO 3 FLATS'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('YOUR PRIORITIES'), findsOneWidget);

    // Switch through all 6 supported locales cleanly
    for (final code in <String>['es', 'fr', 'de', 'it', 'pt', 'en']) {
      await controller.updateSettings(controller.settings.copyWith(localeCode: code));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // Confirm English restored
    expect(find.text('Radar Comparator'), findsOneWidget);
  });
}
