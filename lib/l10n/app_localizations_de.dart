// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'FlatLens';

  @override
  String get tabVisits => 'Besichtigungen';

  @override
  String get tabCompare => 'Vergleich';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String get newVisit => 'Neue Wohnung';

  @override
  String get searchHint => 'Wohnung oder Viertel suchen...';

  @override
  String get sortScore => 'Score';

  @override
  String get sortCost => 'Warmmiete';

  @override
  String get sortRecent => 'Neueste';

  @override
  String get emptyTitle => 'Jede Wohnung präzise prüfen';

  @override
  String get emptySubtitle =>
      'Sonnenstunden, Straßenlärm, echte Warmmiete und Übergabefotos — 100 % offline, ohne Account.';

  @override
  String get startFirstVisit => 'Erste Besichtigung starten';

  @override
  String get loadSampleFlats => '3 Beispielwohnungen laden';

  @override
  String get deleteVisit => 'Besichtigung löschen';

  @override
  String get deleteVisitConfirm =>
      'Diese Wohnung und alle lokalen Fotos löschen?';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get done => 'Fertig';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get shareExport => 'Teilen & Exportieren';

  @override
  String get exportPdfTitle => 'Besichtigungsbericht (PDF)';

  @override
  String get exportPdfSubtitle =>
      'Vollständige Übersicht mit Score, Sonne, Lärm, Kosten & Fotos';

  @override
  String get exportDepositTitle => 'Übergabeprotokoll / Kaution (PDF)';

  @override
  String get exportDepositSubtitle => 'Mängel- und Zählerfotos mit Zeitstempel';

  @override
  String get exportPackageTitle => '.flatlens-Paket teilen';

  @override
  String get exportPackageSubtitle =>
      'Daten + Fotos offline an Partner oder WG senden';

  @override
  String get importPackageTitle => '.flatlens-Paket importieren';

  @override
  String get importPackageSubtitle =>
      'Geteilte Wohnung von einem anderen Gerät hinzufügen';

  @override
  String get packageImported => 'Wohnung importiert';

  @override
  String get importError => 'Datei konnte nicht importiert werden';

  @override
  String get noDefectsForHandover =>
      'Noch keine Mängel- oder Zählerfotos erfasst.';

  @override
  String get scoreLabel => 'SCORE';

  @override
  String get axisLight => 'Licht';

  @override
  String get axisSilence => 'Ruhe';

  @override
  String get axisCost => 'Kosten';

  @override
  String get axisCondition => 'Zustand';

  @override
  String get axisLocation => 'Lage';

  @override
  String get instrumentSolar => 'Sonnenvisier';

  @override
  String get instrumentNoise => 'Lärmmesser';

  @override
  String get instrumentPhotos => 'Fotos';

  @override
  String get instrumentCost => 'Warmmiete';

  @override
  String get instrumentChecklist => 'Checkliste';

  @override
  String get notMeasured => 'Zum Messen tippen';

  @override
  String get summerSun => 'Sommer';

  @override
  String get winterSun => 'Winter';

  @override
  String get todaySun => 'Heute';

  @override
  String get solarVisorTitle => 'Sonnenvisier';

  @override
  String get solarHint => 'Auf das Fenster richten oder manuell drehen';

  @override
  String get followCompass => 'Live-Kompass';

  @override
  String get manualDial => 'Manuell';

  @override
  String get magneticWarning =>
      'Magnetische Störung im Gebäude — bitte manuell einstellen.';

  @override
  String get obstructionLabel => 'Ausblick';

  @override
  String get obstructionOpen => 'Frei';

  @override
  String get obstructionStreet => 'Straße';

  @override
  String get obstructionCourtyard => 'Innenhof';

  @override
  String get locationLatLabel => 'Breitengrad / Stadt';

  @override
  String get useGps => 'GPS nutzen';

  @override
  String get gpsUnavailable => 'Standort nicht verfügbar — Stadt wählen.';

  @override
  String get southHemisphereBadge => 'Südhalbkugel (Norden = sonnigste Seite)';

  @override
  String get northHemisphereBadge => 'Nordhalbkugel (Süden = sonnigste Seite)';

  @override
  String get sunProfileMorning => 'Morgensonne';

  @override
  String get sunProfileAfternoon => 'Nachmittagssonne';

  @override
  String get sunProfileAllDay => 'Ganztägig Sonne';

  @override
  String get sunProfileLow => 'Wenig direkte Sonne';

  @override
  String get saveSolar => 'Ausrichtung speichern';

  @override
  String get noiseMeterTitle => 'Ruhe-Messer';

  @override
  String get noiseDisclaimer =>
      'Relativer Vergleich zwischen Besichtigungen. Ersetzt kein geeichtes Schallpegelmessgerät.';

  @override
  String get windowClosed => 'Fenster zu';

  @override
  String get windowOpen => 'Fenster auf';

  @override
  String get measure10s => '10 s messen';

  @override
  String get stopMeasure => 'Stopp';

  @override
  String get measuring => 'Messung läuft...';

  @override
  String get avgLabel => 'SCHNITT';

  @override
  String get peakLabel => 'SPITZE';

  @override
  String get insulationLabel => 'Fensterdämmung';

  @override
  String get manualDbOverride => 'Manuelle dB-Anpassung';

  @override
  String get micPermissionDenied =>
      'Mikrofon verweigert. Nutze den manuellen Regler oder erlaube es in den Einstellungen.';

  @override
  String get noiseQuiet => 'Sehr ruhig';

  @override
  String get noiseModerate => 'Mäßig';

  @override
  String get noiseBusy => 'Belebte Straße';

  @override
  String get noiseLoud => 'Laut';

  @override
  String get saveNoise => 'Messwerte speichern';

  @override
  String get photosTitle => 'Markierte Fotos';

  @override
  String get takePhoto => 'Kamera';

  @override
  String get pickGallery => 'Galerie';

  @override
  String get filterAll => 'Alle';

  @override
  String get tagLiving => 'Wohnen';

  @override
  String get tagKitchen => 'Küche';

  @override
  String get tagBath => 'Bad';

  @override
  String get tagBedroom => 'Schlafen';

  @override
  String get tagDefect => 'Mangel';

  @override
  String get tagUtility => 'Zähler';

  @override
  String get tagView => 'Ausblick';

  @override
  String get photoNoteHint =>
      'Notiz hinzufügen (z. B. Feuchtigkeitsfleck, Kratzer)...';

  @override
  String get noPhotosYet =>
      'Nimm markierte Fotos direkt bei der Besichtigung auf.';

  @override
  String get defectsShort => 'Mängel';

  @override
  String get flatDetailsTitle => 'Wohnungsdaten';

  @override
  String get flatTitleLabel => 'Titel';

  @override
  String get flatTitleHint => 'z. B. Altbau Südbalkon Kreuzberg';

  @override
  String get addressLabel => 'Adresse';

  @override
  String get neighborhoodLabel => 'Stadtteil';

  @override
  String get listingUrlLabel => 'Inserat-Link (ImmoScout24, Kleinanzeigen...)';

  @override
  String get openListing => 'Inserat öffnen';

  @override
  String get roomsLabel => 'Zimmer';

  @override
  String get floorLabel => 'Etage';

  @override
  String get elevatorLabel => 'Aufzug';

  @override
  String get commuteLabel => 'Arbeitsweg (Min.)';

  @override
  String get locationRatingLabel => 'Lagegefühl';

  @override
  String get notesLabel => 'Notizen';

  @override
  String get costBreakdownTitle => 'Echte Kosten (Warmmiete)';

  @override
  String get advertisedRentLabel => 'Kaltmiete';

  @override
  String get communityFeesLabel => 'Nebenkosten';

  @override
  String get utilitiesLabel => 'Strom / Gas / Internet';

  @override
  String get depositMonthsLabel => 'Kaution (Monate)';

  @override
  String get agencyFeeLabel => 'Makler / Provision';

  @override
  String get otherInitialLabel => 'Sonstige Einzugskosten';

  @override
  String get areaLabel => 'Wohnfläche';

  @override
  String get realMonthlyLabel => 'Echte Monatskosten';

  @override
  String get moveInCashLabel => 'Einzugskapital';

  @override
  String get pricePerAreaLabel => 'Preis /';

  @override
  String get checklistTitle => 'Schnell-Checkliste';

  @override
  String get ratingGood => 'Gut';

  @override
  String get ratingFair => 'Okay';

  @override
  String get ratingPoor => 'Schlecht';

  @override
  String get ratingUnknown => '—';

  @override
  String get checkWaterPressure => 'Wasserdruck';

  @override
  String get checkWindowsGlazing => 'Fenster & Dichtung';

  @override
  String get checkDampness => 'Kein Schimmel';

  @override
  String get checkHeatingAc => 'Heizung / Klima';

  @override
  String get checkElectricalPanel => 'Sicherungskasten';

  @override
  String get checkBoilerAppliances => 'Boiler & Geräte';

  @override
  String get checkElevatorAccess => 'Haus & Treppenhaus';

  @override
  String get checkNaturalLight => 'Tageslicht';

  @override
  String get checkMobileSignal => 'Mobilfunk';

  @override
  String get checkNeighborhoodVibe => 'Straßenatmosphäre';

  @override
  String get compareTitle => 'Radar-Vergleich';

  @override
  String get compareEmpty =>
      'Füge mindestens 2 Wohnungen hinzu, um sie im Radar zu vergleichen.';

  @override
  String get selectUpToThree => 'Bis zu 3 Wohnungen wählen';

  @override
  String get prioritiesTitle => 'Deine Prioritäten';

  @override
  String get prioritiesSubtitle =>
      'Regler verschieben, um das Ranking live anzupassen';

  @override
  String get comparisonTableTitle => 'Direktvergleich';

  @override
  String get winnerBadge => 'TOP';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get languageSystem => 'Systemstandard';

  @override
  String get themeLabel => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Papier Hell';

  @override
  String get themeDark => 'Carbon Dunkel';

  @override
  String get currencyLabel => 'Währung';

  @override
  String get areaUnitLabel => 'Flächeneinheit';

  @override
  String get monthlyBudgetLabel => 'Monatsbudget-Ziel';

  @override
  String get micCalibrationLabel => 'Mikrofon-Kalibrierung';

  @override
  String get privacyBadgeTitle => '100 % Offline · Kein Account';

  @override
  String get privacyBadgeSubtitle =>
      'Alle Besichtigungen, Lärmmessungen, Sonnenwerte und Fotos bleiben lokal auf deinem Gerät.';

  @override
  String get perMonthShort => '/Mon.';
}
