import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FlatLens'**
  String get appTitle;

  /// No description provided for @tabVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get tabVisits;

  /// No description provided for @tabCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get tabCompare;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @newVisit.
  ///
  /// In en, this message translates to:
  /// **'New Visit'**
  String get newVisit;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search flats or neighborhoods...'**
  String get searchHint;

  /// No description provided for @sortScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get sortScore;

  /// No description provided for @sortCost.
  ///
  /// In en, this message translates to:
  /// **'Real Cost'**
  String get sortCost;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sortRecent;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspect every flat with precision'**
  String get emptyTitle;

  /// No description provided for @emptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track sunlight, street noise, real monthly cost, and move-in photos — 100% offline, zero accounts.'**
  String get emptySubtitle;

  /// No description provided for @startFirstVisit.
  ///
  /// In en, this message translates to:
  /// **'Start First Visit'**
  String get startFirstVisit;

  /// No description provided for @loadSampleFlats.
  ///
  /// In en, this message translates to:
  /// **'Load 3 Sample Flats'**
  String get loadSampleFlats;

  /// No description provided for @deleteVisit.
  ///
  /// In en, this message translates to:
  /// **'Delete Visit'**
  String get deleteVisit;

  /// No description provided for @deleteVisitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this flat and all of its local photos?'**
  String get deleteVisitConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @shareExport.
  ///
  /// In en, this message translates to:
  /// **'Share & Export'**
  String get shareExport;

  /// No description provided for @exportPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection Report (PDF)'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full summary with scores, solar, noise, costs & photos'**
  String get exportPdfSubtitle;

  /// No description provided for @exportDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit Handover (PDF)'**
  String get exportDepositTitle;

  /// No description provided for @exportDepositSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Timestamped defect & meter photos for deposit protection'**
  String get exportDepositSubtitle;

  /// No description provided for @exportPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Share .flatlens Package'**
  String get exportPackageTitle;

  /// No description provided for @exportPackageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send data + photos to your partner or roommate offline'**
  String get exportPackageSubtitle;

  /// No description provided for @importPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Import .flatlens Package'**
  String get importPackageTitle;

  /// No description provided for @importPackageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a flat shared from another phone'**
  String get importPackageSubtitle;

  /// No description provided for @packageImported.
  ///
  /// In en, this message translates to:
  /// **'Flat imported into your visits'**
  String get packageImported;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Could not import this file'**
  String get importError;

  /// No description provided for @noDefectsForHandover.
  ///
  /// In en, this message translates to:
  /// **'No defect or utility meter photos recorded yet.'**
  String get noDefectsForHandover;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// No description provided for @axisLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get axisLight;

  /// No description provided for @axisSilence.
  ///
  /// In en, this message translates to:
  /// **'Silence'**
  String get axisSilence;

  /// No description provided for @axisCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get axisCost;

  /// No description provided for @axisCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get axisCondition;

  /// No description provided for @axisLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get axisLocation;

  /// No description provided for @instrumentSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar Visor'**
  String get instrumentSolar;

  /// No description provided for @instrumentNoise.
  ///
  /// In en, this message translates to:
  /// **'Silence Meter'**
  String get instrumentNoise;

  /// No description provided for @instrumentPhotos.
  ///
  /// In en, this message translates to:
  /// **'Tagged Photos'**
  String get instrumentPhotos;

  /// No description provided for @notMeasured.
  ///
  /// In en, this message translates to:
  /// **'Tap to measure'**
  String get notMeasured;

  /// No description provided for @summerSun.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get summerSun;

  /// No description provided for @winterSun.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get winterSun;

  /// No description provided for @todaySun.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todaySun;

  /// No description provided for @solarVisorTitle.
  ///
  /// In en, this message translates to:
  /// **'Solar Visor'**
  String get solarVisorTitle;

  /// No description provided for @solarHint.
  ///
  /// In en, this message translates to:
  /// **'Point the phone at the window, or turn the dial with your finger'**
  String get solarHint;

  /// No description provided for @followCompass.
  ///
  /// In en, this message translates to:
  /// **'Live Compass'**
  String get followCompass;

  /// No description provided for @manualDial.
  ///
  /// In en, this message translates to:
  /// **'Manual Dial'**
  String get manualDial;

  /// No description provided for @magneticWarning.
  ///
  /// In en, this message translates to:
  /// **'Magnetic interference detected indoors — drag dial manually for accuracy.'**
  String get magneticWarning;

  /// No description provided for @obstructionLabel.
  ///
  /// In en, this message translates to:
  /// **'Outside View'**
  String get obstructionLabel;

  /// No description provided for @obstructionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get obstructionOpen;

  /// No description provided for @obstructionStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get obstructionStreet;

  /// No description provided for @obstructionCourtyard.
  ///
  /// In en, this message translates to:
  /// **'Courtyard'**
  String get obstructionCourtyard;

  /// No description provided for @locationLatLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude / City'**
  String get locationLatLabel;

  /// No description provided for @useGps.
  ///
  /// In en, this message translates to:
  /// **'Use GPS'**
  String get useGps;

  /// No description provided for @gpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable — choose a city preset.'**
  String get gpsUnavailable;

  /// No description provided for @sunProfileMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning sun'**
  String get sunProfileMorning;

  /// No description provided for @sunProfileAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon sun'**
  String get sunProfileAfternoon;

  /// No description provided for @sunProfileAllDay.
  ///
  /// In en, this message translates to:
  /// **'All-day sun'**
  String get sunProfileAllDay;

  /// No description provided for @sunProfileLow.
  ///
  /// In en, this message translates to:
  /// **'Limited direct sun'**
  String get sunProfileLow;

  /// No description provided for @saveSolar.
  ///
  /// In en, this message translates to:
  /// **'Save Orientation'**
  String get saveSolar;

  /// No description provided for @noiseMeterTitle.
  ///
  /// In en, this message translates to:
  /// **'Silence Meter'**
  String get noiseMeterTitle;

  /// No description provided for @noiseDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Relative visit-to-visit measurement only. Phone microphones are not calibrated legal sound meters.'**
  String get noiseDisclaimer;

  /// No description provided for @windowClosed.
  ///
  /// In en, this message translates to:
  /// **'Window Closed'**
  String get windowClosed;

  /// No description provided for @windowOpen.
  ///
  /// In en, this message translates to:
  /// **'Window Open'**
  String get windowOpen;

  /// No description provided for @measure10s.
  ///
  /// In en, this message translates to:
  /// **'Measure 10 s'**
  String get measure10s;

  /// No description provided for @stopMeasure.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopMeasure;

  /// No description provided for @peakLabel.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peakLabel;

  /// No description provided for @insulationLabel.
  ///
  /// In en, this message translates to:
  /// **'Window Insulation'**
  String get insulationLabel;

  /// No description provided for @manualDbOverride.
  ///
  /// In en, this message translates to:
  /// **'Manual dB adjustment'**
  String get manualDbOverride;

  /// No description provided for @micPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied. Use manual slider below or enable it in settings.'**
  String get micPermissionDenied;

  /// No description provided for @noiseQuiet.
  ///
  /// In en, this message translates to:
  /// **'Very quiet'**
  String get noiseQuiet;

  /// No description provided for @noiseModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get noiseModerate;

  /// No description provided for @noiseBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy street'**
  String get noiseBusy;

  /// No description provided for @noiseLoud.
  ///
  /// In en, this message translates to:
  /// **'Loud'**
  String get noiseLoud;

  /// No description provided for @photosTitle.
  ///
  /// In en, this message translates to:
  /// **'Tagged Photos'**
  String get photosTitle;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get takePhoto;

  /// No description provided for @pickGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get pickGallery;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @tagLiving.
  ///
  /// In en, this message translates to:
  /// **'Living'**
  String get tagLiving;

  /// No description provided for @tagKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get tagKitchen;

  /// No description provided for @tagBath.
  ///
  /// In en, this message translates to:
  /// **'Bath'**
  String get tagBath;

  /// No description provided for @tagBedroom.
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get tagBedroom;

  /// No description provided for @tagDefect.
  ///
  /// In en, this message translates to:
  /// **'Defect'**
  String get tagDefect;

  /// No description provided for @tagUtility.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get tagUtility;

  /// No description provided for @tagView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get tagView;

  /// No description provided for @photoNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note (e.g. crack near window frame, damp spot)...'**
  String get photoNoteHint;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'Capture tagged photos on the fly during your visit.'**
  String get noPhotosYet;

  /// No description provided for @defectsShort.
  ///
  /// In en, this message translates to:
  /// **'defects'**
  String get defectsShort;

  /// No description provided for @flatDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat Details'**
  String get flatDetailsTitle;

  /// No description provided for @flatTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get flatTitleLabel;

  /// No description provided for @flatTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sunny Loft on Oak St'**
  String get flatTitleHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @neighborhoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Neighborhood'**
  String get neighborhoodLabel;

  /// No description provided for @listingUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Listing URL (Idealista, ImmoScout, Rightmove...)'**
  String get listingUrlLabel;

  /// No description provided for @openListing.
  ///
  /// In en, this message translates to:
  /// **'Open Listing'**
  String get openListing;

  /// No description provided for @roomsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get roomsLabel;

  /// No description provided for @floorLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floorLabel;

  /// No description provided for @elevatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Elevator'**
  String get elevatorLabel;

  /// No description provided for @commuteLabel.
  ///
  /// In en, this message translates to:
  /// **'Commute (min)'**
  String get commuteLabel;

  /// No description provided for @locationRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Neighborhood Feel'**
  String get locationRatingLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @costBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Real Cost Calculator'**
  String get costBreakdownTitle;

  /// No description provided for @advertisedRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Advertised Rent'**
  String get advertisedRentLabel;

  /// No description provided for @communityFeesLabel.
  ///
  /// In en, this message translates to:
  /// **'Building / HOA Fees'**
  String get communityFeesLabel;

  /// No description provided for @utilitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Utilities Est.'**
  String get utilitiesLabel;

  /// No description provided for @depositMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposit (months)'**
  String get depositMonthsLabel;

  /// No description provided for @agencyFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Agency / Broker Fee'**
  String get agencyFeeLabel;

  /// No description provided for @otherInitialLabel.
  ///
  /// In en, this message translates to:
  /// **'Other Move-in Costs'**
  String get otherInitialLabel;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get areaLabel;

  /// No description provided for @realMonthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Real Monthly Cost'**
  String get realMonthlyLabel;

  /// No description provided for @moveInCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash to Move In'**
  String get moveInCashLabel;

  /// No description provided for @pricePerAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Price /'**
  String get pricePerAreaLabel;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklistTitle;

  /// No description provided for @ratingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingGood;

  /// No description provided for @ratingFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get ratingFair;

  /// No description provided for @ratingPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get ratingPoor;

  /// No description provided for @ratingUnknown.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get ratingUnknown;

  /// No description provided for @checkWaterPressure.
  ///
  /// In en, this message translates to:
  /// **'Water Pressure'**
  String get checkWaterPressure;

  /// No description provided for @checkWindowsGlazing.
  ///
  /// In en, this message translates to:
  /// **'Windows & Glazing'**
  String get checkWindowsGlazing;

  /// No description provided for @checkDampness.
  ///
  /// In en, this message translates to:
  /// **'No Damp / Mold'**
  String get checkDampness;

  /// No description provided for @checkHeatingAc.
  ///
  /// In en, this message translates to:
  /// **'Heating & A/C'**
  String get checkHeatingAc;

  /// No description provided for @checkElectricalPanel.
  ///
  /// In en, this message translates to:
  /// **'Electrical Panel'**
  String get checkElectricalPanel;

  /// No description provided for @checkBoilerAppliances.
  ///
  /// In en, this message translates to:
  /// **'Boiler & Appliances'**
  String get checkBoilerAppliances;

  /// No description provided for @checkElevatorAccess.
  ///
  /// In en, this message translates to:
  /// **'Building & Stairs'**
  String get checkElevatorAccess;

  /// No description provided for @checkNaturalLight.
  ///
  /// In en, this message translates to:
  /// **'Natural Light'**
  String get checkNaturalLight;

  /// No description provided for @checkMobileSignal.
  ///
  /// In en, this message translates to:
  /// **'Mobile Signal'**
  String get checkMobileSignal;

  /// No description provided for @checkNeighborhoodVibe.
  ///
  /// In en, this message translates to:
  /// **'Street Vibe'**
  String get checkNeighborhoodVibe;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare flats'**
  String get compareTitle;

  /// No description provided for @compareEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 flats to compare them side by side on the radar chart.'**
  String get compareEmpty;

  /// No description provided for @selectUpToThree.
  ///
  /// In en, this message translates to:
  /// **'Select up to 3 flats'**
  String get selectUpToThree;

  /// No description provided for @prioritiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Priorities'**
  String get prioritiesTitle;

  /// No description provided for @prioritiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move a slider and the ranking updates'**
  String get prioritiesSubtitle;

  /// No description provided for @comparisonTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Side-by-Side Specs'**
  String get comparisonTableTitle;

  /// No description provided for @winnerBadge.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get winnerBadge;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Tracing paper'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Blueprint'**
  String get themeDark;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @areaUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Area Unit'**
  String get areaUnitLabel;

  /// No description provided for @monthlyBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Budget Target'**
  String get monthlyBudgetLabel;

  /// No description provided for @micCalibrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Mic Calibration Offset'**
  String get micCalibrationLabel;

  /// No description provided for @privacyBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'100% Offline · Zero Accounts'**
  String get privacyBadgeTitle;

  /// No description provided for @privacyBadgeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All visits, decibel tests, solar calculations, and photos stay solely on your device.'**
  String get privacyBadgeSubtitle;

  /// No description provided for @perMonthShort.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get perMonthShort;

  /// No description provided for @statusToVisit.
  ///
  /// In en, this message translates to:
  /// **'To visit'**
  String get statusToVisit;

  /// No description provided for @statusVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get statusVisited;

  /// No description provided for @statusApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get statusApplied;

  /// No description provided for @statusDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Ruled out'**
  String get statusDiscarded;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @filterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get filterFavorites;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get favoriteRemove;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No flats match. Clear the search or the filters.'**
  String get noResults;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @appointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get appointmentTitle;

  /// No description provided for @appointmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Set date and time'**
  String get appointmentAdd;

  /// No description provided for @appointmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove appointment'**
  String get appointmentRemove;

  /// No description provided for @nextVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get nextVisitTitle;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reminderNone;

  /// No description provided for @reminder30.
  ///
  /// In en, this message translates to:
  /// **'30 min before'**
  String get reminder30;

  /// No description provided for @reminder60.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get reminder60;

  /// No description provided for @reminder120.
  ///
  /// In en, this message translates to:
  /// **'2 hours before'**
  String get reminder120;

  /// No description provided for @reminderDay.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get reminderDay;

  /// No description provided for @reminderPast.
  ///
  /// In en, this message translates to:
  /// **'That reminder time has already passed, so you will not be notified.'**
  String get reminderPast;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Turn them on in system settings to get reminders.'**
  String get notificationsDenied;

  /// No description provided for @notificationBody.
  ///
  /// In en, this message translates to:
  /// **'Your visit starts at {time}.'**
  String notificationBody(String time);

  /// No description provided for @sectionSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get sectionSummary;

  /// No description provided for @sectionMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get sectionMeasure;

  /// No description provided for @sectionCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get sectionCosts;

  /// No description provided for @sectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// No description provided for @guidedStart.
  ///
  /// In en, this message translates to:
  /// **'Start guided visit'**
  String get guidedStart;

  /// No description provided for @guidedTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided visit'**
  String get guidedTitle;

  /// No description provided for @guidedStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String guidedStep(String current, String total);

  /// No description provided for @guidedNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guidedNext;

  /// No description provided for @guidedBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get guidedBack;

  /// No description provided for @guidedFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish visit'**
  String get guidedFinish;

  /// No description provided for @guidedDone.
  ///
  /// In en, this message translates to:
  /// **'Visit finished and marked as visited'**
  String get guidedDone;

  /// No description provided for @guidedArrival.
  ///
  /// In en, this message translates to:
  /// **'The street and the building'**
  String get guidedArrival;

  /// No description provided for @guidedArrivalHint.
  ///
  /// In en, this message translates to:
  /// **'Look around before you go in. What would coming home at night feel like?'**
  String get guidedArrivalHint;

  /// No description provided for @guidedCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition of the flat'**
  String get guidedCondition;

  /// No description provided for @guidedConditionHint.
  ///
  /// In en, this message translates to:
  /// **'Open taps, move blinds, look behind furniture.'**
  String get guidedConditionHint;

  /// No description provided for @guidedLight.
  ///
  /// In en, this message translates to:
  /// **'Sun through the windows'**
  String get guidedLight;

  /// No description provided for @guidedLightHint.
  ///
  /// In en, this message translates to:
  /// **'Stand at each main window and point the phone outside.'**
  String get guidedLightHint;

  /// No description provided for @guidedNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise'**
  String get guidedNoise;

  /// No description provided for @guidedNoiseHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for silence for ten seconds: once with the window closed, once open.'**
  String get guidedNoiseHint;

  /// No description provided for @guidedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get guidedPhotos;

  /// No description provided for @guidedPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Photograph every room, every defect and every meter.'**
  String get guidedPhotosHint;

  /// No description provided for @guidedQuestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Ask now. It is harder to get answers by message later.'**
  String get guidedQuestionsHint;

  /// No description provided for @guidedVerdict.
  ///
  /// In en, this message translates to:
  /// **'First impression'**
  String get guidedVerdict;

  /// No description provided for @guidedVerdictHint.
  ///
  /// In en, this message translates to:
  /// **'Write it down before you see the next one.'**
  String get guidedVerdictHint;

  /// No description provided for @questionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions for the landlord'**
  String get questionsTitle;

  /// No description provided for @questionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get questionAdd;

  /// No description provided for @questionAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get questionAnswerHint;

  /// No description provided for @questionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove question'**
  String get questionRemove;

  /// No description provided for @qIncluded.
  ///
  /// In en, this message translates to:
  /// **'Which bills are included in the rent?'**
  String get qIncluded;

  /// No description provided for @qDeposit.
  ///
  /// In en, this message translates to:
  /// **'How much is the deposit, and when is it returned?'**
  String get qDeposit;

  /// No description provided for @qDuration.
  ///
  /// In en, this message translates to:
  /// **'How long is the contract, and how can I leave early?'**
  String get qDuration;

  /// No description provided for @qPriceUpdate.
  ///
  /// In en, this message translates to:
  /// **'How will the rent go up each year?'**
  String get qPriceUpdate;

  /// No description provided for @qRegistration.
  ///
  /// In en, this message translates to:
  /// **'Can I register my address here?'**
  String get qRegistration;

  /// No description provided for @qRepairs.
  ///
  /// In en, this message translates to:
  /// **'Who pays for repairs, and how fast are they done?'**
  String get qRepairs;

  /// No description provided for @qNeighbors.
  ///
  /// In en, this message translates to:
  /// **'What are the neighbours like?'**
  String get qNeighbors;

  /// No description provided for @qWhyFree.
  ///
  /// In en, this message translates to:
  /// **'Why did the last tenants leave?'**
  String get qWhyFree;

  /// No description provided for @qPets.
  ///
  /// In en, this message translates to:
  /// **'Are pets allowed?'**
  String get qPets;

  /// No description provided for @qMoveIn.
  ///
  /// In en, this message translates to:
  /// **'When could I move in?'**
  String get qMoveIn;

  /// No description provided for @prosTitle.
  ///
  /// In en, this message translates to:
  /// **'What I like'**
  String get prosTitle;

  /// No description provided for @consTitle.
  ///
  /// In en, this message translates to:
  /// **'What puts me off'**
  String get consTitle;

  /// No description provided for @addItemHint.
  ///
  /// In en, this message translates to:
  /// **'Write and add'**
  String get addItemHint;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addLabel;

  /// No description provided for @removeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLabel;

  /// No description provided for @checklistEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit checklist'**
  String get checklistEdit;

  /// No description provided for @checklistEditHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what to check in every flat. Hidden points do not count towards the score.'**
  String get checklistEditHint;

  /// No description provided for @checklistAddHint.
  ///
  /// In en, this message translates to:
  /// **'New point to check'**
  String get checklistAddHint;

  /// No description provided for @windowAdd.
  ///
  /// In en, this message translates to:
  /// **'Add window'**
  String get windowAdd;

  /// No description provided for @windowRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this window'**
  String get windowRemove;

  /// No description provided for @windowName.
  ///
  /// In en, this message translates to:
  /// **'Window name'**
  String get windowName;

  /// No description provided for @windowDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Window {number}'**
  String windowDefaultName(String number);

  /// No description provided for @homeSun.
  ///
  /// In en, this message translates to:
  /// **'Direct sun in the home'**
  String get homeSun;

  /// No description provided for @sunNone.
  ///
  /// In en, this message translates to:
  /// **'No direct sun'**
  String get sunNone;

  /// No description provided for @clockNote.
  ///
  /// In en, this message translates to:
  /// **'Local clock time, daylight saving included. Neighbouring buildings are an estimate.'**
  String get clockNote;

  /// No description provided for @slotLabel.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get slotLabel;

  /// No description provided for @slotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get slotMorning;

  /// No description provided for @slotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Midday'**
  String get slotAfternoon;

  /// No description provided for @slotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get slotEvening;

  /// No description provided for @slotNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get slotNight;

  /// No description provided for @slotWorstNote.
  ///
  /// In en, this message translates to:
  /// **'The noisiest time of day is the one that counts for the score.'**
  String get slotWorstNote;

  /// No description provided for @clearReading.
  ///
  /// In en, this message translates to:
  /// **'Delete this reading'**
  String get clearReading;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'One file with every flat, photo and setting. Keep it outside this phone.'**
  String get backupExportHint;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a .flatlensbackup file'**
  String get backupRestoreHint;

  /// No description provided for @backupConfirm.
  ///
  /// In en, this message translates to:
  /// **'The backup has {count} flats. “Add” keeps what you have now. “Replace” deletes it first.'**
  String backupConfirm(String count);

  /// No description provided for @backupReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupReplace;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupRestored;

  /// No description provided for @storageError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Free up space on the phone and try again.'**
  String get storageError;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Your flats could not be opened. Close the app and open it again before adding anything.'**
  String get loadError;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the file. Try again.'**
  String get exportError;

  /// No description provided for @photoError.
  ///
  /// In en, this message translates to:
  /// **'Could not add the photo. Check the camera and photo permissions.'**
  String get photoError;

  /// No description provided for @photoMissing.
  ///
  /// In en, this message translates to:
  /// **'Photo file not available'**
  String get photoMissing;

  /// No description provided for @photoDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get photoDeleteConfirm;

  /// No description provided for @provisionalScore.
  ///
  /// In en, this message translates to:
  /// **'Provisional score'**
  String get provisionalScore;

  /// No description provided for @measuredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 areas measured'**
  String measuredCount(String count);

  /// No description provided for @noScoreYet.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet'**
  String get noScoreYet;

  /// No description provided for @setAsCover.
  ///
  /// In en, this message translates to:
  /// **'Use as cover'**
  String get setAsCover;

  /// No description provided for @cardinalN.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get cardinalN;

  /// No description provided for @cardinalE.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get cardinalE;

  /// No description provided for @cardinalS.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get cardinalS;

  /// No description provided for @cardinalW.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get cardinalW;

  /// No description provided for @yearlyCost.
  ///
  /// In en, this message translates to:
  /// **'First-year cost'**
  String get yearlyCost;

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String overBudget(String amount);

  /// No description provided for @underBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} under budget'**
  String underBudget(String amount);

  /// No description provided for @compareLimit.
  ///
  /// In en, this message translates to:
  /// **'Three is the maximum. Remove one first.'**
  String get compareLimit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
