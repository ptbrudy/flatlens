import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../models/visit.dart';

class PackageTransferService {
  static const String _manifestName = 'visit.json';
  static const Uuid _uuid = Uuid();

  /// Encodes a [FlatVisit] and any existing local photos into a `.flatlens` ZIP archive.
  static Future<Uint8List> encodeVisitPackage(FlatVisit visit) async {
    final archive = Archive();
    final photoEntries = <Map<String, dynamic>>[];

    for (final photo in visit.photos) {
      final file = File(photo.filePath);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        final ext = p.extension(photo.filePath).isNotEmpty ? p.extension(photo.filePath) : '.jpg';
        final archivePath = 'photos/${photo.id}$ext';
        archive.addFile(ArchiveFile(archivePath, bytes.length, bytes));
        photoEntries.add(photo.toJson(fileNameOverride: archivePath));
      }
    }

    final jsonMap = visit.toJson(includePhotos: false);
    jsonMap['photos'] = photoEntries;
    final manifestBytes = utf8.encode(jsonEncode(jsonMap));
    archive.addFile(ArchiveFile(_manifestName, manifestBytes.length, manifestBytes));

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded);
  }

  /// Decodes a `.flatlens` ZIP archive, rewriting photo paths into [photosTargetDir]
  /// and generating fresh UUIDs so existing visits are never overwritten.
  static Future<FlatVisit> decodeVisitPackage({
    required Uint8List zipBytes,
    required Directory photosTargetDir,
  }) async {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    ArchiveFile? manifestFile;
    final fileMap = <String, ArchiveFile>{};

    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      if (entry.name == _manifestName) {
        manifestFile = entry;
      } else {
        fileMap[entry.name] = entry;
      }
    }

    if (manifestFile == null) {
      throw const FormatException('Missing visit.json in .flatlens package');
    }

    final rawJson = jsonDecode(utf8.decode(manifestFile.content as List<int>));
    if (rawJson is! Map<String, dynamic>) {
      throw const FormatException('Invalid visit.json format');
    }

    if (!await photosTargetDir.exists()) {
      await photosTargetDir.create(recursive: true);
    }

    final newVisitId = _uuid.v4();
    final importedPhotos = <VisitPhoto>[];
    final rawPhotos = rawJson['photos'];
    if (rawPhotos is List) {
      for (final item in rawPhotos) {
        if (item is! Map) continue;
        final map = item.map((k, v) => MapEntry(k.toString(), v));
        final archivePath = map['filePath'] as String?;
        if (archivePath == null || !fileMap.containsKey(archivePath)) continue;

        final entry = fileMap[archivePath]!;
        final newPhotoId = _uuid.v4();
        final ext = p.extension(archivePath).isNotEmpty ? p.extension(archivePath) : '.jpg';
        final outPath = p.join(photosTargetDir.path, '$newPhotoId$ext');
        await File(outPath).writeAsBytes(entry.content as List<int>, flush: true);

        importedPhotos.add(
          VisitPhoto.fromJson(
            map,
            visitIdOverride: newVisitId,
            filePathOverride: outPath,
          ).copyWith(id: newPhotoId),
        );
      }
    }

    return FlatVisit.fromJson(
      rawJson,
      idOverride: newVisitId,
      photosOverride: importedPhotos,
    ).copyWith(updatedAt: DateTime.now());
  }

  static Future<void> shareVisitPackage(FlatVisit visit) async {
    final bytes = await encodeVisitPackage(visit);
    final tempDir = await getTemporaryDirectory();
    final safeTitle = visit.title.isEmpty
        ? 'flat'
        : visit.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final file = File(p.join(tempDir.path, '$safeTitle.flatlens'));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'application/octet-stream')],
      ),
    );
  }

  static Future<FlatVisit?> pickAndImportVisitPackage() async {
    final picked = await FilePicker.pickFile(
      type: FileType.any,
    );
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(appDir.path, 'flatlens_photos'));
    return decodeVisitPackage(zipBytes: bytes, photosTargetDir: photosDir);
  }
}
