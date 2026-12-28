import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/visit.dart';

class VisitRepository {
  VisitRepository({
    DatabaseFactory? databaseFactoryOverride,
    String? databasePathOverride,
  })  : _dbFactory = databaseFactoryOverride,
        _dbPathOverride = databasePathOverride;

  final DatabaseFactory? _dbFactory;
  final String? _dbPathOverride;
  Database? _db;

  Future<Database> _database() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbFactory = _dbFactory ?? databaseFactory;
    final dbPath = _dbPathOverride ?? p.join(await getDatabasesPath(), 'flatlens.db');

    _db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE visits (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              address TEXT NOT NULL,
              neighborhood TEXT NOT NULL,
              listing_url TEXT NOT NULL,
              created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              area_sqm REAL NOT NULL,
              rooms INTEGER NOT NULL,
              floor INTEGER NOT NULL,
              has_elevator INTEGER NOT NULL,
              commute_minutes INTEGER NOT NULL,
              location_rating INTEGER NOT NULL,
              notes TEXT NOT NULL,
              advertised_rent REAL NOT NULL,
              community_fees REAL NOT NULL,
              utilities_estimate REAL NOT NULL,
              deposit_months REAL NOT NULL,
              agency_fee REAL NOT NULL,
              other_initial_costs REAL NOT NULL,
              latitude REAL NOT NULL,
              longitude REAL NOT NULL,
              facade_azimuth REAL,
              obstruction TEXT NOT NULL,
              closed_avg_db REAL,
              closed_peak_db REAL,
              open_avg_db REAL,
              open_peak_db REAL,
              checklist_json TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE visit_photos (
              id TEXT PRIMARY KEY,
              visit_id TEXT NOT NULL,
              file_path TEXT NOT NULL,
              tag TEXT NOT NULL,
              note TEXT NOT NULL,
              captured_at TEXT NOT NULL,
              FOREIGN KEY (visit_id) REFERENCES visits(id) ON DELETE CASCADE
            )
          ''');
        },
      ),
    );
    return _db!;
  }

  Future<List<FlatVisit>> getAllVisits() async {
    final db = await _database();
    final rows = await db.query('visits', orderBy: 'updated_at DESC');
    final photoRows = await db.query('visit_photos', orderBy: 'captured_at DESC');

    final photosByVisit = <String, List<VisitPhoto>>{};
    for (final row in photoRows) {
      final photo = _photoFromRow(row);
      photosByVisit.putIfAbsent(photo.visitId, () => <VisitPhoto>[]).add(photo);
    }

    return rows.map((row) {
      final id = row['id'] as String;
      return _visitFromRow(row, photosByVisit[id] ?? const <VisitPhoto>[]);
    }).toList();
  }

  Future<FlatVisit?> getVisit(String id) async {
    final db = await _database();
    final rows = await db.query('visits', where: 'id = ?', whereArgs: <Object?>[id]);
    if (rows.isEmpty) return null;
    final photoRows = await db.query(
      'visit_photos',
      where: 'visit_id = ?',
      whereArgs: <Object?>[id],
      orderBy: 'captured_at DESC',
    );
    return _visitFromRow(rows.first, photoRows.map(_photoFromRow).toList());
  }

  Future<void> upsertVisit(FlatVisit visit) async {
    final db = await _database();
    await db.insert(
      'visits',
      _visitToRow(visit),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> addPhoto(VisitPhoto photo) async {
    final db = await _database();
    await db.insert(
      'visit_photos',
      _photoToRow(photo),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updatePhotoNote(String photoId, String note) async {
    final db = await _database();
    await db.update(
      'visit_photos',
      <String, Object?>{'note': note},
      where: 'id = ?',
      whereArgs: <Object?>[photoId],
    );
  }

  Future<void> deletePhoto(String photoId, {bool deleteFile = true}) async {
    final db = await _database();
    if (deleteFile) {
      final rows = await db.query(
        'visit_photos',
        columns: <String>['file_path'],
        where: 'id = ?',
        whereArgs: <Object?>[photoId],
      );
      if (rows.isNotEmpty) {
        final path = rows.first['file_path'] as String;
        await _safeDeleteFile(path);
      }
    }
    await db.delete('visit_photos', where: 'id = ?', whereArgs: <Object?>[photoId]);
  }

  Future<void> deleteVisit(String id, {bool deleteFiles = true}) async {
    final db = await _database();
    if (deleteFiles) {
      final photoRows = await db.query(
        'visit_photos',
        columns: <String>['file_path'],
        where: 'visit_id = ?',
        whereArgs: <Object?>[id],
      );
      for (final row in photoRows) {
        await _safeDeleteFile(row['file_path'] as String);
      }
    }
    await db.delete('visits', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<String> copyPhotoToAppStorage(String sourcePath, String photoId) async {
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(dir.path, 'flatlens_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
    final destPath = p.join(photosDir.path, '$photoId$ext');
    final source = File(sourcePath);
    if (await source.exists()) {
      await source.copy(destPath);
    }
    return destPath;
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }

  Future<void> _safeDeleteFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {
      // Ignore cleanup errors on missing or external paths.
    }
  }

  Map<String, Object?> _visitToRow(FlatVisit v) {
    return <String, Object?>{
      'id': v.id,
      'title': v.title,
      'address': v.address,
      'neighborhood': v.neighborhood,
      'listing_url': v.listingUrl,
      'created_at': v.createdAt.toIso8601String(),
      'updated_at': v.updatedAt.toIso8601String(),
      'area_sqm': v.areaSqm,
      'rooms': v.rooms,
      'floor': v.floor,
      'has_elevator': v.hasElevator ? 1 : 0,
      'commute_minutes': v.commuteMinutes,
      'location_rating': v.locationRating,
      'notes': v.notes,
      'advertised_rent': v.advertisedRent,
      'community_fees': v.communityFees,
      'utilities_estimate': v.utilitiesEstimate,
      'deposit_months': v.depositMonths,
      'agency_fee': v.agencyFee,
      'other_initial_costs': v.otherInitialCosts,
      'latitude': v.latitude,
      'longitude': v.longitude,
      'facade_azimuth': v.facadeAzimuth,
      'obstruction': v.obstruction.name,
      'closed_avg_db': v.closedWindowAvgDb,
      'closed_peak_db': v.closedWindowPeakDb,
      'open_avg_db': v.openWindowAvgDb,
      'open_peak_db': v.openWindowPeakDb,
      'checklist_json': jsonEncode(v.checklist.map((k, r) => MapEntry(k, r.name))),
    };
  }

  FlatVisit _visitFromRow(Map<String, Object?> row, List<VisitPhoto> photos) {
    final checklistRaw = jsonDecode((row['checklist_json'] as String?) ?? '{}');
    final checklist = <String, CheckRating>{};
    if (checklistRaw is Map) {
      checklistRaw.forEach((k, v) {
        if (k is String) {
          checklist[k] = CheckRating.fromName(v?.toString());
        }
      });
    }

    return FlatVisit(
      id: row['id'] as String,
      title: row['title'] as String,
      address: (row['address'] as String?) ?? '',
      neighborhood: (row['neighborhood'] as String?) ?? '',
      listingUrl: (row['listing_url'] as String?) ?? '',
      createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse((row['updated_at'] as String?) ?? '') ?? DateTime.now(),
      areaSqm: (row['area_sqm'] as num?)?.toDouble() ?? 0,
      rooms: (row['rooms'] as num?)?.toInt() ?? 2,
      floor: (row['floor'] as num?)?.toInt() ?? 1,
      hasElevator: ((row['has_elevator'] as int?) ?? 0) == 1,
      commuteMinutes: (row['commute_minutes'] as num?)?.toInt() ?? 25,
      locationRating: (row['location_rating'] as num?)?.toInt() ?? 3,
      notes: (row['notes'] as String?) ?? '',
      advertisedRent: (row['advertised_rent'] as num?)?.toDouble() ?? 0,
      communityFees: (row['community_fees'] as num?)?.toDouble() ?? 0,
      utilitiesEstimate: (row['utilities_estimate'] as num?)?.toDouble() ?? 0,
      depositMonths: (row['deposit_months'] as num?)?.toDouble() ?? 1,
      agencyFee: (row['agency_fee'] as num?)?.toDouble() ?? 0,
      otherInitialCosts: (row['other_initial_costs'] as num?)?.toDouble() ?? 0,
      latitude: (row['latitude'] as num?)?.toDouble() ?? 40.4168,
      longitude: (row['longitude'] as num?)?.toDouble() ?? -3.7038,
      facadeAzimuth: (row['facade_azimuth'] as num?)?.toDouble(),
      obstruction: ObstructionLevel.fromName(row['obstruction'] as String?),
      closedWindowAvgDb: (row['closed_avg_db'] as num?)?.toDouble(),
      closedWindowPeakDb: (row['closed_peak_db'] as num?)?.toDouble(),
      openWindowAvgDb: (row['open_avg_db'] as num?)?.toDouble(),
      openWindowPeakDb: (row['open_peak_db'] as num?)?.toDouble(),
      checklist: checklist,
      photos: photos,
    );
  }

  Map<String, Object?> _photoToRow(VisitPhoto p) {
    return <String, Object?>{
      'id': p.id,
      'visit_id': p.visitId,
      'file_path': p.filePath,
      'tag': p.tag.name,
      'note': p.note,
      'captured_at': p.capturedAt.toIso8601String(),
    };
  }

  VisitPhoto _photoFromRow(Map<String, Object?> row) {
    return VisitPhoto(
      id: row['id'] as String,
      visitId: row['visit_id'] as String,
      filePath: row['file_path'] as String,
      tag: PhotoTag.fromName(row['tag'] as String?),
      note: (row['note'] as String?) ?? '',
      capturedAt: DateTime.tryParse((row['captured_at'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
