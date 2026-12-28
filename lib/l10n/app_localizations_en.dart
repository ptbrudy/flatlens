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
  String get scoreLabel => 'Score';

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
  String get solarHint =>
      'Point the phone at the window, or turn the dial with your finger';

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
  String get peakLabel => 'Peak';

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
  String get checklistTitle => 'Checklist';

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
  String get compareTitle => 'Compare flats';

  @override
  String get compareEmpty =>
      'Add at least 2 flats to compare them side by side on the radar chart.';

  @override
  String get selectUpToThree => 'Select up to 3 flats';

  @override
  String get prioritiesTitle => 'Your Priorities';

  @override
  String get prioritiesSubtitle => 'Move a slider and the ranking updates';

  @override
  String get comparisonTableTitle => 'Side-by-Side Specs';

  @override
  String get winnerBadge => 'Best';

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
  String get themeLight => 'Tracing paper';

  @override
  String get themeDark => 'Blueprint';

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

  @override
  String get statusToVisit => 'To visit';

  @override
  String get statusVisited => 'Visited';

  @override
  String get statusApplied => 'Applied';

  @override
  String get statusDiscarded => 'Ruled out';

  @override
  String get statusLabel => 'Status';

  @override
  String get filterFavorites => 'Favourites';

  @override
  String get favoriteAdd => 'Add to favourites';

  @override
  String get favoriteRemove => 'Remove from favourites';

  @override
  String get noResults => 'No flats match. Clear the search or the filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get appointmentTitle => 'Appointment';

  @override
  String get appointmentAdd => 'Set date and time';

  @override
  String get appointmentRemove => 'Remove appointment';

  @override
  String get nextVisitTitle => 'Next visit';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get reminderNone => 'None';

  @override
  String get reminder30 => '30 min before';

  @override
  String get reminder60 => '1 hour before';

  @override
  String get reminder120 => '2 hours before';

  @override
  String get reminderDay => '1 day before';

  @override
  String get reminderPast =>
      'That reminder time has already passed, so you will not be notified.';

  @override
  String get notificationsDenied =>
      'Notifications are off. Turn them on in system settings to get reminders.';

  @override
  String notificationBody(String time) {
    return 'Your visit starts at $time.';
  }

  @override
  String get sectionSummary => 'Summary';

  @override
  String get sectionMeasure => 'Measure';

  @override
  String get sectionCosts => 'Costs';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get guidedStart => 'Start guided visit';

  @override
  String get guidedTitle => 'Guided visit';

  @override
  String guidedStep(String current, String total) {
    return 'Step $current of $total';
  }

  @override
  String get guidedNext => 'Next';

  @override
  String get guidedBack => 'Back';

  @override
  String get guidedFinish => 'Finish visit';

  @override
  String get guidedDone => 'Visit finished and marked as visited';

  @override
  String get guidedArrival => 'The street and the building';

  @override
  String get guidedArrivalHint =>
      'Look around before you go in. What would coming home at night feel like?';

  @override
  String get guidedCondition => 'Condition of the flat';

  @override
  String get guidedConditionHint =>
      'Open taps, move blinds, look behind furniture.';

  @override
  String get guidedLight => 'Sun through the windows';

  @override
  String get guidedLightHint =>
      'Stand at each main window and point the phone outside.';

  @override
  String get guidedNoise => 'Noise';

  @override
  String get guidedNoiseHint =>
      'Ask for silence for ten seconds: once with the window closed, once open.';

  @override
  String get guidedPhotos => 'Photos';

  @override
  String get guidedPhotosHint =>
      'Photograph every room, every defect and every meter.';

  @override
  String get guidedQuestionsHint =>
      'Ask now. It is harder to get answers by message later.';

  @override
  String get guidedVerdict => 'First impression';

  @override
  String get guidedVerdictHint => 'Write it down before you see the next one.';

  @override
  String get questionsTitle => 'Questions for the landlord';

  @override
  String get questionAdd => 'Add question';

  @override
  String get questionAnswerHint => 'Answer';

  @override
  String get questionRemove => 'Remove question';

  @override
  String get qIncluded => 'Which bills are included in the rent?';

  @override
  String get qDeposit => 'How much is the deposit, and when is it returned?';

  @override
  String get qDuration =>
      'How long is the contract, and how can I leave early?';

  @override
  String get qPriceUpdate => 'How will the rent go up each year?';

  @override
  String get qRegistration => 'Can I register my address here?';

  @override
  String get qRepairs => 'Who pays for repairs, and how fast are they done?';

  @override
  String get qNeighbors => 'What are the neighbours like?';

  @override
  String get qWhyFree => 'Why did the last tenants leave?';

  @override
  String get qPets => 'Are pets allowed?';

  @override
  String get qMoveIn => 'When could I move in?';

  @override
  String get prosTitle => 'What I like';

  @override
  String get consTitle => 'What puts me off';

  @override
  String get addItemHint => 'Write and add';

  @override
  String get addLabel => 'Add';

  @override
  String get removeLabel => 'Remove';

  @override
  String get checklistEdit => 'Edit checklist';

  @override
  String get checklistEditHint =>
      'Choose what to check in every flat. Hidden points do not count towards the score.';

  @override
  String get checklistAddHint => 'New point to check';

  @override
  String get windowAdd => 'Add window';

  @override
  String get windowRemove => 'Remove this window';

  @override
  String get windowName => 'Window name';

  @override
  String windowDefaultName(String number) {
    return 'Window $number';
  }

  @override
  String get homeSun => 'Direct sun in the home';

  @override
  String get sunNone => 'No direct sun';

  @override
  String get clockNote =>
      'Local clock time, daylight saving included. Neighbouring buildings are an estimate.';

  @override
  String get slotLabel => 'Time of day';

  @override
  String get slotMorning => 'Morning';

  @override
  String get slotAfternoon => 'Midday';

  @override
  String get slotEvening => 'Evening';

  @override
  String get slotNight => 'Night';

  @override
  String get slotWorstNote =>
      'The noisiest time of day is the one that counts for the score.';

  @override
  String get clearReading => 'Delete this reading';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupExport => 'Create backup';

  @override
  String get backupExportHint =>
      'One file with every flat, photo and setting. Keep it outside this phone.';

  @override
  String get backupRestore => 'Restore backup';

  @override
  String get backupRestoreHint => 'Choose a .flatlensbackup file';

  @override
  String backupConfirm(String count) {
    return 'The backup has $count flats. “Add” keeps what you have now. “Replace” deletes it first.';
  }

  @override
  String get backupReplace => 'Replace';

  @override
  String get backupRestored => 'Backup restored';

  @override
  String get storageError =>
      'Could not save. Free up space on the phone and try again.';

  @override
  String get loadError =>
      'Your flats could not be opened. Close the app and open it again before adding anything.';

  @override
  String get exportError => 'Could not create the file. Try again.';

  @override
  String get photoError =>
      'Could not add the photo. Check the camera and photo permissions.';

  @override
  String get photoMissing => 'Photo file not available';

  @override
  String get photoDeleteConfirm => 'Delete this photo?';

  @override
  String get provisionalScore => 'Provisional score';

  @override
  String measuredCount(String count) {
    return '$count of 5 areas measured';
  }

  @override
  String get noScoreYet => 'No measurements yet';

  @override
  String get setAsCover => 'Use as cover';

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'E';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'W';

  @override
  String get yearlyCost => 'First-year cost';

  @override
  String overBudget(String amount) {
    return '$amount over budget';
  }

  @override
  String underBudget(String amount) {
    return '$amount under budget';
  }

  @override
  String get compareLimit => 'Three is the maximum. Remove one first.';
}
