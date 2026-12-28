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
    this.areaSqm = 0,
    this.rooms = 2,
    this.floor = 1,
    this.hasElevator = false,
    this.commuteMinutes = 25,
    this.locationRating = 3,
    this.notes = '',
    this.advertisedRent = 0,
    this.communityFees = 0,
    this.utilitiesEstimate = 0,
    this.depositMonths = 1,
    this.agencyFee = 0,
    this.otherInitialCosts = 0,
    this.latitude = 40.4168,
    this.longitude = -3.7038,
    this.facadeAzimuth,
    this.obstruction = ObstructionLevel.street,
    this.closedWindowAvgDb,
    this.closedWindowPeakDb,
    this.openWindowAvgDb,
    this.openWindowPeakDb,
    this.checklist = const <String, CheckRating>{},
    this.photos = const <VisitPhoto>[],
  });

  final String id;
  final String title;
  final String address;
  final String neighborhood;
  final String listingUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double areaSqm;
  final int rooms;
  final int floor;
  final bool hasElevator;
  final int commuteMinutes;
  final int locationRating;
  final String notes;

  // Financials
  final double advertisedRent;
  final double communityFees;
  final double utilitiesEstimate;
  final double depositMonths;
  final double agencyFee;
  final double otherInitialCosts;

  // Solar
  final double latitude;
  final double longitude;
  final double? facadeAzimuth;
  final ObstructionLevel obstruction;

  // Noise
  final double? closedWindowAvgDb;
  final double? closedWindowPeakDb;
  final double? openWindowAvgDb;
  final double? openWindowPeakDb;

  // Checklist & media
  final Map<String, CheckRating> checklist;
  final List<VisitPhoto> photos;

  double get realMonthlyCost => advertisedRent + communityFees + utilitiesEstimate;

  double get moveInCashNeeded =>
      advertisedRent + (advertisedRent * depositMonths) + agencyFee + otherInitialCosts;

  double? get pricePerSqm => areaSqm > 0 ? realMonthlyCost / areaSqm : null;

  double? get insulationDeltaDb {
    if (openWindowAvgDb == null || closedWindowAvgDb == null) return null;
    return openWindowAvgDb! - closedWindowAvgDb!;
  }

  int get defectCount => photos.where((p) => p.tag == PhotoTag.defect).length;

  int get ratedChecklistCount =>
      checklist.values.where((r) => r != CheckRating.unknown).length;

  CheckRating ratingFor(String key) => checklist[key] ?? CheckRating.unknown;

  FlatVisit copyWith({
    String? id,
    String? title,
    String? address,
    String? neighborhood,
    String? listingUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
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
    double? facadeAzimuth,
    bool clearFacadeAzimuth = false,
    ObstructionLevel? obstruction,
    double? closedWindowAvgDb,
    double? closedWindowPeakDb,
    double? openWindowAvgDb,
    double? openWindowPeakDb,
    bool clearClosedNoise = false,
    bool clearOpenNoise = false,
    Map<String, CheckRating>? checklist,
    List<VisitPhoto>? photos,
  }) {
    return FlatVisit(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      neighborhood: neighborhood ?? this.neighborhood,
      listingUrl: listingUrl ?? this.listingUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      areaSqm: areaSqm ?? this.areaSqm,
      rooms: rooms ?? this.rooms,
      floor: floor ?? this.floor,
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
      facadeAzimuth: clearFacadeAzimuth ? null : (facadeAzimuth ?? this.facadeAzimuth),
      obstruction: obstruction ?? this.obstruction,
      closedWindowAvgDb: clearClosedNoise ? null : (closedWindowAvgDb ?? this.closedWindowAvgDb),
      closedWindowPeakDb: clearClosedNoise ? null : (closedWindowPeakDb ?? this.closedWindowPeakDb),
      openWindowAvgDb: clearOpenNoise ? null : (openWindowAvgDb ?? this.openWindowAvgDb),
      openWindowPeakDb: clearOpenNoise ? null : (openWindowPeakDb ?? this.openWindowPeakDb),
      checklist: checklist ?? this.checklist,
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
      'facadeAzimuth': facadeAzimuth,
      'obstruction': obstruction.name,
      'closedWindowAvgDb': closedWindowAvgDb,
      'closedWindowPeakDb': closedWindowPeakDb,
      'openWindowAvgDb': openWindowAvgDb,
      'openWindowPeakDb': openWindowPeakDb,
      'checklist': checklist.map((k, v) => MapEntry(k, v.name)),
      if (includePhotos) 'photos': photos.map((p) => p.toJson()).toList(),
    };
  }

  factory FlatVisit.fromJson(
    Map<String, dynamic> json, {
    List<VisitPhoto>? photosOverride,
    String? idOverride,
  }) {
    final rawChecklist = json['checklist'];
    final checklistMap = <String, CheckRating>{};
    if (rawChecklist is Map) {
      rawChecklist.forEach((k, v) {
        if (k is String) {
          checklistMap[k] = CheckRating.fromName(v?.toString());
        }
      });
    }
    final visitId = idOverride ?? (json['id'] as String);
    final rawPhotos = json['photos'];
    final photoList = photosOverride ??
        (rawPhotos is List
            ? rawPhotos
                .whereType<Map>()
                .map((m) => VisitPhoto.fromJson(
                      m.map((k, v) => MapEntry(k.toString(), v)),
                      visitIdOverride: visitId,
                    ))
                .toList()
            : <VisitPhoto>[]);

    return FlatVisit(
      id: visitId,
      title: (json['title'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      neighborhood: (json['neighborhood'] as String?) ?? '',
      listingUrl: (json['listingUrl'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? DateTime.now(),
      areaSqm: (json['areaSqm'] as num?)?.toDouble() ?? 0,
      rooms: (json['rooms'] as num?)?.toInt() ?? 2,
      floor: (json['floor'] as num?)?.toInt() ?? 1,
      hasElevator: (json['hasElevator'] as bool?) ?? false,
      commuteMinutes: (json['commuteMinutes'] as num?)?.toInt() ?? 25,
      locationRating: (json['locationRating'] as num?)?.toInt() ?? 3,
      notes: (json['notes'] as String?) ?? '',
      advertisedRent: (json['advertisedRent'] as num?)?.toDouble() ?? 0,
      communityFees: (json['communityFees'] as num?)?.toDouble() ?? 0,
      utilitiesEstimate: (json['utilitiesEstimate'] as num?)?.toDouble() ?? 0,
      depositMonths: (json['depositMonths'] as num?)?.toDouble() ?? 1,
      agencyFee: (json['agencyFee'] as num?)?.toDouble() ?? 0,
      otherInitialCosts: (json['otherInitialCosts'] as num?)?.toDouble() ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 40.4168,
      longitude: (json['longitude'] as num?)?.toDouble() ?? -3.7038,
      facadeAzimuth: (json['facadeAzimuth'] as num?)?.toDouble(),
      obstruction: ObstructionLevel.fromName(json['obstruction'] as String?),
      closedWindowAvgDb: (json['closedWindowAvgDb'] as num?)?.toDouble(),
      closedWindowPeakDb: (json['closedWindowPeakDb'] as num?)?.toDouble(),
      openWindowAvgDb: (json['openWindowAvgDb'] as num?)?.toDouble(),
      openWindowPeakDb: (json['openWindowPeakDb'] as num?)?.toDouble(),
      checklist: checklistMap,
      photos: photoList,
    );
  }
}
