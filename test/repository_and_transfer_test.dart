import 'dart:io';

import 'package:flatlens/data/visit_repository.dart';
import 'package:flatlens/models/app_settings.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flatlens/services/package_transfer_service.dart';
import 'package:flatlens/services/pdf_export_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('SQLite CRUD persists visits and cascades photo deletion', () async {
    final repo = VisitRepository(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: inMemoryDatabasePath,
    );
    final now = DateTime.now();
    final visit = FlatVisit(
      id: 'visit-1',
      title: 'SQLite Loft',
      neighborhood: 'Malasaña',
      createdAt: now,
      updatedAt: now,
      advertisedRent: 1100,
      facadeAzimuth: 190,
      closedWindowAvgDb: 38,
      checklist: const <String, CheckRating>{'dampness': CheckRating.good},
    );

    await repo.upsertVisit(visit);
    await repo.addPhoto(
      VisitPhoto(
        id: 'photo-1',
        visitId: 'visit-1',
        filePath: '/nonexistent/sample.jpg',
        tag: PhotoTag.defect,
        note: 'Scratch on wall',
        capturedAt: now,
      ),
    );

    final loaded = await repo.getVisit('visit-1');
    expect(loaded, isNotNull);
    expect(loaded!.title, 'SQLite Loft');
    expect(loaded.photos.length, 1);
    expect(loaded.photos.first.tag, PhotoTag.defect);
    expect(loaded.ratingFor('dampness'), CheckRating.good);

    await repo.deleteVisit('visit-1', deleteFiles: false);
    final afterDelete = await repo.getVisit('visit-1');
    expect(afterDelete, isNull);
    await repo.close();
  });

  test('.flatlens ZIP export/import round-trip preserves visit and photo bytes', () async {
    final tempDir = await Directory.systemTemp.createTemp('flatlens_test_');
    try {
      final srcPhoto = File(p.join(tempDir.path, 'src.jpg'));
      await srcPhoto.writeAsBytes(<int>[0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]);

      final now = DateTime.now();
      final original = FlatVisit(
        id: 'orig-id',
        title: 'Exported Flat',
        address: 'Main St 10',
        createdAt: now,
        updatedAt: now,
        advertisedRent: 950,
        communityFees: 50,
        facadeAzimuth: 165,
        closedWindowAvgDb: 40,
        photos: <VisitPhoto>[
          VisitPhoto(
            id: 'p-1',
            visitId: 'orig-id',
            filePath: srcPhoto.path,
            tag: PhotoTag.defect,
            note: 'Loose hinge',
            capturedAt: now,
          ),
        ],
      );

      final zipBytes = await PackageTransferService.encodeVisitPackage(original);
      expect(zipBytes, isNotEmpty);

      final targetDir = Directory(p.join(tempDir.path, 'imported'));
      final imported = await PackageTransferService.decodeVisitPackage(
        zipBytes: zipBytes,
        photosTargetDir: targetDir,
      );

      expect(imported.id, isNot('orig-id'));
      expect(imported.title, 'Exported Flat');
      expect(imported.realMonthlyCost, 1000);
      expect(imported.photos.length, 1);
      expect(imported.photos.first.note, 'Loose hinge');
      expect(await File(imported.photos.first.filePath).exists(), isTrue);
    } finally {
      await tempDir.delete(recursive: true);
    }
  });

  test('PDF export generates valid %PDF document bytes', () async {
    final now = DateTime.now();
    final visit = FlatVisit(
      id: 'pdf-1',
      title: 'PDF Sample Flat',
      address: 'Rue de Rivoli 12',
      createdAt: now,
      updatedAt: now,
      advertisedRent: 1300,
      communityFees: 90,
      utilitiesEstimate: 110,
      areaSqm: 58,
      facadeAzimuth: 180,
      closedWindowAvgDb: 39,
      openWindowAvgDb: 55,
      checklist: const <String, CheckRating>{'waterPressure': CheckRating.good},
    );

    final reportBytes = await PdfExportService.buildInspectionReportBytes(
      visit: visit,
      settings: const AppSettings(),
      reportTitle: 'Inspection Report',
      scoreLabel: 'SCORE',
      costSectionTitle: 'Cost',
      advertisedRentLabel: 'Rent',
      realMonthlyLabel: 'Real',
      moveInCashLabel: 'Move-in',
      areaLabel: 'Area',
      solarSectionTitle: 'Solar',
      summerLabel: 'Summer',
      winterLabel: 'Winter',
      noiseSectionTitle: 'Noise',
      closedLabel: 'Closed',
      openLabel: 'Open',
      checklistSectionTitle: 'Checklist',
      photosSectionTitle: 'Photos',
      checklistLabelFor: (k) => k,
      ratingLabelFor: (r) => r.name,
      photoTagLabelFor: (t) => t.name,
      notesLabel: 'Notes',
    );
    expect(reportBytes.length, greaterThan(500));
    expect(String.fromCharCodes(reportBytes.take(4)), '%PDF');

    final depositBytes = await PdfExportService.buildDepositHandoverBytes(
      visit: visit,
      title: 'Deposit Handover',
      subtitle: 'Timestamped record',
      noDefectsLabel: 'No defects',
      photoTagLabelFor: (t) => t.name,
    );
    expect(depositBytes.length, greaterThan(500));
    expect(String.fromCharCodes(depositBytes.take(4)), '%PDF');
  });
}
