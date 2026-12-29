@Tags(<String>['screenshots'])
library;

import 'dart:convert';

import 'package:flatlens/main.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flatlens/screens/guided_visit_screen.dart';
import 'package:flatlens/screens/noise_meter_screen.dart';
import 'package:flatlens/screens/solar_visor_screen.dart';
import 'package:flatlens/screens/visit_cockpit_screen.dart';
import 'package:flatlens/state/app_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

Future<void> _loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('screens ${mode.name}', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'locale_code': 'es',
        'theme_mode': mode.name,
      });
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final app = AppController(
        visitRepository: FakeVisitRepository(),
        reminderService: FakeReminders(),
      );
      await app.initialize();
      await tester.pumpWidget(FlatLensApp(controller: app));
      await tester.pumpAndSettle();

      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${mode.name}_$name.png'),
        );
      }

      await shot('00_vacio');
      await app.loadSampleVisits();
      final pending = await app.createBlankVisit(defaultTitle: 'Ático en Lavapiés');
      await app.upsertVisit(
        pending.copyWith(
          neighborhood: 'Lavapiés',
          floor: 5,
          areaSqm: 52,
          advertisedRent: 1050,
          appointmentAt: DateTime.now().add(const Duration(days: 1)),
          reminderMinutes: 60,
        ),
      );
      final loft = app.visits.firstWhere((v) => v.isFavorite);
      await app.upsertVisit(
        loft.copyWith(
          pros: <String>['Muy luminoso', 'Dormitorio a patio'],
          cons: <String>['Cocina pequeña'],
          questions: <VisitQuestion>[
            const VisitQuestion(key: 'included', answer: 'Agua y comunidad'),
          ],
        ),
      );
      await shot('01_lista');

      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      Future<void> page(String name, Widget screen, {double scroll = 0}) async {
        navigator.push(MaterialPageRoute<void>(builder: (_) => screen));
        await tester.pumpAndSettle();
        await shot(name);
        if (scroll > 0) {
          await tester.drag(find.byType(Scrollable).last, Offset(0, -scroll));
          await shot('${name}_abajo');
        }
        navigator.pop();
        await tester.pumpAndSettle();
      }

      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => VisitCockpitScreen(visitId: loft.id, controller: app),
        ),
      );
      await shot('02_ficha');
      for (final (i, name) in <String>['resumen', 'medir', 'costes', 'notas'].indexed) {
        if (i == 0) continue;
        await tester.tap(find.byType(Tab).at(i));
        await shot('03_$name');
      }
      navigator.pop();
      await tester.pumpAndSettle();

      final current = app.findById(loft.id)!;
      await page(
        '04_ficha_pendiente',
        VisitCockpitScreen(visitId: pending.id, controller: app),
      );
      await page(
        '05_visor',
        SolarVisorScreen(visit: current, onSave: app.upsertVisit, compass: FakeCompass()),
        scroll: 620,
      );
      await page(
        '06_ruido',
        NoiseMeterScreen(visit: current, calibrationOffsetDb: 0, onSave: app.upsertVisit),
      );
      await page('07_guiada', GuidedVisitScreen(visitId: pending.id, controller: app));

      await tester.tap(find.byIcon(Icons.balance_rounded).last);
      await shot('08_comparar');
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -900));
      await shot('08_comparar_abajo');
      await tester.tap(find.byIcon(Icons.tune_rounded).last);
      await shot('09_ajustes');
    });
  }
}
