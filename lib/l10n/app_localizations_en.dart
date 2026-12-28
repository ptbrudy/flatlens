// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FlatLens';

  @override
  String get tabVisits => 'Visits';

  @override
  String get tabCompare => 'Compare';

  @override
  String get tabSettings => 'Settings';

  @override
  String get newVisit => 'New Visit';

  @override
  String get searchHint => 'Search flats or neighborhoods...';

  @override
  String get sortScore => 'Score';

  @override
  String get sortCost => 'Real Cost';

  @override
  String get sortRecent => 'Recent';

  @override
  String get emptyTitle => 'Inspect every flat with precision';

  @override
  String get emptySubtitle =>
      'Track sunlight, street noise, real monthly cost, and move-in photos — 100% offline, zero accounts.';

  @override
  String get startFirstVisit => 'Start First Visit';

  @override
  String get loadSampleFlats => 'Load 3 Sample Flats';

  @override
  String get deleteVisit => 'Delete Visit';

  @override
  String get deleteVisitConfirm =>
      'Delete this flat and all of its local photos?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get shareExport => 'Share & Export';

  @override
  String get exportPdfTitle => 'Inspection Report (PDF)';

  @override
  String get exportPdfSubtitle =>
      'Full summary with scores, solar, noise, costs & photos';

  @override
  String get exportDepositTitle => 'Deposit Handover (PDF)';

  @override
  String get exportDepositSubtitle =>
      'Timestamped defect & meter photos for deposit protection';

  @override
  String get exportPackageTitle => 'Share .flatlens Package';

  @override
  String get exportPackageSubtitle =>
      'Send data + photos to your partner or roommate offline';

  @override
  String get importPackageTitle => 'Import .flatlens Package';

  @override
  String get importPackageSubtitle => 'Add a flat shared from another phone';

  @override
  String get packageImported => 'Flat imported into your visits';

  @override
  String get importError => 'Could not import this file';

  @override
  String get noDefectsForHandover =>
      'No defect or utility meter photos recorded yet.';

  @override
  String get scoreLabel => 'SCORE';

  @override
  String get axisLight => 'Light';

  @override
  String get axisSilence => 'Silence';

  @override
  String get axisCost => 'Cost';

  @override
  String get axisCondition => 'Condition';

  @override
  String get axisLocation => 'Location';

  @override
  String get instrumentSolar => 'Solar Visor';

  @override
  String get instrumentNoise => 'Silence Meter';

  @override
  String get instrumentPhotos => 'Tagged Photos';

  @override
  String get instrumentCost => 'Real Cost';

  @override
  String get instrumentChecklist => 'Checklist';

  @override
  String get notMeasured => 'Tap to measure';

  @override
  String get summerSun => 'Summer';

  @override
  String get winterSun => 'Winter';

  @override
  String get todaySun => 'Today';

  @override
  String get solarVisorTitle => 'Solar Visor';

  @override
  String get solarHint => 'Point toward the window or drag the dial manually';

  @override
  String get followCompass => 'Live Compass';

  @override
  String get manualDial => 'Manual Dial';

  @override
  String get magneticWarning =>
      'Magnetic interference detected indoors — drag dial manually for accuracy.';

  @override
  String get obstructionLabel => 'Outside View';

  @override
  String get obstructionOpen => 'Open';

  @override
  String get obstructionStreet => 'Street';

  @override
  String get obstructionCourtyard => 'Courtyard';

  @override
  String get locationLatLabel => 'Latitude / City';

  @override
  String get useGps => 'Use GPS';

  @override
  String get gpsUnavailable => 'Location unavailable — choose a city preset.';

  @override
  String get southHemisphereBadge => 'Southern Hemisphere (North = Sunniest)';

  @override
  String get northHemisphereBadge => 'Northern Hemisphere (South = Sunniest)';

  @override
  String get sunProfileMorning => 'Morning sun';

  @override
  String get sunProfileAfternoon => 'Afternoon sun';

  @override
  String get sunProfileAllDay => 'All-day sun';

  @override
  String get sunProfileLow => 'Limited direct sun';

  @override
  String get saveSolar => 'Save Orientation';

  @override
  String get noiseMeterTitle => 'Silence Meter';

  @override
  String get noiseDisclaimer =>
      'Relative visit-to-visit measurement only. Phone microphones are not calibrated legal sound meters.';

  @override
  String get windowClosed => 'Window Closed';

  @override
  String get windowOpen => 'Window Open';

  @override
  String get measure10s => 'Measure 10 s';

  @override
  String get stopMeasure => 'Stop';

  @override
  String get measuring => 'Measuring...';

  @override
  String get avgLabel => 'AVG';

  @override
  String get peakLabel => 'PEAK';

  @override
  String get insulationLabel => 'Window Insulation';

  @override
  String get manualDbOverride => 'Manual dB adjustment';

  @override
  String get micPermissionDenied =>
      'Microphone permission denied. Use manual slider below or enable it in settings.';

  @override
  String get noiseQuiet => 'Very quiet';

  @override
  String get noiseModerate => 'Moderate';

  @override
  String get noiseBusy => 'Busy street';

  @override
  String get noiseLoud => 'Loud';

  @override
  String get saveNoise => 'Save Readings';

  @override
  String get photosTitle => 'Tagged Photos';

  @override
  String get takePhoto => 'Camera';

  @override
  String get pickGallery => 'Gallery';

  @override
  String get filterAll => 'All';

  @override
  String get tagLiving => 'Living';

  @override
  String get tagKitchen => 'Kitchen';

  @override
  String get tagBath => 'Bath';

  @override
  String get tagBedroom => 'Bedroom';

  @override
  String get tagDefect => 'Defect';

  @override
  String get tagUtility => 'Meter';

  @override
  String get tagView => 'View';

  @override
  String get photoNoteHint =>
      'Add a note (e.g. crack near window frame, damp spot)...';

  @override
  String get noPhotosYet =>
      'Capture tagged photos on the fly during your visit.';

  @override
  String get defectsShort => 'defects';

  @override
  String get flatDetailsTitle => 'Flat Details';

  @override
  String get flatTitleLabel => 'Title';

  @override
  String get flatTitleHint => 'e.g. Sunny Loft on Oak St';

  @override
  String get addressLabel => 'Address';

  @override
  String get neighborhoodLabel => 'Neighborhood';

  @override
  String get listingUrlLabel =>
      'Listing URL (Idealista, ImmoScout, Rightmove...)';

  @override
  String get openListing => 'Open Listing';

  @override
  String get roomsLabel => 'Rooms';

  @override
  String get floorLabel => 'Floor';

  @override
  String get elevatorLabel => 'Elevator';

  @override
  String get commuteLabel => 'Commute (min)';

  @override
  String get locationRatingLabel => 'Neighborhood Feel';

  @override
  String get notesLabel => 'Notes';

  @override
  String get costBreakdownTitle => 'Real Cost Calculator';

  @override
  String get advertisedRentLabel => 'Advertised Rent';

  @override
  String get communityFeesLabel => 'Building / HOA Fees';

  @override
  String get utilitiesLabel => 'Utilities Est.';

  @override
  String get depositMonthsLabel => 'Deposit (months)';

  @override
  String get agencyFeeLabel => 'Agency / Broker Fee';

  @override
  String get otherInitialLabel => 'Other Move-in Costs';

  @override
  String get areaLabel => 'Area';

  @override
  String get realMonthlyLabel => 'Real Monthly Cost';

  @override
  String get moveInCashLabel => 'Cash to Move In';

  @override
  String get pricePerAreaLabel => 'Price /';

  @override
  String get checklistTitle => 'Tactile Inspection';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingFair => 'Fair';

  @override
  String get ratingPoor => 'Poor';

  @override
  String get ratingUnknown => '—';

  @override
  String get checkWaterPressure => 'Water Pressure';

  @override
  String get checkWindowsGlazing => 'Windows & Glazing';

  @override
  String get checkDampness => 'No Damp / Mold';

  @override
  String get checkHeatingAc => 'Heating & A/C';

  @override
  String get checkElectricalPanel => 'Electrical Panel';

  @override
  String get checkBoilerAppliances => 'Boiler & Appliances';

  @override
  String get checkElevatorAccess => 'Building & Stairs';

  @override
  String get checkNaturalLight => 'Natural Light';

  @override
  String get checkMobileSignal => 'Mobile Signal';

  @override
  String get checkNeighborhoodVibe => 'Street Vibe';

  @override
  String get compareTitle => 'Radar Comparator';

  @override
  String get compareEmpty =>
      'Add at least 2 flats to compare them side by side on the radar chart.';

  @override
  String get selectUpToThree => 'Select up to 3 flats';

  @override
  String get prioritiesTitle => 'Your Priorities';

  @override
  String get prioritiesSubtitle =>
      'Adjust sliders to re-rank flats in real time';

  @override
  String get comparisonTableTitle => 'Side-by-Side Specs';

  @override
  String get winnerBadge => 'BEST';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System Default';

  @override
  String get themeLabel => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Paper Light';

  @override
  String get themeDark => 'Carbon Dark';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get areaUnitLabel => 'Area Unit';

  @override
  String get monthlyBudgetLabel => 'Monthly Budget Target';

  @override
  String get micCalibrationLabel => 'Mic Calibration Offset';

  @override
  String get privacyBadgeTitle => '100% Offline · Zero Accounts';

  @override
  String get privacyBadgeSubtitle =>
      'All visits, decibel tests, solar calculations, and photos stay solely on your device.';

  @override
  String get perMonthShort => '/mo';
}
