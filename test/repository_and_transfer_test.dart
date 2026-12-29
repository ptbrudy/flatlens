import 'dart:io';
import 'dart:typed_data';

import 'package:flatlens/data/visit_repository.dart';
import 'package:flatlens/models/app_settings.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flatlens/services/package_transfer_service.dart';
import 'package:flatlens/services/pdf_export_service.dart';
import 'package:flatlens/services/reminder_service.dart';
import 'package:flatlens/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late File sourcePhoto;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    temp = await Directory.systemTemp.createTemp('flatlens_test_');
    sourcePhoto = File(p.join(temp.path, 'src.jpg'));
    await sourcePhoto.writeAsBytes(<int>[0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);
  });

  tearDown(() => temp.delete(recursive: true));

  VisitRepository openRepository([String name = 'a']) => VisitRepository(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: p.join(temp.path, '$name.db'),
        photosDirectoryOverride: Directory(p.join(temp.path, 'photos_$name')),
      );

  AppController controllerFor(VisitRepository repo, [FakeReminders? reminders]) => AppController(
        visitRepository: repo,
        reminderService: reminders ?? FakeReminders(),
      );

  group('Storage', () {
    test('photos survive taking them, editing the flat and restarting the app', () async {
      var repo = openRepository();
      var app = controllerFor(repo);
      await app.initialize();
      final visit = await app.createBlankVisit(defaultTitle: 'Loft');
      expect(
        await app.addPhoto(
          visitId: visit.id,
          sourcePath: sourcePhoto.path,
          tag: PhotoTag.defect,
        ),
        isTrue,
      );
      await app.upsertVisit(app.findById(visit.id)!.copyWith(title: 'Loft, renamed'));
      await app.updatePhoto(app.findById(visit.id)!.photos.single.copyWith(note: 'Crack'));
      await repo.close();

      repo = openRepository();
      app = controllerFor(repo);
      await app.initialize();
      final loaded = app.findById(visit.id)!;
      expect(loaded.title, 'Loft, renamed');
      expect(loaded.photos.single.note, 'Crack');
      expect(File(loaded.photos.single.filePath).existsSync(), isTrue);

      await app.deleteVisit(visit.id);
      expect(await repo.getAllVisits(), isEmpty);
      expect(File(loaded.photos.single.filePath).existsSync(), isFalse);
      await repo.close();
    });

    test('every field comes back as it was saved', () async {
      final repo = openRepository();
      final visit = makeVisit('full').copyWith(
        status: VisitStatus.applied,
        isFavorite: true,
        floor: 0,
        rooms: 3,
        appointmentAt: DateTime(2027, 1, 8, 18, 30),
        reminderMinutes: 120,
        windows: const <FlatWindow>[FlatWindow(id: 'w', azimuth: 190, name: 'Balcony')],
        noise: const <NoiseReading>[NoiseReading(slot: DaySlot.night, closedAvg: 38)],
        questions: const <VisitQuestion>[VisitQuestion(key: 'pets', answer: 'Yes')],
        pros: const <String>['Quiet'],
        cons: const <String>['Small kitchen'],
        checklist: const <String, CheckRating>{'dampness': CheckRating.good},
      );
      await repo.upsertVisit(visit);
      final loaded = (await repo.getVisit('full'))!;
      expect(loaded.toJson(), visit.toJson());
      await repo.close();
    });

    test('a version 1 database is upgraded with its photos', () async {
      final path = p.join(temp.path, 'a.db');
      final old = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
              CREATE TABLE visits (id TEXT PRIMARY KEY, title TEXT, address TEXT,
                neighborhood TEXT, listing_url TEXT, created_at TEXT, updated_at TEXT,
                area_sqm REAL, rooms INTEGER, floor INTEGER, has_elevator INTEGER,
                commute_minutes INTEGER, location_rating INTEGER, notes TEXT,
                advertised_rent REAL, community_fees REAL, utilities_estimate REAL,
                deposit_months REAL, agency_fee REAL, other_initial_costs REAL,
                latitude REAL, longitude REAL, facade_azimuth REAL, obstruction TEXT,
                closed_avg_db REAL, closed_peak_db REAL, open_avg_db REAL, open_peak_db REAL,
                checklist_json TEXT)''');
            await db.execute('''
              CREATE TABLE visit_photos (id TEXT PRIMARY KEY, visit_id TEXT, file_path TEXT,
                tag TEXT, note TEXT, captured_at TEXT,
                FOREIGN KEY (visit_id) REFERENCES visits(id) ON DELETE CASCADE)''');
            await db.insert('visits', <String, Object?>{
              'id': 'old',
              'title': 'Old flat',
              'created_at': '2026-01-01T10:00:00',
              'updated_at': '2026-01-01T10:00:00',
              'advertised_rent': 900.0,
              'facade_azimuth': 170.0,
              'obstruction': 'open',
              'closed_avg_db': 41.0,
              'checklist_json': '{"dampness":"poor"}',
            });
            await db.insert('visit_photos', <String, Object?>{
              'id': 'ph',
              'visit_id': 'old',
              'file_path': '/old/container/ph.jpg',
              'tag': 'defect',
              'note': '',
              'captured_at': '2026-01-01T10:00:00',
            });
          },
        ),
      );
      await old.close();

      final repo = openRepository();
      final visit = (await repo.getVisit('old'))!;
      expect(visit.advertisedRent, 900);
      expect(visit.windows.single.azimuth, 170);
      expect(visit.windows.single.obstruction, ObstructionLevel.open);
      expect(visit.closedWindowAvgDb, 41);
      expect(visit.ratingFor('dampness'), CheckRating.poor);
      // The stored absolute path is replaced by the current photo folder.
      expect(p.dirname(visit.photos.single.filePath), p.join(temp.path, 'photos_a'));
      await repo.close();
    });

    test('a failed save is reported, not hidden', () async {
      final app = AppController(
        visitRepository: FakeVisitRepository(failWrites: true),
        reminderService: FakeReminders(),
      );
      final problem = app.problems.first;
      await app.createBlankVisit(defaultTitle: 'Loft');
      expect(await problem, AppProblem.save);
    });
  });

  group('Files', () {
    Future<(AppController, VisitRepository, FlatVisit)> phoneWithFlat(String name) async {
      final repo = openRepository(name);
      final app = controllerFor(repo);
      await app.initialize();
      final visit = await app.createBlankVisit(defaultTitle: 'Loft $name');
      await app.addPhoto(
        visitId: visit.id,
        sourcePath: sourcePhoto.path,
        tag: PhotoTag.living,
      );
      final photo = app.findById(visit.id)!.photos.single;
      await app.upsertVisit(app.findById(visit.id)!.copyWith(coverPhotoId: photo.id));
      return (app, repo, app.findById(visit.id)!);
    }

    test('a shared flat arrives with its photo, cover and custom checklist', () async {
      final (sender, senderRepo, visit) = await phoneWithFlat('a');
      await sender.addChecklistItem('Bike room');
      final item = sender.settings.checklist.single;
      await sender.upsertVisit(
        visit.copyWith(checklist: <String, CheckRating>{item.key: CheckRating.good}),
      );
      final bytes = await PackageTransferService.encodeVisitPackage(
        sender.findById(visit.id)!,
        settings: sender.settings,
      );

      final (receiver, receiverRepo, own) = await phoneWithFlat('b');
      final file = PackageTransferService.open(bytes);
      expect(file.isBackup, isFalse);
      expect(await receiver.importFile(file), isTrue);
      expect(receiver.visits.length, 2);
      final imported = receiver.visits.firstWhere((v) => v.id != own.id);
      expect(imported.id, isNot(visit.id));
      expect(imported.coverPhoto!.id, imported.photos.single.id);
      expect(File(imported.photos.single.filePath).readAsBytesSync().length, 8);
      expect(receiver.settings.visibleChecklist.last.label, 'Bike room');
      await senderRepo.close();
      await receiverRepo.close();
    });

    test('a backup can be added without duplicates, or replace everything', () async {
      final (app, repo, visit) = await phoneWithFlat('a');
      await app.updateSettings(app.settings.copyWith(monthlyBudget: 950));
      final bytes = await PackageTransferService.encodeBackup(app.visits, app.settings);
      final file = PackageTransferService.open(bytes);
      expect(file.isBackup, isTrue);
      expect(file.visitCount, 1);

      await app.importFile(file);
      expect(app.visits.length, 1, reason: 'the flat was already there');

      await app.createBlankVisit(defaultTitle: 'Another');
      await app.updateSettings(app.settings.copyWith(monthlyBudget: 2000));
      expect(await app.importFile(file, replace: true), isTrue);
      expect(app.visits.single.id, visit.id);
      expect(app.settings.monthlyBudget, 950);
      expect(File(app.visits.single.photos.single.filePath).existsSync(), isTrue);

      final reloaded = await repo.getAllVisits();
      expect(reloaded.single.photos.length, 1);
      await repo.close();
    });

    test('anything else is rejected', () {
      expect(
        () => PackageTransferService.open(Uint8List.fromList(<int>[1, 2, 3])),
        throwsFormatException,
      );
    });
  });

  group('Reminders', () {
    test('follow the appointment and stop when the flat is no longer pending', () async {
      final reminders = FakeReminders();
      final app = AppController(
        visitRepository: FakeVisitRepository(),
        reminderService: reminders,
      );
      final visit = await app.createBlankVisit(defaultTitle: 'Loft');
      final at = DateTime.now().add(const Duration(days: 2));
      await app.upsertVisit(visit.copyWith(appointmentAt: at, reminderMinutes: 60));
      expect(reminders.scheduled[visit.id], at.subtract(const Duration(hours: 1)));

      await app.upsertVisit(app.findById(visit.id)!.copyWith(status: VisitStatus.discarded));
      expect(reminders.scheduled, isEmpty);
    });

    test('are not scheduled in the past', () {
      final now = DateTime(2026, 6, 1, 12);
      final visit = makeVisit('r').copyWith(
        appointmentAt: now.add(const Duration(minutes: 20)),
        reminderMinutes: 60,
      );
      expect(AppController.reminderTime(visit, now: now), isNull);
    });

    test('keep the same id between runs', () {
      expect(ReminderService.notificationId('abc'), 0x1a47e90b & 0x7fffffff);
    });
  });

  test('both PDFs are created, even with a missing photo, accents and emoji', () async {
    final visit = makeVisit('pdf', title: 'Ático 🏠 en Malasaña').copyWith(
      advertisedRent: 1300,
      notes: 'Precio 1.300 € – negociable 👍',
      pros: const <String>['Luz'],
      questions: const <VisitQuestion>[VisitQuestion(key: 'pets', answer: 'Sí')],
      windows: const <FlatWindow>[FlatWindow(id: 'w', azimuth: 180)],
      photos: <VisitPhoto>[
        VisitPhoto(
          id: 'x',
          visitId: 'pdf',
          filePath: '/missing.jpg',
          tag: PhotoTag.defect,
          capturedAt: DateTime(2026),
        ),
      ],
    );
    final report = await PdfExportService.buildInspectionReportBytes(
      visit: visit,
      settings: const AppSettings(),
      reportTitle: 'Informe',
      scoreLabel: 'Nota',
      costSectionTitle: 'Costes',
      advertisedRentLabel: 'Alquiler',
      realMonthlyLabel: 'Real',
      moveInCashLabel: 'Entrada',
      areaLabel: 'Superficie',
      solarSectionTitle: 'Sol',
      summerLabel: 'Verano',
      winterLabel: 'Invierno',
      noiseSectionTitle: 'Ruido',
      closedLabel: 'Cerrada',
      openLabel: 'Abierta',
      checklistSectionTitle: 'Checklist',
      photosSectionTitle: 'Fotos',
      checklistLabelFor: (i) => i.key,
      ratingLabelFor: (r) => r.name,
      photoTagLabelFor: (t) => t.name,
      notesLabel: 'Notas',
      directionLabelFor: (d) => d,
      questionLabelFor: (q) => q.key,
      questionsTitle: 'Preguntas',
      prosTitle: 'A favor',
      consTitle: 'En contra',
    );
    final deposit = await PdfExportService.buildDepositHandoverBytes(
      visit: visit,
      title: 'Acta',
      subtitle: 'Registro',
      noDefectsLabel: 'Sin defectos',
      photoMissingLabel: 'Foto no disponible',
      photoTagLabelFor: (t) => t.name,
    );
    for (final bytes in <Uint8List>[report, deposit]) {
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    }
    final out = Platform.environment['PDF_OUT'];
    if (out != null) await File(p.join(out, 'informe.pdf')).writeAsBytes(report);
  });
}
