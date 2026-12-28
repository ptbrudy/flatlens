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
  String get scoreLabel => 'Note';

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
  String get solarHint =>
      'Richte das Handy auf das Fenster oder drehe die Skala';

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
  String get peakLabel => 'Spitze';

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
  String get checklistTitle => 'Checkliste';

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
  String get compareTitle => 'Wohnungen vergleichen';

  @override
  String get compareEmpty =>
      'Füge mindestens 2 Wohnungen hinzu, um sie im Radar zu vergleichen.';

  @override
  String get selectUpToThree => 'Bis zu 3 Wohnungen wählen';

  @override
  String get prioritiesTitle => 'Deine Prioritäten';

  @override
  String get prioritiesSubtitle => 'Regler bewegen, Rangliste ändert sich';

  @override
  String get comparisonTableTitle => 'Direktvergleich';

  @override
  String get winnerBadge => 'Beste';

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
  String get themeLight => 'Transparentpapier';

  @override
  String get themeDark => 'Blaupause';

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

  @override
  String get statusToVisit => 'Zu besichtigen';

  @override
  String get statusVisited => 'Besichtigt';

  @override
  String get statusApplied => 'Beworben';

  @override
  String get statusDiscarded => 'Aussortiert';

  @override
  String get statusLabel => 'Status';

  @override
  String get filterFavorites => 'Favoriten';

  @override
  String get favoriteAdd => 'Zu Favoriten hinzufügen';

  @override
  String get favoriteRemove => 'Aus Favoriten entfernen';

  @override
  String get noResults =>
      'Keine Wohnung passt. Suche oder Filter zurücksetzen.';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get appointmentTitle => 'Termin';

  @override
  String get appointmentAdd => 'Datum und Uhrzeit festlegen';

  @override
  String get appointmentRemove => 'Termin entfernen';

  @override
  String get nextVisitTitle => 'Nächste Besichtigung';

  @override
  String get reminderLabel => 'Erinnerung';

  @override
  String get reminderNone => 'Keine';

  @override
  String get reminder30 => '30 Min. vorher';

  @override
  String get reminder60 => '1 Std. vorher';

  @override
  String get reminder120 => '2 Std. vorher';

  @override
  String get reminderDay => '1 Tag vorher';

  @override
  String get reminderPast =>
      'Die Erinnerungszeit liegt in der Vergangenheit, es kommt keine Benachrichtigung.';

  @override
  String get notificationsDenied =>
      'Benachrichtigungen sind aus. Aktiviere sie in den Systemeinstellungen.';

  @override
  String notificationBody(String time) {
    return 'Deine Besichtigung beginnt um $time.';
  }

  @override
  String get sectionSummary => 'Übersicht';

  @override
  String get sectionMeasure => 'Messen';

  @override
  String get sectionCosts => 'Kosten';

  @override
  String get sectionNotes => 'Notizen';

  @override
  String get guidedStart => 'Geführte Besichtigung starten';

  @override
  String get guidedTitle => 'Geführte Besichtigung';

  @override
  String guidedStep(String current, String total) {
    return 'Schritt $current von $total';
  }

  @override
  String get guidedNext => 'Weiter';

  @override
  String get guidedBack => 'Zurück';

  @override
  String get guidedFinish => 'Besichtigung abschließen';

  @override
  String get guidedDone =>
      'Besichtigung abgeschlossen und als besichtigt markiert';

  @override
  String get guidedArrival => 'Straße und Haus';

  @override
  String get guidedArrivalHint =>
      'Schau dich um, bevor du hineingehst. Wie wäre es, nachts hierher zurückzukommen?';

  @override
  String get guidedCondition => 'Zustand der Wohnung';

  @override
  String get guidedConditionHint =>
      'Wasserhähne öffnen, Rollläden bewegen, hinter Möbel schauen.';

  @override
  String get guidedLight => 'Sonne durch die Fenster';

  @override
  String get guidedLightHint =>
      'Stell dich an jedes Hauptfenster und richte das Handy nach draußen.';

  @override
  String get guidedNoise => 'Lärm';

  @override
  String get guidedNoiseHint =>
      'Bitte um zehn Sekunden Ruhe: einmal mit geschlossenem, einmal mit offenem Fenster.';

  @override
  String get guidedPhotos => 'Fotos';

  @override
  String get guidedPhotosHint =>
      'Fotografiere jeden Raum, jeden Mangel und jeden Zähler.';

  @override
  String get guidedQuestionsHint =>
      'Frag jetzt. Später per Nachricht bekommst du schwerer Antworten.';

  @override
  String get guidedVerdict => 'Erster Eindruck';

  @override
  String get guidedVerdictHint =>
      'Schreib ihn auf, bevor du die nächste siehst.';

  @override
  String get questionsTitle => 'Fragen an den Vermieter';

  @override
  String get questionAdd => 'Frage hinzufügen';

  @override
  String get questionAnswerHint => 'Antwort';

  @override
  String get questionRemove => 'Frage entfernen';

  @override
  String get qIncluded => 'Welche Nebenkosten sind in der Miete enthalten?';

  @override
  String get qDeposit =>
      'Wie hoch ist die Kaution und wann wird sie zurückgezahlt?';

  @override
  String get qDuration =>
      'Wie lange läuft der Vertrag und wie kann ich früher kündigen?';

  @override
  String get qPriceUpdate => 'Wie wird die Miete jährlich angepasst?';

  @override
  String get qRegistration => 'Kann ich mich hier anmelden?';

  @override
  String get qRepairs =>
      'Wer zahlt Reparaturen und wie schnell werden sie erledigt?';

  @override
  String get qNeighbors => 'Wie sind die Nachbarn?';

  @override
  String get qWhyFree => 'Warum sind die Vormieter ausgezogen?';

  @override
  String get qPets => 'Sind Haustiere erlaubt?';

  @override
  String get qMoveIn => 'Wann könnte ich einziehen?';

  @override
  String get prosTitle => 'Was mir gefällt';

  @override
  String get consTitle => 'Was mich stört';

  @override
  String get addItemHint => 'Schreiben und hinzufügen';

  @override
  String get addLabel => 'Hinzufügen';

  @override
  String get removeLabel => 'Entfernen';

  @override
  String get checklistEdit => 'Checkliste bearbeiten';

  @override
  String get checklistEditHint =>
      'Wähle, was du in jeder Wohnung prüfst. Ausgeblendete Punkte zählen nicht.';

  @override
  String get checklistAddHint => 'Neuer Prüfpunkt';

  @override
  String get windowAdd => 'Fenster hinzufügen';

  @override
  String get windowRemove => 'Dieses Fenster entfernen';

  @override
  String get windowName => 'Name des Fensters';

  @override
  String windowDefaultName(String number) {
    return 'Fenster $number';
  }

  @override
  String get homeSun => 'Direkte Sonne in der Wohnung';

  @override
  String get sunNone => 'Keine direkte Sonne';

  @override
  String get clockNote =>
      'Ortszeit inklusive Sommerzeit. Nachbargebäude sind geschätzt.';

  @override
  String get slotLabel => 'Tageszeit';

  @override
  String get slotMorning => 'Morgen';

  @override
  String get slotAfternoon => 'Mittag';

  @override
  String get slotEvening => 'Abend';

  @override
  String get slotNight => 'Nacht';

  @override
  String get slotWorstNote => 'Für die Note zählt die lauteste Tageszeit.';

  @override
  String get clearReading => 'Messung löschen';

  @override
  String get backupTitle => 'Datensicherung';

  @override
  String get backupExport => 'Sicherung erstellen';

  @override
  String get backupExportHint =>
      'Eine Datei mit allen Wohnungen, Fotos und Einstellungen. Bewahre sie außerhalb dieses Handys auf.';

  @override
  String get backupRestore => 'Sicherung wiederherstellen';

  @override
  String get backupRestoreHint => 'Wähle eine .flatlensbackup-Datei';

  @override
  String backupConfirm(String count) {
    return 'Die Sicherung enthält $count Wohnungen. „Hinzufügen“ behält Vorhandenes. „Ersetzen“ löscht es zuerst.';
  }

  @override
  String get backupReplace => 'Ersetzen';

  @override
  String get backupRestored => 'Sicherung wiederhergestellt';

  @override
  String get storageError =>
      'Speichern fehlgeschlagen. Gib Speicherplatz frei und versuche es erneut.';

  @override
  String get loadError =>
      'Deine Wohnungen konnten nicht geöffnet werden. Starte die App neu, bevor du etwas hinzufügst.';

  @override
  String get exportError =>
      'Datei konnte nicht erstellt werden. Versuche es erneut.';

  @override
  String get photoError =>
      'Foto konnte nicht hinzugefügt werden. Prüfe die Berechtigungen.';

  @override
  String get photoMissing => 'Fotodatei nicht verfügbar';

  @override
  String get photoDeleteConfirm => 'Dieses Foto löschen?';

  @override
  String get provisionalScore => 'Vorläufige Note';

  @override
  String measuredCount(String count) {
    return '$count von 5 Bereichen gemessen';
  }

  @override
  String get noScoreYet => 'Noch keine Messungen';

  @override
  String get setAsCover => 'Als Titelbild verwenden';

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'O';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'W';

  @override
  String get yearlyCost => 'Kosten im ersten Jahr';

  @override
  String overBudget(String amount) {
    return '$amount über dem Budget';
  }

  @override
  String underBudget(String amount) {
    return '$amount unter dem Budget';
  }

  @override
  String get compareLimit => 'Höchstens drei. Entferne zuerst eine.';
}
