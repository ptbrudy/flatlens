import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/visit.dart';

extension L10nHelpers on AppLocalizations {
  String checklistLabel(String key) {
    return switch (key) {
      'waterPressure' => checkWaterPressure,
      'windowsGlazing' => checkWindowsGlazing,
      'dampness' => checkDampness,
      'heatingAc' => checkHeatingAc,
      'electricalPanel' => checkElectricalPanel,
      'boilerAppliances' => checkBoilerAppliances,
      'elevatorAccess' => checkElevatorAccess,
      'naturalLight' => checkNaturalLight,
      'mobileSignal' => checkMobileSignal,
      'neighborhoodVibe' => checkNeighborhoodVibe,
      _ => key,
    };
  }

  String checklistItemLabel(ChecklistItem item) => item.label ?? checklistLabel(item.key);

  String statusLabelFor(VisitStatus status) {
    return switch (status) {
      VisitStatus.toVisit => statusToVisit,
      VisitStatus.visited => statusVisited,
      VisitStatus.applied => statusApplied,
      VisitStatus.discarded => statusDiscarded,
    };
  }

  String slotLabelFor(DaySlot slot) {
    return switch (slot) {
      DaySlot.morning => slotMorning,
      DaySlot.afternoon => slotAfternoon,
      DaySlot.evening => slotEvening,
      DaySlot.night => slotNight,
    };
  }

  String questionLabel(VisitQuestion question) {
    return question.text ??
        switch (question.key) {
          'included' => qIncluded,
          'deposit' => qDeposit,
          'duration' => qDuration,
          'priceUpdate' => qPriceUpdate,
          'registration' => qRegistration,
          'repairs' => qRepairs,
          'neighbors' => qNeighbors,
          'whyFree' => qWhyFree,
          'pets' => qPets,
          'moveIn' => qMoveIn,
          _ => question.key,
        };
  }

  String reminderLabelFor(int? minutes) {
    return switch (minutes) {
      null => reminderNone,
      30 => reminder30,
      60 => reminder60,
      120 => reminder120,
      1440 => reminderDay,
      _ => '$minutes min',
    };
  }

  /// "SW" becomes "SO" in Spanish; in German "O" is east.
  String direction(String code) => code
      .split('')
      .map(
        (letter) => switch (letter) {
          'N' => cardinalN,
          'E' => cardinalE,
          'S' => cardinalS,
          'W' => cardinalW,
          _ => letter,
        },
      )
      .join();

  String windowLabel(FlatWindow window, int index) =>
      window.name.isEmpty ? windowDefaultName('${index + 1}') : window.name;

  String ratingLabel(CheckRating rating) {
    return switch (rating) {
      CheckRating.good => ratingGood,
      CheckRating.fair => ratingFair,
      CheckRating.poor => ratingPoor,
      CheckRating.unknown => ratingUnknown,
    };
  }

  String photoTagLabel(PhotoTag tag) {
    return switch (tag) {
      PhotoTag.living => tagLiving,
      PhotoTag.kitchen => tagKitchen,
      PhotoTag.bath => tagBath,
      PhotoTag.bedroom => tagBedroom,
      PhotoTag.defect => tagDefect,
      PhotoTag.utility => tagUtility,
      PhotoTag.view => tagView,
    };
  }

  String obstructionLabelFor(ObstructionLevel level) {
    return switch (level) {
      ObstructionLevel.open => obstructionOpen,
      ObstructionLevel.street => obstructionStreet,
      ObstructionLevel.courtyard => obstructionCourtyard,
    };
  }

  String sunProfileLabel(SunProfile profile) {
    return switch (profile) {
      SunProfile.morning => sunProfileMorning,
      SunProfile.afternoon => sunProfileAfternoon,
      SunProfile.allDay => sunProfileAllDay,
      SunProfile.low => sunProfileLow,
    };
  }

  String noiseBandLabel(String bandKey) {
    return switch (bandKey) {
      'quiet' => noiseQuiet,
      'moderate' => noiseModerate,
      'busy' => noiseBusy,
      _ => noiseLoud,
    };
  }
}
