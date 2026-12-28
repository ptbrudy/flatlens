import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../core/solar_engine.dart';
import '../data/sample_visits.dart';
import '../data/settings_repository.dart';
import '../data/visit_repository.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';

class AppController extends ChangeNotifier {
  AppController({
    VisitRepository? visitRepository,
    SettingsRepository? settingsRepository,
  })  : _visitRepo = visitRepository ?? VisitRepository(),
        _settingsRepo = settingsRepository ?? SettingsRepository();

  final VisitRepository _visitRepo;
  final SettingsRepository _settingsRepo;
  static const Uuid _uuid = Uuid();

  List<FlatVisit> _visits = <FlatVisit>[];
  AppSettings _settings = const AppSettings();
  bool _initialized = false;

  List<FlatVisit> get visits => List<FlatVisit>.unmodifiable(_visits);
  AppSettings get settings => _settings;
  bool get initialized => _initialized;

  Future<void> initialize() async {
    try {
      _settings = await _settingsRepo.load();
    } catch (_) {
      _settings = const AppSettings();
    }
    try {
      _visits = await _visitRepo.getAllVisits();
    } catch (_) {
      _visits = <FlatVisit>[];
    }
    _initialized = true;
    notifyListeners();
  }

  FlatVisit? findById(String id) {
    for (final v in _visits) {
      if (v.id == id) return v;
    }
    return null;
  }

  Future<FlatVisit> createBlankVisit({required String defaultTitle}) async {
    final now = DateTime.now();
    final visit = FlatVisit(
      id: _uuid.v4(),
      title: defaultTitle,
      createdAt: now,
      updatedAt: now,
      latitude: kCityPresets.first.latitude,
      longitude: kCityPresets.first.longitude,
    );
    await upsertVisit(visit);
    return visit;
  }

  Future<void> upsertVisit(FlatVisit visit) async {
    final updated = visit.copyWith(updatedAt: DateTime.now());
    final idx = _visits.indexWhere((v) => v.id == updated.id);
    if (idx >= 0) {
      _visits[idx] = updated;
    } else {
      _visits.insert(0, updated);
    }
    notifyListeners();
    try {
      await _visitRepo.upsertVisit(updated);
    } catch (_) {
      // Keep UI responsive in environments without native SQLite plugin.
    }
  }

  Future<void> deleteVisit(String id) async {
    _visits.removeWhere((v) => v.id == id);
    notifyListeners();
    try {
      await _visitRepo.deleteVisit(id);
    } catch (_) {
      // Ignore cleanup errors.
    }
  }

  Future<VisitPhoto> addPhoto({
    required String visitId,
    required String sourcePath,
    required PhotoTag tag,
    String note = '',
  }) async {
    final photoId = _uuid.v4();
    String storedPath = sourcePath;
    try {
      storedPath = await _visitRepo.copyPhotoToAppStorage(sourcePath, photoId);
    } catch (_) {
      storedPath = sourcePath;
    }
    final photo = VisitPhoto(
      id: photoId,
      visitId: visitId,
      filePath: storedPath,
      tag: tag,
      note: note,
      capturedAt: DateTime.now(),
    );
    final idx = _visits.indexWhere((v) => v.id == visitId);
    if (idx >= 0) {
      final current = _visits[idx];
      _visits[idx] = current.copyWith(
        photos: <VisitPhoto>[photo, ...current.photos],
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
    try {
      await _visitRepo.addPhoto(photo);
      final v = findById(visitId);
      if (v != null) {
        await _visitRepo.upsertVisit(v);
      }
    } catch (_) {}
    return photo;
  }

  Future<void> updatePhotoNote(String visitId, String photoId, String note) async {
    final idx = _visits.indexWhere((v) => v.id == visitId);
    if (idx >= 0) {
      final current = _visits[idx];
      final photos = current.photos
          .map((p) => p.id == photoId ? p.copyWith(note: note) : p)
          .toList();
      _visits[idx] = current.copyWith(photos: photos, updatedAt: DateTime.now());
      notifyListeners();
    }
    try {
      await _visitRepo.updatePhotoNote(photoId, note);
    } catch (_) {}
  }

  Future<void> deletePhoto(String visitId, String photoId) async {
    final idx = _visits.indexWhere((v) => v.id == visitId);
    if (idx >= 0) {
      final current = _visits[idx];
      _visits[idx] = current.copyWith(
        photos: current.photos.where((p) => p.id != photoId).toList(),
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
    try {
      await _visitRepo.deletePhoto(photoId);
    } catch (_) {}
  }

  Future<void> loadSampleVisits() async {
    final samples = buildSampleVisits();
    for (final v in samples) {
      await upsertVisit(v);
    }
  }

  Future<void> importVisit(FlatVisit imported) async {
    await upsertVisit(imported);
    for (final photo in imported.photos) {
      try {
        await _visitRepo.addPhoto(photo);
      } catch (_) {}
    }
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    try {
      await _settingsRepo.save(updated);
    } catch (_) {}
  }
}
