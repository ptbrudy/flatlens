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
  String get scoreLabel => 'Voto';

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
  String get solarHint =>
      'Punta il telefono verso la finestra o ruota il quadrante';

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
  String get peakLabel => 'Picco';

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
  String get checklistTitle => 'Checklist';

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
  String get compareTitle => 'Confronta case';

  @override
  String get compareEmpty =>
      'Aggiungi almeno 2 case per confrontarle sul grafico radar.';

  @override
  String get selectUpToThree => 'Seleziona fino a 3 case';

  @override
  String get prioritiesTitle => 'Le tue priorità';

  @override
  String get prioritiesSubtitle => 'Sposta un cursore e la classifica cambia';

  @override
  String get comparisonTableTitle => 'Confronto diretto';

  @override
  String get winnerBadge => 'Migliore';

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
  String get themeLight => 'Carta da lucido';

  @override
  String get themeDark => 'Cianotipia';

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

  @override
  String get statusToVisit => 'Da visitare';

  @override
  String get statusVisited => 'Visitato';

  @override
  String get statusApplied => 'Richiesto';

  @override
  String get statusDiscarded => 'Scartato';

  @override
  String get statusLabel => 'Stato';

  @override
  String get filterFavorites => 'Preferiti';

  @override
  String get favoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get favoriteRemove => 'Rimuovi dai preferiti';

  @override
  String get noResults =>
      'Nessuna casa corrisponde. Togli la ricerca o i filtri.';

  @override
  String get clearFilters => 'Togli i filtri';

  @override
  String get appointmentTitle => 'Appuntamento';

  @override
  String get appointmentAdd => 'Imposta data e ora';

  @override
  String get appointmentRemove => 'Rimuovi appuntamento';

  @override
  String get nextVisitTitle => 'Prossima visita';

  @override
  String get reminderLabel => 'Promemoria';

  @override
  String get reminderNone => 'Nessuno';

  @override
  String get reminder30 => '30 min prima';

  @override
  String get reminder60 => '1 ora prima';

  @override
  String get reminder120 => '2 ore prima';

  @override
  String get reminderDay => '1 giorno prima';

  @override
  String get reminderPast =>
      'L’ora di questo promemoria è già passata: non riceverai avvisi.';

  @override
  String get notificationsDenied =>
      'Le notifiche sono disattivate. Attivale nelle impostazioni del telefono.';

  @override
  String notificationBody(String time) {
    return 'La tua visita inizia alle $time.';
  }

  @override
  String get sectionSummary => 'Riepilogo';

  @override
  String get sectionMeasure => 'Misura';

  @override
  String get sectionCosts => 'Costi';

  @override
  String get sectionNotes => 'Note';

  @override
  String get guidedStart => 'Inizia visita guidata';

  @override
  String get guidedTitle => 'Visita guidata';

  @override
  String guidedStep(String current, String total) {
    return 'Passo $current di $total';
  }

  @override
  String get guidedNext => 'Avanti';

  @override
  String get guidedBack => 'Indietro';

  @override
  String get guidedFinish => 'Termina visita';

  @override
  String get guidedDone => 'Visita terminata e segnata come visitata';

  @override
  String get guidedArrival => 'La strada e il palazzo';

  @override
  String get guidedArrivalHint =>
      'Guardati intorno prima di entrare. Com’è tornare qui di notte?';

  @override
  String get guidedCondition => 'Stato della casa';

  @override
  String get guidedConditionHint =>
      'Apri i rubinetti, muovi le tapparelle, guarda dietro i mobili.';

  @override
  String get guidedLight => 'Sole dalle finestre';

  @override
  String get guidedLightHint =>
      'Mettiti a ogni finestra principale e punta il telefono verso l’esterno.';

  @override
  String get guidedNoise => 'Rumore';

  @override
  String get guidedNoiseHint =>
      'Chiedi dieci secondi di silenzio: una volta a finestra chiusa, una aperta.';

  @override
  String get guidedPhotos => 'Foto';

  @override
  String get guidedPhotosHint =>
      'Fotografa ogni stanza, ogni difetto e ogni contatore.';

  @override
  String get guidedQuestionsHint =>
      'Chiedi adesso. Dopo, per messaggio, è più difficile avere risposte.';

  @override
  String get guidedVerdict => 'Prima impressione';

  @override
  String get guidedVerdictHint => 'Scrivila prima di vedere la prossima.';

  @override
  String get questionsTitle => 'Domande per il proprietario';

  @override
  String get questionAdd => 'Aggiungi domanda';

  @override
  String get questionAnswerHint => 'Risposta';

  @override
  String get questionRemove => 'Rimuovi domanda';

  @override
  String get qIncluded => 'Quali spese sono incluse nell’affitto?';

  @override
  String get qDeposit =>
      'A quanto ammonta la cauzione e quando viene restituita?';

  @override
  String get qDuration =>
      'Quanto dura il contratto e come posso recedere prima?';

  @override
  String get qPriceUpdate => 'Come viene aggiornato l’affitto ogni anno?';

  @override
  String get qRegistration => 'Posso prendere la residenza qui?';

  @override
  String get qRepairs => 'Chi paga le riparazioni e in quanto tempo si fanno?';

  @override
  String get qNeighbors => 'Come sono i vicini?';

  @override
  String get qWhyFree => 'Perché gli ultimi inquilini sono andati via?';

  @override
  String get qPets => 'Sono ammessi animali?';

  @override
  String get qMoveIn => 'Quando potrei entrare?';

  @override
  String get prosTitle => 'Cosa mi piace';

  @override
  String get consTitle => 'Cosa mi frena';

  @override
  String get addItemHint => 'Scrivi e aggiungi';

  @override
  String get addLabel => 'Aggiungi';

  @override
  String get removeLabel => 'Rimuovi';

  @override
  String get checklistEdit => 'Modifica checklist';

  @override
  String get checklistEditHint =>
      'Scegli cosa controllare in ogni casa. I punti nascosti non contano nel voto.';

  @override
  String get checklistAddHint => 'Nuovo punto da controllare';

  @override
  String get windowAdd => 'Aggiungi finestra';

  @override
  String get windowRemove => 'Rimuovi questa finestra';

  @override
  String get windowName => 'Nome della finestra';

  @override
  String windowDefaultName(String number) {
    return 'Finestra $number';
  }

  @override
  String get homeSun => 'Sole diretto in casa';

  @override
  String get sunNone => 'Nessun sole diretto';

  @override
  String get clockNote =>
      'Ora locale, ora legale inclusa. Gli edifici vicini sono una stima.';

  @override
  String get slotLabel => 'Fascia oraria';

  @override
  String get slotMorning => 'Mattina';

  @override
  String get slotAfternoon => 'Pomeriggio';

  @override
  String get slotEvening => 'Sera';

  @override
  String get slotNight => 'Notte';

  @override
  String get slotWorstNote => 'Per il voto conta la fascia più rumorosa.';

  @override
  String get clearReading => 'Elimina questa misura';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupExport => 'Crea backup';

  @override
  String get backupExportHint =>
      'Un file con tutte le case, foto e impostazioni. Conservalo fuori da questo telefono.';

  @override
  String get backupRestore => 'Ripristina backup';

  @override
  String get backupRestoreHint => 'Scegli un file .flatlensbackup';

  @override
  String backupConfirm(String count) {
    return 'Il backup contiene $count case. «Aggiungi» conserva ciò che hai. «Sostituisci» lo elimina prima.';
  }

  @override
  String get backupReplace => 'Sostituisci';

  @override
  String get backupRestored => 'Backup ripristinato';

  @override
  String get storageError =>
      'Salvataggio non riuscito. Libera spazio sul telefono e riprova.';

  @override
  String get loadError =>
      'Impossibile aprire le tue case. Chiudi e riapri l’app prima di aggiungere altro.';

  @override
  String get exportError => 'Impossibile creare il file. Riprova.';

  @override
  String get photoError =>
      'Impossibile aggiungere la foto. Controlla i permessi.';

  @override
  String get photoMissing => 'File della foto non disponibile';

  @override
  String get photoDeleteConfirm => 'Eliminare questa foto?';

  @override
  String get provisionalScore => 'Voto provvisorio';

  @override
  String measuredCount(String count) {
    return '$count aspetti su 5 misurati';
  }

  @override
  String get noScoreYet => 'Ancora nessuna misura';

  @override
  String get setAsCover => 'Usa come copertina';

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'E';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'O';

  @override
  String get yearlyCost => 'Costo del primo anno';

  @override
  String overBudget(String amount) {
    return '$amount oltre il budget';
  }

  @override
  String underBudget(String amount) {
    return '$amount sotto il budget';
  }

  @override
  String get compareLimit => 'Il massimo è tre. Togline una prima.';
}
