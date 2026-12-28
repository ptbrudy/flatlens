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
    Directory? photosDirectoryOverride,
  })  : _dbFactory = databaseFactoryOverride,
        _dbPathOverride = databasePathOverride,
        _photosDir = photosDirectoryOverride;

  static const int schemaVersion = 2;

  final DatabaseFactory? _dbFactory;
  final String? _dbPathOverride;
  Directory? _photosDir;
  Database? _db;

  static const String _createVisits = '''
    CREATE TABLE visits (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      status TEXT NOT NULL,
      is_favorite INTEGER NOT NULL,
      appointment_at TEXT,
      data_json TEXT NOT NULL
    )
  ''';

  static const String _createPhotos = '''
    CREATE TABLE visit_photos (
      id TEXT PRIMARY KEY,
      visit_id TEXT NOT NULL,
      file_path TEXT NOT NULL,
      tag TEXT NOT NULL,
      note TEXT NOT NULL,
      captured_at TEXT NOT NULL,
      FOREIGN KEY (visit_id) REFERENCES visits(id) ON DELETE CASCADE
    )
  ''';

  Future<Database> _database() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbFactory = _dbFactory ?? databaseFactory;
    final dbPath = _dbPathOverride ?? p.join(await getDatabasesPath(), 'flatlens.db');

    _db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute(_createVisits);
          await db.execute(_createPhotos);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) await _upgradeFromV1(db);
        },
      ),
    );
    return _db!;
  }

  /// Version 1 had one column per field. Rows are read before the tables are
  /// dropped, because dropping `visits` would cascade into the photos.
  Future<void> _upgradeFromV1(Database db) async {
    final visitRows = await db.query('visits');
    final photoRows = await db.query('visit_photos');
    await db.execute('DROP TABLE visit_photos');
    await db.execute('DROP TABLE visits');
    await db.execute(_createVisits);
    await db.execute(_createPhotos);

    for (final row in visitRows) {
      await db.insert('visits', _visitToRow(_visitFromV1Row(row)));
    }
    for (final row in photoRows) {
      await db.insert('visit_photos', row);
    }
  }

  /// Where the app keeps its own copy of every photo.
  Future<Directory> photosDirectory() async {
    final dir = _photosDir ??= Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'flatlens_photos'),
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<List<FlatVisit>> getAllVisits() async {
    final db = await _database();
    final rows = await db.query('visits', orderBy: 'updated_at DESC');
    final photoRows = await db.query('visit_photos', orderBy: 'captured_at DESC');
    final dir = photoRows.isEmpty ? null : (await photosDirectory()).path;

    final photosByVisit = <String, List<VisitPhoto>>{};
    for (final row in photoRows) {
      final photo = _photoFromRow(row, dir!);
      photosByVisit.putIfAbsent(photo.visitId, () => <VisitPhoto>[]).add(photo);
    }
    return rows
        .map((row) => _visitFromRow(row, photosByVisit[row['id']] ?? const <VisitPhoto>[]))
        .toList();
  }

  Future<FlatVisit?> getVisit(String id) async {
    for (final visit in await getAllVisits()) {
      if (visit.id == id) return visit;
    }
    return null;
  }

  /// Updates in place. Never use INSERT OR REPLACE here: SQLite deletes the old
  /// row first and the foreign key then deletes every photo of the visit.
  Future<void> upsertVisit(FlatVisit visit) async {
    final db = await _database();
    final row = _visitToRow(visit);
    await db.transaction((txn) async {
      final updated = await txn.update(
        'visits',
        row,
        where: 'id = ?',
        whereArgs: <Object?>[visit.id],
      );
      if (updated == 0) await txn.insert('visits', row);
    });
  }

  Future<void> addPhoto(VisitPhoto photo) async {
    final db = await _database();
    await db.insert(
      'visit_photos',
      _photoToRow(photo),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updatePhoto(VisitPhoto photo) async {
    final db = await _database();
    await db.update(
      'visit_photos',
      <String, Object?>{'note': photo.note, 'tag': photo.tag.name},
      where: 'id = ?',
      whereArgs: <Object?>[photo.id],
    );
  }

  Future<void> deletePhoto(VisitPhoto photo) async {
    final db = await _database();
    await db.delete('visit_photos', where: 'id = ?', whereArgs: <Object?>[photo.id]);
    await _safeDeleteFile(photo.filePath);
  }

  Future<void> deleteVisit(FlatVisit visit) async {
    final db = await _database();
    await db.delete('visits', where: 'id = ?', whereArgs: <Object?>[visit.id]);
    for (final photo in visit.photos) {
      await _safeDeleteFile(photo.filePath);
    }
  }

  Future<String> copyPhotoToAppStorage(String sourcePath, String photoId) async {
    final dir = await photosDirectory();
    final ext = p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
    final destPath = p.join(dir.path, '$photoId$ext');
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }

  /// Only deletes inside the app's own photo folder.
  Future<void> _safeDeleteFile(String path) async {
    try {
      final dir = await photosDirectory();
      if (!p.isWithin(dir.path, path)) return;
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // A leftover file is harmless; the record is already gone.
    }
  }

  Map<String, Object?> _visitToRow(FlatVisit v) => <String, Object?>{
        'id': v.id,
        'title': v.title,
        'created_at': v.createdAt.toIso8601String(),
        'updated_at': v.updatedAt.toIso8601String(),
        'status': v.status.name,
        'is_favorite': v.isFavorite ? 1 : 0,
        'appointment_at': v.appointmentAt?.toIso8601String(),
        'data_json': jsonEncode(v.toJson(includePhotos: false)),
      };

  FlatVisit _visitFromRow(Map<String, Object?> row, List<VisitPhoto> photos) {
    return FlatVisit.fromJson(
      jsonDecode(row['data_json'] as String) as Map<String, dynamic>,
      idOverride: row['id'] as String,
      photosOverride: photos,
    );
  }

  FlatVisit _visitFromV1Row(Map<String, Object?> row) {
    return FlatVisit.fromJson(<String, dynamic>{
      'id': row['id'],
      'title': row['title'],
      'address': row['address'],
      'neighborhood': row['neighborhood'],
      'listingUrl': row['listing_url'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
      'status': VisitStatus.visited.name,
      'areaSqm': row['area_sqm'],
      'hasElevator': row['has_elevator'] == 1,
      'commuteMinutes': row['commute_minutes'],
      'locationRating': row['location_rating'],
      'notes': row['notes'],
      'advertisedRent': row['advertised_rent'],
      'communityFees': row['community_fees'],
      'utilitiesEstimate': row['utilities_estimate'],
      'depositMonths': row['deposit_months'],
      'agencyFee': row['agency_fee'],
      'otherInitialCosts': row['other_initial_costs'],
      'latitude': row['latitude'],
      'longitude': row['longitude'],
      'facadeAzimuth': row['facade_azimuth'],
      'obstruction': row['obstruction'],
      'closedWindowAvgDb': row['closed_avg_db'],
      'closedWindowPeakDb': row['closed_peak_db'],
      'openWindowAvgDb': row['open_avg_db'],
      'openWindowPeakDb': row['open_peak_db'],
      'checklist': jsonDecode((row['checklist_json'] as String?) ?? '{}'),
    });
  }

  /// Only the file name is stored: iOS moves the app folder on every update,
  /// which would break absolute paths.
  Map<String, Object?> _photoToRow(VisitPhoto photo) => <String, Object?>{
        'id': photo.id,
        'visit_id': photo.visitId,
        'file_path': p.basename(photo.filePath),
        'tag': photo.tag.name,
        'note': photo.note,
        'captured_at': photo.capturedAt.toIso8601String(),
      };

  VisitPhoto _photoFromRow(Map<String, Object?> row, String photosDir) {
    return VisitPhoto(
      id: row['id'] as String,
      visitId: row['visit_id'] as String,
      filePath: p.join(photosDir, p.basename(row['file_path'] as String)),
      tag: PhotoTag.fromName(row['tag'] as String?),
      note: (row['note'] as String?) ?? '',
      capturedAt: DateTime.tryParse((row['captured_at'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}
