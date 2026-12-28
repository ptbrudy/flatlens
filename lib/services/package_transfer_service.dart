import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../models/app_settings.dart';
import '../models/visit.dart';

/// A FlatLens file opened but not imported yet: one shared flat, or a backup.
class FlatLensFile {
  FlatLensFile._({
    required this.isBackup,
    required List<Map<String, dynamic>> visits,
    required Map<String, ArchiveFile> files,
    this.settings,
    this.checklist = const <ChecklistItem>[],
  })  : _visits = visits,
        _files = files;

  final bool isBackup;

  /// Only in backups.
  final AppSettings? settings;

  /// The sender's own checklist points, needed to show their ratings.
  final List<ChecklistItem> checklist;

  final List<Map<String, dynamic>> _visits;
  final Map<String, ArchiveFile> _files;

  int get visitCount => _visits.length;
  List<String> get visitIds => _visits.map((v) => v['id'].toString()).toList();
}

class PackageTransferService {
  static const String visitManifest = 'visit.json';
  static const String backupManifest = 'backup.json';
  static const int _maxUnpackedBytes = 1024 * 1024 * 1024;
  static const Set<String> _photoExtensions = <String>{
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
    '.gif',
  };
  static const Uuid _uuid = Uuid();

  /// One flat and its photos as a `.flatlens` ZIP.
  static Future<Uint8List> encodeVisitPackage(
    FlatVisit visit, {
    AppSettings settings = const AppSettings(),
  }) async {
    final archive = Archive();
    final json = await _packVisit(visit, archive);
    json['customChecklist'] = settings.checklist
        .where((i) => i.isCustom && visit.checklist.containsKey(i.key))
        .map((i) => i.toJson())
        .toList();
    _addJson(archive, visitManifest, json);
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// Every flat, photo and setting as a `.flatlensbackup` ZIP.
  static Future<Uint8List> encodeBackup(List<FlatVisit> visits, AppSettings settings) async {
    final archive = Archive();
    final packed = <Map<String, dynamic>>[];
    for (final visit in visits) {
      packed.add(await _packVisit(visit, archive));
    }
    _addJson(archive, backupManifest, <String, dynamic>{
      'format': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'visits': packed,
    });
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  static Future<Map<String, dynamic>> _packVisit(FlatVisit visit, Archive archive) async {
    final photos = <Map<String, dynamic>>[];
    for (final photo in visit.photos) {
      final file = File(photo.filePath);
      if (!await file.exists()) continue;
      final bytes = await file.readAsBytes();
      final name = 'photos/${photo.id}${_photoExtension(photo.filePath)}';
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
      photos.add(photo.toJson(fileNameOverride: name));
    }
    return visit.toJson(includePhotos: false)..['photos'] = photos;
  }

  static void _addJson(Archive archive, String name, Map<String, dynamic> json) {
    final bytes = utf8.encode(jsonEncode(json));
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  static String _photoExtension(String path) {
    final ext = p.extension(path).toLowerCase();
    return _photoExtensions.contains(ext) ? ext : '.jpg';
  }

  /// Reads a file without writing anything. Throws [FormatException] when it is
  /// not a FlatLens file.
  static FlatLensFile open(Uint8List zipBytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (_) {
      throw const FormatException('Not a FlatLens file');
    }
    final files = <String, ArchiveFile>{};
    var total = 0;
    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      total += entry.size;
      if (total > _maxUnpackedBytes) throw const FormatException('File too large');
      files[entry.name] = entry;
    }

    final backup = files[backupManifest];
    if (backup != null) {
      final json = _readJson(backup);
      final settings = json['settings'];
      return FlatLensFile._(
        isBackup: true,
        visits: decodeJsonList(json['visits'], (m) => m),
        files: files,
        settings: settings is Map<String, dynamic> ? AppSettings.fromJson(settings) : null,
      );
    }

    final single = files[visitManifest];
    if (single == null) throw const FormatException('Missing visit.json');
    final json = _readJson(single);
    return FlatLensFile._(
      isBackup: false,
      visits: <Map<String, dynamic>>[json],
      files: files,
      checklist: decodeJsonList(json['customChecklist'], ChecklistItem.fromJson),
    );
  }

  static Map<String, dynamic> _readJson(ArchiveFile entry) {
    final decoded = jsonDecode(utf8.decode(entry.content as List<int>));
    if (decoded is! Map<String, dynamic>) throw const FormatException('Invalid manifest');
    return decoded;
  }

  /// Writes the photos into [photosDir] and returns the flats. Photos always
  /// get new names, so nothing already on the phone is overwritten. A shared
  /// flat also gets a new id; backups keep theirs.
  static Future<List<FlatVisit>> unpack(
    FlatLensFile file, {
    required Directory photosDir,
    Set<String> skipIds = const <String>{},
  }) async {
    if (!await photosDir.exists()) await photosDir.create(recursive: true);
    final result = <FlatVisit>[];
    for (final json in file._visits) {
      final originalId = json['id']?.toString();
      if (originalId != null && skipIds.contains(originalId)) continue;
      final visitId = file.isBackup && originalId != null ? originalId : _uuid.v4();
      String? cover;
      final photos = <VisitPhoto>[];
      final rawPhotos = json['photos'];
      if (rawPhotos is List) {
        for (final item in rawPhotos.whereType<Map>()) {
          final map = item.map((k, v) => MapEntry(k.toString(), v));
          final entry = file._files[map['filePath']];
          if (entry == null) continue;
          final photoId = _uuid.v4();
          final path = p.join(photosDir.path, '$photoId${_photoExtension(entry.name)}');
          await File(path).writeAsBytes(entry.content as List<int>, flush: true);
          if (map['id'] == json['coverPhotoId']) cover = photoId;
          photos.add(
            VisitPhoto.fromJson(
              <String, dynamic>{...map, 'id': photoId},
              visitIdOverride: visitId,
              filePathOverride: path,
            ),
          );
        }
      }
      result.add(
        FlatVisit.fromJson(
          <String, dynamic>{...json, 'coverPhotoId': cover},
          idOverride: visitId,
          photosOverride: photos,
        ),
      );
    }
    return result;
  }

  static Future<void> shareVisitPackage(FlatVisit visit, AppSettings settings) async {
    final slug = visit.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    await _share(
      await encodeVisitPackage(visit, settings: settings),
      '${slug.isEmpty || slug == '_' ? 'flat' : slug}.flatlens',
    );
  }

  static Future<void> shareBackup(List<FlatVisit> visits, AppSettings settings) async {
    final day = DateTime.now().toIso8601String().substring(0, 10);
    await _share(await encodeBackup(visits, settings), 'flatlens_$day.flatlensbackup');
  }

  static Future<void> _share(Uint8List bytes, String name) async {
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[XFile(file.path, mimeType: 'application/octet-stream')]),
    );
  }

  /// Null when the user cancels.
  static Future<FlatLensFile?> pick() async {
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null) return null;
    return open(await picked.readAsBytes());
  }
}
