import 'package:flatlens/main.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flatlens/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  late AppController controller;
  late FakeVisitRepository repository;

  Future<void> boot(WidgetTester tester, {double textScale = 1}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'locale_code': 'en'});
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    repository = FakeVisitRepository();
    controller = AppController(visitRepository: repository, reminderService: FakeReminders());
    await controller.initialize();
    await tester.pumpWidget(FlatLensApp(controller: controller));
    await tester.pumpAndSettle();
  }

  testWidgets('samples load, filter by status and open', (tester) async {
    await boot(tester);
    await tester.tap(find.text('Load 3 Sample Flats'));
    await tester.pumpAndSettle();
    expect(find.text('Sunny Quiet Loft'), findsOneWidget);

    final visited = find.widgetWithText(FilterChip, 'Visited');
    await tester.ensureVisible(visited);
    await tester.pumpAndSettle();
    await tester.tap(visited);
    await tester.pumpAndSettle();
    expect(find.text('Sunny Quiet Loft'), findsOneWidget);
    expect(find.text('Balanced Park Apartment'), findsNothing);

    await tester.tap(find.text('Sunny Quiet Loft'));
    await tester.pumpAndSettle();
    for (final tab in <String>['Measure', 'Costs', 'Notes', 'Summary']) {
      await tester.tap(find.widgetWithText(Tab, tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('typing a rent with a thousands separator is saved right', (tester) async {
    await boot(tester);
    await tester.tap(find.text('Start First Visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Costs'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Advertised Rent'), '1.250');
    await tester.pumpAndSettle();
    expect(repository.visits.values.single.advertisedRent, 1250);
  });

  testWidgets('the guided visit runs to the end and marks the flat as visited', (tester) async {
    await boot(tester);
    await tester.tap(find.text('Start First Visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start guided visit'));
    await tester.pumpAndSettle();
    for (int i = 0; i < 6; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Finish visit'));
    await tester.pumpAndSettle();
    expect(repository.visits.values.single.status, VisitStatus.visited);
  });

  testWidgets('a failed save tells the user', (tester) async {
    await boot(tester);
    repository.failWrites = true;
    await tester.tap(find.text('Load 3 Sample Flats'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Could not save'), findsOneWidget);
  });

  for (final scale in <double>[1, 1.6]) {
    testWidgets('every screen fits in the six languages at ${scale}x text', (tester) async {
      await boot(tester, textScale: scale);
      await controller.loadSampleVisits();
      final id = controller.visits.first.id;
      await controller.upsertVisit(
        controller.findById(id)!.copyWith(
              status: VisitStatus.toVisit,
              appointmentAt: DateTime.now().add(const Duration(days: 1)),
              reminderMinutes: 60,
            ),
      );
      final title = controller.findById(id)!.title;
      for (final code in <String>['en', 'es', 'fr', 'de', 'it', 'pt']) {
        await controller.updateSettings(controller.settings.copyWith(localeCode: code));
        await tester.pumpAndSettle();
        for (final icon in <IconData>[
          Icons.balance_rounded,
          Icons.tune_rounded,
          Icons.apartment_rounded,
        ]) {
          await tester.tap(
            find.descendant(of: find.byType(NavigationBar), matching: find.byIcon(icon)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$code $icon');
        }
        // The banner for the next appointment is always at the top.
        final banner = find.textContaining(title).first;
        await tester.ensureVisible(banner);
        await tester.pumpAndSettle();
        await tester.tap(banner);
        await tester.pumpAndSettle();
        for (int i = 0; i < 4; i++) {
          await tester.tap(find.byType(Tab).at(i));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$code tab $i');
        }
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
    });
  }
}
