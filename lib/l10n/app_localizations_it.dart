// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'FlatLens';

  @override
  String get tabVisits => 'Visite';

  @override
  String get tabCompare => 'Confronta';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String get newVisit => 'Nuova visita';

  @override
  String get searchHint => 'Cerca casa o quartiere...';

  @override
  String get sortScore => 'Punteggio';

  @override
  String get sortCost => 'Costo reale';

  @override
  String get sortRecent => 'Recenti';

  @override
  String get emptyTitle => 'Ispeziona ogni casa con precisione';

  @override
  String get emptySubtitle =>
      'Ore di sole, rumore reale, costo mensile e foto per la cauzione — 100 % offline, senza account.';

  @override
  String get startFirstVisit => 'Inizia la prima visita';

  @override
  String get loadSampleFlats => 'Carica 3 case di esempio';

  @override
  String get deleteVisit => 'Elimina visita';

  @override
  String get deleteVisitConfirm =>
      'Eliminare questo appartamento e tutte le foto locali?';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get save => 'Salva';

  @override
  String get done => 'Fatto';

  @override
  String get edit => 'Modifica';

  @override
  String get shareExport => 'Condividi ed esporta';

  @override
  String get exportPdfTitle => 'Report visita (PDF)';

  @override
  String get exportPdfSubtitle =>
      'Riepilogo completo con punteggi, sole, rumore, costi e foto';

  @override
  String get exportDepositTitle => 'Verbale cauzione (PDF)';

  @override
  String get exportDepositSubtitle =>
      'Foto di difetti e contatori con data e ora';

  @override
  String get exportPackageTitle => 'Condividi pacchetto .flatlens';

  @override
  String get exportPackageSubtitle =>
      'Invia dati e foto offline al partner o coinquilino';

  @override
  String get importPackageTitle => 'Importa pacchetto .flatlens';

  @override
  String get importPackageSubtitle =>
      'Aggiungi una casa condivisa da un altro telefono';

  @override
  String get packageImported => 'Casa importata nelle tue visite';

  @override
  String get importError => 'Impossibile importare questo file';

  @override
  String get noDefectsForHandover =>
      'Nessuna foto di difetti o contatori registrata.';

  @override
  String get scoreLabel => 'VOTO';

  @override
  String get axisLight => 'Luce';

  @override
  String get axisSilence => 'Silenzio';

  @override
  String get axisCost => 'Costo';

  @override
  String get axisCondition => 'Stato';

  @override
  String get axisLocation => 'Zona';

  @override
  String get instrumentSolar => 'Visore solare';

  @override
  String get instrumentNoise => 'Fonometro';

  @override
  String get instrumentPhotos => 'Foto';

  @override
  String get instrumentCost => 'Costo reale';

  @override
  String get instrumentChecklist => 'Checklist';

  @override
  String get notMeasured => 'Tocca per misurare';

  @override
  String get summerSun => 'Estate';

  @override
  String get winterSun => 'Inverno';

  @override
  String get todaySun => 'Oggi';

  @override
  String get solarVisorTitle => 'Visore solare';

  @override
  String get solarHint => 'Punta verso la finestra o ruota manualmente';

  @override
  String get followCompass => 'Bussola live';

  @override
  String get manualDial => 'Manuale';

  @override
  String get magneticWarning =>
      'Interferenza magnetica rilevata — ruota il quadrante manualmente.';

  @override
  String get obstructionLabel => 'Affaccio';

  @override
  String get obstructionOpen => 'Aperto';

  @override
  String get obstructionStreet => 'Strada';

  @override
  String get obstructionCourtyard => 'Cortile';

  @override
  String get locationLatLabel => 'Latitudine / Città';

  @override
  String get useGps => 'Usa GPS';

  @override
  String get gpsUnavailable => 'Posizione non disponibile — scegli una città.';

  @override
  String get southHemisphereBadge => 'Emisfero sud (Nord = più sole)';

  @override
  String get northHemisphereBadge => 'Emisfero nord (Sud = più sole)';

  @override
  String get sunProfileMorning => 'Sole al mattino';

  @override
  String get sunProfileAfternoon => 'Sole al pomeriggio';

  @override
  String get sunProfileAllDay => 'Sole tutto il giorno';

  @override
  String get sunProfileLow => 'Poco sole diretto';

  @override
  String get saveSolar => 'Salva orientamento';

  @override
  String get noiseMeterTitle => 'Misuratore di silenzio';

  @override
  String get noiseDisclaimer =>
      'Misurazione relativa per confrontare le visite. Non sostituisce un fonometro omologato.';

  @override
  String get windowClosed => 'Finestra chiusa';

  @override
  String get windowOpen => 'Finestra aperta';

  @override
  String get measure10s => 'Misura 10 s';

  @override
  String get stopMeasure => 'Stop';

  @override
  String get measuring => 'Misurazione...';

  @override
  String get avgLabel => 'MEDIA';

  @override
  String get peakLabel => 'PICCO';

  @override
  String get insulationLabel => 'Isolamento finestra';

  @override
  String get manualDbOverride => 'Regolazione manuale dB';

  @override
  String get micPermissionDenied =>
      'Microfono negato. Usa il cursore manuale o abilitalo nelle impostazioni.';

  @override
  String get noiseQuiet => 'Molto silenzioso';

  @override
  String get noiseModerate => 'Moderato';

  @override
  String get noiseBusy => 'Strada trafficata';

  @override
  String get noiseLoud => 'Rumoroso';

  @override
  String get saveNoise => 'Salva misure';

  @override
  String get photosTitle => 'Foto etichettate';

  @override
  String get takePhoto => 'Fotocamera';

  @override
  String get pickGallery => 'Galleria';

  @override
  String get filterAll => 'Tutte';

  @override
  String get tagLiving => 'Soggiorno';

  @override
  String get tagKitchen => 'Cucina';

  @override
  String get tagBath => 'Bagno';

  @override
  String get tagBedroom => 'Camera';

  @override
  String get tagDefect => 'Difetto';

  @override
  String get tagUtility => 'Contatore';

  @override
  String get tagView => 'Vista';

  @override
  String get photoNoteHint =>
      'Aggiungi nota (es. macchia di umidità, graffio)...';

  @override
  String get noPhotosYet =>
      'Scatta foto ordinate per categoria durante la visita.';

  @override
  String get defectsShort => 'difetti';

  @override
  String get flatDetailsTitle => 'Dettagli casa';

  @override
  String get flatTitleLabel => 'Nome';

  @override
  String get flatTitleHint => 'es. Bilocale luminoso Navigli';

  @override
  String get addressLabel => 'Indirizzo';

  @override
  String get neighborhoodLabel => 'Quartiere';

  @override
  String get listingUrlLabel => 'Link annuncio (Immobiliare.it, Idealista...)';

  @override
  String get openListing => 'Apri annuncio';

  @override
  String get roomsLabel => 'Locali';

  @override
  String get floorLabel => 'Piano';

  @override
  String get elevatorLabel => 'Ascensore';

  @override
  String get commuteLabel => 'Tragitto (min)';

  @override
  String get locationRatingLabel => 'Sensazione zona';

  @override
  String get notesLabel => 'Note';

  @override
  String get costBreakdownTitle => 'Calcolo costo reale';

  @override
  String get advertisedRentLabel => 'Affitto annuncio';

  @override
  String get communityFeesLabel => 'Spese condominiali';

  @override
  String get utilitiesLabel => 'Utenze stimate';

  @override
  String get depositMonthsLabel => 'Cauzione (mesi)';

  @override
  String get agencyFeeLabel => 'Agenzia';

  @override
  String get otherInitialLabel => 'Altri costi ingresso';

  @override
  String get areaLabel => 'Superficie';

  @override
  String get realMonthlyLabel => 'Costo mensile reale';

  @override
  String get moveInCashLabel => 'Liquidità ingresso';

  @override
  String get pricePerAreaLabel => 'Prezzo /';

  @override
  String get checklistTitle => 'Checklist tattile';

  @override
  String get ratingGood => 'Buono';

  @override
  String get ratingFair => 'Medio';

  @override
  String get ratingPoor => 'Scarso';

  @override
  String get ratingUnknown => '—';

  @override
  String get checkWaterPressure => 'Pressione acqua';

  @override
  String get checkWindowsGlazing => 'Infissi e vetri';

  @override
  String get checkDampness => 'No umidità / muffa';

  @override
  String get checkHeatingAc => 'Riscaldamento / A/C';

  @override
  String get checkElectricalPanel => 'Quadro elettrico';

  @override
  String get checkBoilerAppliances => 'Caldaia ed elettrod.';

  @override
  String get checkElevatorAccess => 'Stabile e scale';

  @override
  String get checkNaturalLight => 'Luce naturale';

  @override
  String get checkMobileSignal => 'Segnale mobile';

  @override
  String get checkNeighborhoodVibe => 'Atmosfera strada';

  @override
  String get compareTitle => 'Confronto radar';

  @override
  String get compareEmpty =>
      'Aggiungi almeno 2 case per confrontarle sul grafico radar.';

  @override
  String get selectUpToThree => 'Seleziona fino a 3 case';

  @override
  String get prioritiesTitle => 'Le tue priorità';

  @override
  String get prioritiesSubtitle =>
      'Regola gli slider per aggiornare la classifica';

  @override
  String get comparisonTableTitle => 'Confronto diretto';

  @override
  String get winnerBadge => 'TOP';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get languageSystem => 'Di sistema';

  @override
  String get themeLabel => 'Aspetto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Carta chiara';

  @override
  String get themeDark => 'Carbonio scuro';

  @override
  String get currencyLabel => 'Valuta';

  @override
  String get areaUnitLabel => 'Unità superficie';

  @override
  String get monthlyBudgetLabel => 'Budget mensile target';

  @override
  String get micCalibrationLabel => 'Calibrazione microfono';

  @override
  String get privacyBadgeTitle => '100 % Offline · Zero account';

  @override
  String get privacyBadgeSubtitle =>
      'Visite, misure audio, calcoli solari e foto restano esclusivamente sul tuo telefono.';

  @override
  String get perMonthShort => '/mese';
}
