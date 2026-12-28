import 'dart:io';

import 'package:flatlens/data/visit_repository.dart';
import 'package:flatlens/models/visit.dart';
import 'package:flatlens/services/compass_service.dart';
import 'package:flatlens/services/reminder_service.dart';

/// In-memory storage for widget tests, where real SQLite cannot run.
class FakeVisitRepository extends VisitRepository {
  FakeVisitRepository({this.failWrites = false});

  bool failWrites;
  final Map<String, FlatVisit> visits = <String, FlatVisit>{};

  void _check() {
    if (failWrites) throw const FileSystemException('disk full');
  }

  @override
  Future<List<FlatVisit>> getAllVisits() async => visits.values.toList();

  @override
  Future<void> upsertVisit(FlatVisit visit) async {
    _check();
    visits[visit.id] = visit;
  }

  @override
  Future<void> deleteVisit(FlatVisit visit) async {
    _check();
    visits.remove(visit.id);
  }
}

class FakeReminders implements ReminderService {
  final Map<String, DateTime> scheduled = <String, DateTime>{};

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> schedule({
    required String visitId,
    required DateTime at,
    required String title,
    required String body,
    required String channelName,
  }) async =>
      scheduled[visitId] = at;

  @override
  Future<void> cancel(String visitId) async => scheduled.remove(visitId);
}

/// Phone without sensors.
class FakeCompass extends CompassService {
  @override
  void start() {}
}

FlatVisit makeVisit(String id, {String title = 'Flat'}) {
  final now = DateTime(2026, 5, 4, 12);
  return FlatVisit(id: id, title: title, createdAt: now, updatedAt: now);
}
