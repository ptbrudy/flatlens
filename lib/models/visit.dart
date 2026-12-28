enum ObstructionLevel {
  open,
  street,
  courtyard;

  double get horizonAngleDegrees {
    switch (this) {
      case ObstructionLevel.open:
        return 5.0;
      case ObstructionLevel.street:
        return 18.0;
      case ObstructionLevel.courtyard:
        return 35.0;
    }
  }

  static ObstructionLevel fromName(String? value) {
    return ObstructionLevel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ObstructionLevel.street,
    );
  }
}

enum CheckRating {
  unknown,
  good,
  fair,
  poor;

  static CheckRating fromName(String? value) {
    return CheckRating.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CheckRating.unknown,
    );
  }
}

enum PhotoTag {
  living,
  kitchen,
  bath,
  bedroom,
  defect,
  utility,
  view;

  static PhotoTag fromName(String? value) {
    return PhotoTag.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PhotoTag.living,
    );
  }
}

const List<String> kChecklistKeys = <String>[
  'waterPressure',
  'windowsGlazing',
  'dampness',
  'heatingAc',
  'electricalPanel',
  'boilerAppliances',
  'elevatorAccess',
  'naturalLight',
  'mobileSignal',
  'neighborhoodVibe',
];

/// Built-in questions for the landlord. Labels live in the ARB files.
const List<String> kQuestionKeys = <String>[
  'included',
  'deposit',
  'duration',
  'priceUpdate',
  'registration',
  'repairs',
  'neighbors',
  'whyFree',
  'pets',
  'moveIn',
];

enum VisitStatus {
  toVisit,
  visited,
  applied,
  discarded;

  static VisitStatus fromName(String? value) {
    return VisitStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => VisitStatus.visited,
    );
  }
}

/// Part of the day a noise reading belongs to.
enum DaySlot {
  morning,
  afternoon,
  evening,
  night;

  static DaySlot fromName(String? value) {
    return DaySlot.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DaySlot.morning,
    );
  }

  static DaySlot forHour(int hour) {
    if (hour >= 7 && hour < 12) return DaySlot.morning;
    if (hour >= 12 && hour < 17) return DaySlot.afternoon;
    if (hour >= 17 && hour < 22) return DaySlot.evening;
    return DaySlot.night;
  }
}

/// One window (or balcony) of the flat and where it looks.
class FlatWindow {
  const FlatWindow({
    required this.id,
    required this.azimuth,
    this.name = '',
    this.obstruction = ObstructionLevel.street,
  });

  final String id;

  /// Empty means "show the default numbered name".
  final String name;
  final double azimuth;
  final ObstructionLevel obstruction;

  FlatWindow copyWith({String? name, double? azimuth, ObstructionLevel? obstruction}) {
    return FlatWindow(
      id: id,
      name: name ?? this.name,
      azimuth: azimuth ?? this.azimuth,
      obstruction: obstruction ?? this.obstruction,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'azimuth': azimuth,
        'obstruction': obstruction.name,
      };

  factory FlatWindow.fromJson(Map<String, dynamic> json) {
    return FlatWindow(
      id: (json['id'] as String?) ?? 'w1',
      name: (json['name'] as String?) ?? '',
      azimuth: (json['azimuth'] as num?)?.toDouble() ?? 180,
      obstruction: ObstructionLevel.fromName(json['obstruction'] as String?),
    );
  }
}

/// Noise measured in one part of the day, with the window closed and open.
class NoiseReading {
  const NoiseReading({
    required this.slot,
    this.closedAvg,
    this.closedPeak,
    this.openAvg,
    this.openPeak,
  });

  final DaySlot slot;
  final double? closedAvg;
  final double? closedPeak;
  final double? openAvg;
  final double? openPeak;

  bool get isEmpty => closedAvg == null && openAvg == null;

  double? get insulation =>
      closedAvg == null || openAvg == null ? null : openAvg! - closedAvg!;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'slot': slot.name,
        'closedAvg': closedAvg,
        'closedPeak': closedPeak,
        'openAvg': openAvg,
        'openPeak': openPeak,
      };

  factory NoiseReading.fromJson(Map<String, dynamic> json) {
    return NoiseReading(
      slot: DaySlot.fromName(json['slot'] as String?),
      closedAvg: (json['closedAvg'] as num?)?.toDouble(),
      closedPeak: (json['closedPeak'] as num?)?.toDouble(),
      openAvg: (json['openAvg'] as num?)?.toDouble(),
      openPeak: (json['openPeak'] as num?)?.toDouble(),
    );
  }
}

/// Answer to a question for the landlord. [text] is only set on questions the
/// user wrote; built-in ones are translated from [key].
class VisitQuestion {
  const VisitQuestion({required this.key, this.text, this.answer = ''});

  final String key;
  final String? text;
  final String answer;

  bool get isCustom => text != null;
  bool get isAnswered => answer.trim().isNotEmpty;

  VisitQuestion copyWith({String? answer}) =>
      VisitQuestion(key: key, text: text, answer: answer ?? this.answer);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'key': key,
        if (text != null) 'text': text,
        'answer': answer,
      };

  factory VisitQuestion.fromJson(Map<String, dynamic> json) {
    return VisitQuestion(
      key: (json['key'] as String?) ?? '',
      text: json['text'] as String?,
      answer: (json['answer'] as String?) ?? '',
    );
  }
}

/// Reads a JSON list of objects, skipping anything malformed.
List<T> decodeJsonList<T>(Object? raw, T Function(Map<String, dynamic>) build) {
  if (raw is! List) return <T>[];
  return raw
      .whereType<Map>()
      .map((m) => build(m.map((k, v) => MapEntry(k.toString(), v))))
      .toList();
}

List<String> decodeStringList(Object? raw) =>
    raw is List ? raw.map((e) => e.toString()).toList() : <String>[];

class VisitPhoto {
  const VisitPhoto({
    required this.id,
    required this.visitId,
    required this.filePath,
    required this.tag,
    required this.capturedAt,
    this.note = '',
  });

  final String id;
  final String visitId;
  final String filePath;
  final PhotoTag tag;
  final String note;
  final DateTime capturedAt;

  VisitPhoto copyWith({
    String? id,
    String? visitId,
    String? filePath,
    PhotoTag? tag,
    String? note,
    DateTime? capturedAt,
  }) {
    return VisitPhoto(
      id: id ?? this.id,
      visitId: visitId ?? this.visitId,
      filePath: filePath ?? this.filePath,
      tag: tag ?? this.tag,
      note: note ?? this.note,
      capturedAt: capturedAt ?? this.capturedAt,
    );
  }

  Map<String, dynamic> toJson({String? fileNameOverride}) {
    return <String, dynamic>{
      'id': id,
      'visitId': visitId,
      'filePath': fileNameOverride ?? filePath,
      'tag': tag.name,
      'note': note,
      'capturedAt': capturedAt.toIso8601String(),
    };
  }

  factory VisitPhoto.fromJson(Map<String, dynamic> json, {String? visitIdOverride, String? filePathOverride}) {
    return VisitPhoto(
      id: json['id'] as String,
      visitId: visitIdOverride ?? json['visitId'] as String,
      filePath: filePathOverride ?? json['filePath'] as String,
      tag: PhotoTag.fromName(json['tag'] as String?),
      note: (json['note'] as String?) ?? '',
      capturedAt: DateTime.tryParse((json['capturedAt'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}

class FlatVisit {
  const FlatVisit({
    required this.id,
    required this.title,
    this.address = '',
    this.neighborhood = '',
    this.listingUrl = '',
    required this.createdAt,
    required this.updatedAt,
    this.status = VisitStatus.toVisit,
    this.isFavorite = false,
    this.areaSqm = 0,
    this.rooms = 0,
    this.floor,
    this.hasElevator = false,
    this.commuteMinutes = 0,
    this.locationRating = 0,
    this.notes = '',
    this.advertisedRent = 0,
    this.communityFees = 0,
    this.utilitiesEstimate = 0,
    this.depositMonths = 1,
    this.agencyFee = 0,
    this.otherInitialCosts = 0,
    this.latitude = 40.4168,
    this.longitude = -3.7038,
    this.windows = const <FlatWindow>[],
    this.noise = const <NoiseReading>[],
    this.checklist = const <String, CheckRating>{},
    this.questions = const <VisitQuestion>[],
    this.pros = const <String>[],
    this.cons = const <String>[],
    this.appointmentAt,
    this.reminderMinutes,
    this.coverPhotoId,
    this.photos = const <VisitPhoto>[],
  });

  final String id;
  final String title;
  final String address;
  final String neighborhood;
  final String listingUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final VisitStatus status;
  final bool isFavorite;
  final double areaSqm;
  /// 0 = not filled in.
  final int rooms;
  /// null = not filled in; 0 = ground floor.
  final int? floor;
  final bool hasElevator;
  /// 0 = not filled in.
  final int commuteMinutes;
  /// 1..5, 0 = not rated.
  final int locationRating;
  final String notes;
  final double advertisedRent;
  final double communityFees;
  final double utilitiesEstimate;
  final double depositMonths;
  final double agencyFee;
  final double otherInitialCosts;
  final double latitude;
  final double longitude;
  final List<FlatWindow> windows;
  final List<NoiseReading> noise;
  final Map<String, CheckRating> checklist;
  final List<VisitQuestion> questions;
  final List<String> pros;
  final List<String> cons;
  final DateTime? appointmentAt;
  /// Minutes before [appointmentAt]; null = no reminder.
  final int? reminderMinutes;
  final String? coverPhotoId;
  final List<VisitPhoto> photos;

  double get realMonthlyCost => advertisedRent + communityFees + utilitiesEstimate;

  double get moveInCashNeeded =>
      advertisedRent + (advertisedRent * depositMonths) + agencyFee + otherInitialCosts;

  /// Twelve months of real cost plus what is paid once and not returned.
  double get firstYearCost => realMonthlyCost * 12 + agencyFee + otherInitialCosts;

  double? get pricePerSqm => areaSqm > 0 && realMonthlyCost > 0 ? realMonthlyCost / areaSqm : null;

  bool get hasSolar => windows.isNotEmpty;

  /// Loudest reading of the day: that is the one people have to live with.
  double? get closedWindowAvgDb => _maxOf((r) => r.closedAvg);
  double? get closedWindowPeakDb => _maxOf((r) => r.closedPeak);
  double? get openWindowAvgDb => _maxOf((r) => r.openAvg);
  double? get openWindowPeakDb => _maxOf((r) => r.openPeak);

  double? _maxOf(double? Function(NoiseReading) pick) {
    double? best;
    for (final reading in noise) {
      final value = pick(reading);
      if (value != null && (best == null || value > best)) best = value;
    }
    return best;
  }

  /// Average over the parts of the day measured both ways.
  double? get insulationDeltaDb {
    final deltas = noise.map((r) => r.insulation).whereType<double>().toList();
    if (deltas.isEmpty) return null;
    return deltas.reduce((a, b) => a + b) / deltas.length;
  }

  NoiseReading readingFor(DaySlot slot) => noise.firstWhere(
        (r) => r.slot == slot,
        orElse: () => NoiseReading(slot: slot),
      );

  int get defectCount => photos.where((p) => p.tag == PhotoTag.defect).length;

  VisitPhoto? get coverPhoto {
    if (photos.isEmpty) return null;
    for (final p in photos) {
      if (p.id == coverPhotoId) return p;
    }
    for (final p in photos) {
      if (p.tag != PhotoTag.defect && p.tag != PhotoTag.utility) return p;
    }
    return null;
  }

  CheckRating ratingFor(String key) => checklist[key] ?? CheckRating.unknown;

  /// Built-in questions first (answered or not), then the user's own.
  List<VisitQuestion> get allQuestions {
    final byKey = <String, VisitQuestion>{for (final q in questions) q.key: q};
    return <VisitQuestion>[
      for (final key in kQuestionKeys) byKey[key] ?? VisitQuestion(key: key),
      ...questions.where((q) => q.isCustom),
    ];
  }

  FlatVisit withQuestion(VisitQuestion question) {
    final next = <VisitQuestion>[...questions];
    final index = next.indexWhere((q) => q.key == question.key);
    if (index >= 0) {
      next[index] = question;
    } else {
      next.add(question);
    }
    return copyWith(questions: next);
  }

  FlatVisit withReading(NoiseReading reading) {
    final next = noise.where((r) => r.slot != reading.slot).toList();
    if (!reading.isEmpty) next.add(reading);
    next.sort((a, b) => a.slot.index.compareTo(b.slot.index));
    return copyWith(noise: next);
  }

  FlatVisit copyWith({
    String? id,
    String? title,
    String? address,
    String? neighborhood,
    String? listingUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    VisitStatus? status,
    bool? isFavorite,
    double? areaSqm,
    int? rooms,
    int? floor,
    bool? hasElevator,
    int? commuteMinutes,
    int? locationRating,
    String? notes,
    double? advertisedRent,
    double? communityFees,
    double? utilitiesEstimate,
    double? depositMonths,
    double? agencyFee,
    double? otherInitialCosts,
    double? latitude,
    double? longitude,
    List<FlatWindow>? windows,
    List<NoiseReading>? noise,
    Map<String, CheckRating>? checklist,
    List<VisitQuestion>? questions,
    List<String>? pros,
    List<String>? cons,
    DateTime? appointmentAt,
    int? reminderMinutes,
    String? coverPhotoId,
    List<VisitPhoto>? photos,
    bool clearFloor = false,
    bool clearAppointment = false,
    bool clearReminder = false,
  }) {
    return FlatVisit(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      neighborhood: neighborhood ?? this.neighborhood,
      listingUrl: listingUrl ?? this.listingUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      isFavorite: isFavorite ?? this.isFavorite,
      areaSqm: areaSqm ?? this.areaSqm,
      rooms: rooms ?? this.rooms,
      floor: (clearFloor) ? null : (floor ?? this.floor),
      hasElevator: hasElevator ?? this.hasElevator,
      commuteMinutes: commuteMinutes ?? this.commuteMinutes,
      locationRating: locationRating ?? this.locationRating,
      notes: notes ?? this.notes,
      advertisedRent: advertisedRent ?? this.advertisedRent,
      communityFees: communityFees ?? this.communityFees,
      utilitiesEstimate: utilitiesEstimate ?? this.utilitiesEstimate,
      depositMonths: depositMonths ?? this.depositMonths,
      agencyFee: agencyFee ?? this.agencyFee,
      otherInitialCosts: otherInitialCosts ?? this.otherInitialCosts,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      windows: windows ?? this.windows,
      noise: noise ?? this.noise,
      checklist: checklist ?? this.checklist,
      questions: questions ?? this.questions,
      pros: pros ?? this.pros,
      cons: cons ?? this.cons,
      appointmentAt: (clearAppointment) ? null : (appointmentAt ?? this.appointmentAt),
      reminderMinutes: (clearAppointment || clearReminder) ? null : (reminderMinutes ?? this.reminderMinutes),
      coverPhotoId: coverPhotoId ?? this.coverPhotoId,
      photos: photos ?? this.photos,
    );
  }

  Map<String, dynamic> toJson({bool includePhotos = true}) {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'address': address,
      'neighborhood': neighborhood,
      'listingUrl': listingUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'status': status.name,
      'isFavorite': isFavorite,
      'areaSqm': areaSqm,
      'rooms': rooms,
      'floor': floor,
      'hasElevator': hasElevator,
      'commuteMinutes': commuteMinutes,
      'locationRating': locationRating,
      'notes': notes,
      'advertisedRent': advertisedRent,
      'communityFees': communityFees,
      'utilitiesEstimate': utilitiesEstimate,
      'depositMonths': depositMonths,
      'agencyFee': agencyFee,
      'otherInitialCosts': otherInitialCosts,
      'latitude': latitude,
      'longitude': longitude,
      'windows': windows.map((e) => e.toJson()).toList(),
      'noise': noise.map((e) => e.toJson()).toList(),
      'checklist': checklist.map((k, v) => MapEntry(k, v.name)),
      'questions': questions.map((e) => e.toJson()).toList(),
      'pros': pros,
      'cons': cons,
      'appointmentAt': appointmentAt?.toIso8601String(),
      'reminderMinutes': reminderMinutes,
      'coverPhotoId': coverPhotoId,
      if (includePhotos) 'photos': photos.map((p) => p.toJson()).toList(),
    };
  }

  factory FlatVisit.fromJson(
    Map<String, dynamic> json, {
    List<VisitPhoto>? photosOverride,
    String? idOverride,
  }) {
    final visitId = idOverride ?? (json['id'] as String);

    final rawChecklist = json['checklist'];
    final checklistMap = <String, CheckRating>{};
    if (rawChecklist is Map) {
      rawChecklist.forEach((k, v) {
        if (k is String) checklistMap[k] = CheckRating.fromName(v?.toString());
      });
    }

    final photoList = photosOverride ??
        decodeJsonList(json['photos'], (m) => VisitPhoto.fromJson(m, visitIdOverride: visitId));

    // Files written by FlatLens 1.x hold a single window and a single reading.
    final windows = json.containsKey('windows')
        ? decodeJsonList(json['windows'], FlatWindow.fromJson)
        : legacyWindows(json['facadeAzimuth'] as num?, json['obstruction'] as String?);
    final noise = json.containsKey('noise')
        ? decodeJsonList(json['noise'], NoiseReading.fromJson)
        : legacyNoise(
            json['closedWindowAvgDb'] as num?,
            json['closedWindowPeakDb'] as num?,
            json['openWindowAvgDb'] as num?,
            json['openWindowPeakDb'] as num?,
          );

    return FlatVisit(
      id: visitId,
      title: (json['title'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      neighborhood: (json['neighborhood'] as String?) ?? '',
      listingUrl: (json['listingUrl'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? DateTime.now(),
      status: VisitStatus.fromName(json['status'] as String?),
      isFavorite: (json['isFavorite'] as bool?) ?? false,
      areaSqm: (json['areaSqm'] as num?)?.toDouble() ?? 0,
      rooms: (json['rooms'] as num?)?.toInt() ?? 0,
      floor: (json['floor'] as num?)?.toInt(),
      hasElevator: (json['hasElevator'] as bool?) ?? false,
      commuteMinutes: (json['commuteMinutes'] as num?)?.toInt() ?? 0,
      locationRating: (json['locationRating'] as num?)?.toInt() ?? 0,
      notes: (json['notes'] as String?) ?? '',
      advertisedRent: (json['advertisedRent'] as num?)?.toDouble() ?? 0,
      communityFees: (json['communityFees'] as num?)?.toDouble() ?? 0,
      utilitiesEstimate: (json['utilitiesEstimate'] as num?)?.toDouble() ?? 0,
      depositMonths: (json['depositMonths'] as num?)?.toDouble() ?? 1,
      agencyFee: (json['agencyFee'] as num?)?.toDouble() ?? 0,
      otherInitialCosts: (json['otherInitialCosts'] as num?)?.toDouble() ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 40.4168,
      longitude: (json['longitude'] as num?)?.toDouble() ?? -3.7038,
      windows: windows,
      noise: noise,
      checklist: checklistMap,
      questions: decodeJsonList(json['questions'], VisitQuestion.fromJson),
      pros: decodeStringList(json['pros']),
      cons: decodeStringList(json['cons']),
      appointmentAt: DateTime.tryParse((json['appointmentAt'] as String?) ?? ''),
      reminderMinutes: (json['reminderMinutes'] as num?)?.toInt(),
      coverPhotoId: json['coverPhotoId'] as String?,
      photos: photoList,
    );
  }

  static List<FlatWindow> legacyWindows(num? azimuth, String? obstruction) => azimuth == null
      ? <FlatWindow>[]
      : <FlatWindow>[
          FlatWindow(
            id: 'w1',
            azimuth: azimuth.toDouble(),
            obstruction: ObstructionLevel.fromName(obstruction),
          ),
        ];

  static List<NoiseReading> legacyNoise(
    num? closedAvg,
    num? closedPeak,
    num? openAvg,
    num? openPeak,
  ) {
    final reading = NoiseReading(
      slot: DaySlot.morning,
      closedAvg: closedAvg?.toDouble(),
      closedPeak: closedPeak?.toDouble(),
      openAvg: openAvg?.toDouble(),
      openPeak: openPeak?.toDouble(),
    );
    return reading.isEmpty ? <NoiseReading>[] : <NoiseReading>[reading];
  }
}
