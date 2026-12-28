import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../core/number_input.dart';
import '../core/solar_engine.dart';
import '../data/sample_visits.dart';
import '../data/settings_repository.dart';
import '../data/visit_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';
import '../services/package_transfer_service.dart';
import '../services/reminder_service.dart';

enum AppProblem { load, save }

class AppController extends ChangeNotifier {
  AppController({
    VisitRepository? visitRepository,
    SettingsRepository? settingsRepository,
    ReminderService? reminderService,
  })  : _visitRepo = visitRepository ?? VisitRepository(),
        _settingsRepo = settingsRepository ?? SettingsRepository(),
        _reminders = reminderService ?? LocalReminderService();

  final VisitRepository _visitRepo;
  final SettingsRepository _settingsRepo;
  final ReminderService _reminders;
  static const Uuid _uuid = Uuid();

  final StreamController<AppProblem> _problems = StreamController<AppProblem>.broadcast();

  List<FlatVisit> _visits = <FlatVisit>[];
  AppSettings _settings = const AppSettings();
  bool _loadFailed = false;

  List<FlatVisit> get visits => List<FlatVisit>.unmodifiable(_visits);
  AppSettings get settings => _settings;
  bool get loadFailed => _loadFailed;

  /// Failures the user has to know about, because data may be at risk.
  Stream<AppProblem> get problems => _problems.stream;

  @override
  void dispose() {
    _problems.close();
    super.dispose();
  }

  Future<void> initialize() async {
    try {
      _settings = await _settingsRepo.load();
    } catch (_) {
      _settings = const AppSettings();
    }
    Figures.locale = _l10n().localeName;
    try {
      _visits = await _visitRepo.getAllVisits();
    } catch (error, stack) {
      debugPrint('Could not load visits: $error\n$stack');
      _visits = <FlatVisit>[];
      _loadFailed = true;
    }
    notifyListeners();
  }

  Future<bool> _guard(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } catch (error, stack) {
      debugPrint('Could not save: $error\n$stack');
      if (!_problems.isClosed) _problems.add(AppProblem.save);
      return false;
    }
  }

  FlatVisit? findById(String id) {
    for (final v in _visits) {
      if (v.id == id) return v;
    }
    return null;
  }

  Future<FlatVisit> createBlankVisit({required String defaultTitle}) async {
    final now = DateTime.now();
    // A new flat is usually in the same city as the last one.
    final last = _visits.isEmpty ? null : _visits.first;
    final visit = FlatVisit(
      id: _uuid.v4(),
      title: defaultTitle,
      createdAt: now,
      updatedAt: now,
      latitude: last?.latitude ?? kCityPresets.first.latitude,
      longitude: last?.longitude ?? kCityPresets.first.longitude,
    );
    await upsertVisit(visit);
    return visit;
  }

  Future<void> upsertVisit(FlatVisit visit) => _store(visit.copyWith(updatedAt: DateTime.now()));

  Future<void> _store(FlatVisit visit) async {
    final idx = _visits.indexWhere((v) => v.id == visit.id);
    final before = idx >= 0 ? _visits[idx] : null;
    if (idx >= 0) {
      _visits[idx] = visit;
    } else {
      _visits.insert(0, visit);
    }
    notifyListeners();
    final saved = await _guard(() => _visitRepo.upsertVisit(visit));
    if (saved && _reminderChanged(before, visit)) await _syncReminder(visit);
  }

  bool _reminderChanged(FlatVisit? before, FlatVisit after) {
    if (before == null) return after.appointmentAt != null;
    return before.appointmentAt != after.appointmentAt ||
        before.reminderMinutes != after.reminderMinutes ||
        before.status != after.status ||
        (after.appointmentAt != null && before.title != after.title);
  }

  /// When the reminder should fire, or null if there is nothing to schedule.
  static DateTime? reminderTime(FlatVisit visit, {DateTime? now}) {
    final appointment = visit.appointmentAt;
    final minutes = visit.reminderMinutes;
    if (appointment == null || minutes == null) return null;
    if (visit.status != VisitStatus.toVisit) return null;
    final at = appointment.subtract(Duration(minutes: minutes));
    return at.isAfter(now ?? DateTime.now()) ? at : null;
  }

  Future<void> _syncReminder(FlatVisit visit) async {
    try {
      await _reminders.cancel(visit.id);
      final at = reminderTime(visit);
      if (at == null) return;
      final l10n = _l10n();
      final time = visit.appointmentAt!;
      await _reminders.schedule(
        visitId: visit.id,
        at: at,
        title: visit.title,
        body: l10n.notificationBody(
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
        ),
        channelName: l10n.appointmentTitle,
      );
    } catch (error) {
      debugPrint('Could not schedule reminder: $error');
    }
  }

  AppLocalizations _l10n() {
    final locale = _settings.locale ?? WidgetsBinding.instance.platformDispatcher.locale;
    final supported =
        AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);
    return lookupAppLocalizations(supported ? Locale(locale.languageCode) : const Locale('en'));
  }

  Future<bool> requestReminderPermission() async {
    try {
      return await _reminders.requestPermission();
    } catch (_) {
      return false;
    }
  }

  Future<void> deleteVisit(String id) async {
    final visit = findById(id);
    if (visit == null) return;
    if (!await _guard(() => _visitRepo.deleteVisit(visit))) return;
    _visits.removeWhere((v) => v.id == id);
    notifyListeners();
    try {
      await _reminders.cancel(id);
    } catch (_) {
      // No reminder to cancel on this platform.
    }
  }

  /// Copies the photo into the app and records it. False if it was not saved.
  Future<bool> addPhoto({
    required String visitId,
    required String sourcePath,
    required PhotoTag tag,
  }) async {
    final photoId = _uuid.v4();
    return _guard(() async {
      final storedPath = await _visitRepo.copyPhotoToAppStorage(sourcePath, photoId);
      final photo = VisitPhoto(
        id: photoId,
        visitId: visitId,
        filePath: storedPath,
        tag: tag,
        capturedAt: DateTime.now(),
      );
      await _visitRepo.addPhoto(photo);
      _replacePhotos(visitId, (photos) => <VisitPhoto>[photo, ...photos]);
    });
  }

  Future<void> updatePhoto(VisitPhoto photo) async {
    if (!await _guard(() => _visitRepo.updatePhoto(photo))) return;
    _replacePhotos(
      photo.visitId,
      (photos) => photos.map((p) => p.id == photo.id ? photo : p).toList(),
    );
  }

  Future<void> deletePhoto(VisitPhoto photo) async {
    if (!await _guard(() => _visitRepo.deletePhoto(photo))) return;
    _replacePhotos(
      photo.visitId,
      (photos) => photos.where((p) => p.id != photo.id).toList(),
    );
  }

  void _replacePhotos(String visitId, List<VisitPhoto> Function(List<VisitPhoto>) change) {
    final idx = _visits.indexWhere((v) => v.id == visitId);
    if (idx < 0) return;
    _visits[idx] = _visits[idx].copyWith(photos: change(_visits[idx].photos));
    notifyListeners();
  }

  Future<void> loadSampleVisits() async {
    for (final v in buildSampleVisits(languageCode: _l10n().localeName)) {
      await _store(v);
    }
  }

  /// Adds the flats of a FlatLens file. With [replace], everything on the phone
  /// is deleted, but only once the new data has been unpacked.
  Future<bool> importFile(FlatLensFile file, {bool replace = false}) {
    return _guard(() async {
      final existing = _visits.map((v) => v.id).toSet();
      final incoming = await PackageTransferService.unpack(
        file,
        photosDir: await _visitRepo.photosDirectory(),
        skipIds: replace || !file.isBackup ? const <String>{} : existing,
      );

      if (replace) {
        for (final old in List<FlatVisit>.of(_visits)) {
          await _visitRepo.deleteVisit(old);
          _visits.removeWhere((v) => v.id == old.id);
          await _reminders.cancel(old.id).catchError((Object _) {});
        }
        final restored = file.settings;
        if (restored != null) await updateSettings(restored);
      } else {
        await _mergeChecklist(file.settings?.checklist ?? file.checklist);
      }

      for (final visit in incoming) {
        await _visitRepo.upsertVisit(visit);
        for (final photo in visit.photos) {
          await _visitRepo.addPhoto(photo);
        }
        _visits.insert(0, visit);
        await _syncReminder(visit);
      }
      notifyListeners();
    });
  }

  Future<void> _mergeChecklist(List<ChecklistItem> incoming) async {
    final known = _settings.checklist.map((i) => i.key).toSet();
    final added = incoming.where((i) => i.isCustom && !known.contains(i.key)).toList();
    if (added.isEmpty) return;
    await updateSettings(
      _settings.copyWith(checklist: <ChecklistItem>[..._settings.checklist, ...added]),
    );
  }

  Future<void> addChecklistItem(String label) => updateSettings(
        _settings.copyWith(
          checklist: <ChecklistItem>[
            ..._settings.checklist,
            ChecklistItem(key: 'custom_${_uuid.v4()}', label: label),
          ],
        ),
      );

  Future<void> setChecklistItemVisible(ChecklistItem item, bool visible) => updateSettings(
        _settings.copyWith(
          checklist: _settings.checklist.any((i) => i.key == item.key)
              ? _settings.checklist
                  .map((i) => i.key == item.key ? i.copyWith(visible: visible) : i)
                  .toList()
              : <ChecklistItem>[..._settings.checklist, item.copyWith(visible: visible)],
        ),
      );

  Future<void> removeChecklistItem(ChecklistItem item) => updateSettings(
        _settings.copyWith(
          checklist: _settings.checklist.where((i) => i.key != item.key).toList(),
        ),
      );

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    Figures.locale = _l10n().localeName;
    notifyListeners();
    await _guard(() => _settingsRepo.save(updated));
  }
}
