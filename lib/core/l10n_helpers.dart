import '../core/solar_engine.dart';
import '../l10n/app_localizations.dart';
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
