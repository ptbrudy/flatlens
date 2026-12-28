// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'FlatLens';

  @override
  String get tabVisits => 'Visites';

  @override
  String get tabCompare => 'Comparer';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get newVisit => 'Nouvelle visite';

  @override
  String get searchHint => 'Rechercher un bien ou quartier...';

  @override
  String get sortScore => 'Note';

  @override
  String get sortCost => 'Coût réel';

  @override
  String get sortRecent => 'Récents';

  @override
  String get emptyTitle => 'Inspectez chaque logement avec précision';

  @override
  String get emptySubtitle =>
      'Ensoleillement, bruit réel, coût charges comprises et photos d\'état des lieux — 100 % hors ligne.';

  @override
  String get startFirstVisit => 'Commencer une visite';

  @override
  String get loadSampleFlats => 'Charger 3 exemples';

  @override
  String get deleteVisit => 'Supprimer la visite';

  @override
  String get deleteVisitConfirm =>
      'Supprimer ce logement et toutes ses photos locales ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get done => 'Terminé';

  @override
  String get edit => 'Modifier';

  @override
  String get shareExport => 'Partager et exporter';

  @override
  String get exportPdfTitle => 'Rapport de visite (PDF)';

  @override
  String get exportPdfSubtitle =>
      'Synthèse complète : notes, soleil, bruit, coûts et photos';

  @override
  String get exportDepositTitle => 'Preuve caution / état des lieux (PDF)';

  @override
  String get exportDepositSubtitle =>
      'Photos de défauts et compteurs horodatées';

  @override
  String get exportPackageTitle => 'Partager paquet .flatlens';

  @override
  String get exportPackageSubtitle =>
      'Envoyer données et photos hors ligne à votre partenaire';

  @override
  String get importPackageTitle => 'Importer paquet .flatlens';

  @override
  String get importPackageSubtitle =>
      'Ajouter un logement partagé depuis un autre mobile';

  @override
  String get packageImported => 'Logement importé dans vos visites';

  @override
  String get importError => 'Impossible d\'importer ce fichier';

  @override
  String get noDefectsForHandover =>
      'Aucune photo de défaut ou compteur pour le moment.';

  @override
  String get scoreLabel => 'NOTE';

  @override
  String get axisLight => 'Lumière';

  @override
  String get axisSilence => 'Calme';

  @override
  String get axisCost => 'Coût';

  @override
  String get axisCondition => 'État';

  @override
  String get axisLocation => 'Quartier';

  @override
  String get instrumentSolar => 'Viseur solaire';

  @override
  String get instrumentNoise => 'Sonomètre';

  @override
  String get instrumentPhotos => 'Photos';

  @override
  String get instrumentCost => 'Coût réel';

  @override
  String get instrumentChecklist => 'Checklist';

  @override
  String get notMeasured => 'Toucher pour mesurer';

  @override
  String get summerSun => 'Été';

  @override
  String get winterSun => 'Hiver';

  @override
  String get todaySun => 'Aujourd\'hui';

  @override
  String get solarVisorTitle => 'Viseur solaire';

  @override
  String get solarHint => 'Visez la fenêtre ou tournez le cadran manuellement';

  @override
  String get followCompass => 'Boussole active';

  @override
  String get manualDial => 'Cadran manuel';

  @override
  String get magneticWarning =>
      'Interférence magnétique détectée — tournez le cadran manuellement.';

  @override
  String get obstructionLabel => 'Dégagement';

  @override
  String get obstructionOpen => 'Dégagé';

  @override
  String get obstructionStreet => 'Rue';

  @override
  String get obstructionCourtyard => 'Cour';

  @override
  String get locationLatLabel => 'Latitude / Ville';

  @override
  String get useGps => 'Utiliser GPS';

  @override
  String get gpsUnavailable => 'Position indisponible — choisissez une ville.';

  @override
  String get southHemisphereBadge => 'Hémisphère sud (Nord = plus ensoleillé)';

  @override
  String get northHemisphereBadge => 'Hémisphère nord (Sud = plus ensoleillé)';

  @override
  String get sunProfileMorning => 'Soleil du matin';

  @override
  String get sunProfileAfternoon => 'Soleil d\'après-midi';

  @override
  String get sunProfileAllDay => 'Soleil toute la journée';

  @override
  String get sunProfileLow => 'Faible ensoleillement direct';

  @override
  String get saveSolar => 'Enregistrer l\'orientation';

  @override
  String get noiseMeterTitle => 'Mesure du calme';

  @override
  String get noiseDisclaimer =>
      'Mesure relative pour comparer vos visites. Ne remplace pas un sonomètre homologué.';

  @override
  String get windowClosed => 'Fenêtre fermée';

  @override
  String get windowOpen => 'Fenêtre ouverte';

  @override
  String get measure10s => 'Mesurer 10 s';

  @override
  String get stopMeasure => 'Arrêter';

  @override
  String get measuring => 'Mesure en cours...';

  @override
  String get avgLabel => 'MOY.';

  @override
  String get peakLabel => 'PIC';

  @override
  String get insulationLabel => 'Isolation fenêtre';

  @override
  String get manualDbOverride => 'Réglage manuel dB';

  @override
  String get micPermissionDenied =>
      'Micro refusé. Utilisez le curseur manuel ou autorisez-le dans les réglages.';

  @override
  String get noiseQuiet => 'Très calme';

  @override
  String get noiseModerate => 'Modéré';

  @override
  String get noiseBusy => 'Rue animée';

  @override
  String get noiseLoud => 'Bruyant';

  @override
  String get saveNoise => 'Enregistrer les mesures';

  @override
  String get photosTitle => 'Photos étiquetées';

  @override
  String get takePhoto => 'Caméra';

  @override
  String get pickGallery => 'Galerie';

  @override
  String get filterAll => 'Toutes';

  @override
  String get tagLiving => 'Salon';

  @override
  String get tagKitchen => 'Cuisine';

  @override
  String get tagBath => 'SDB';

  @override
  String get tagBedroom => 'Chambre';

  @override
  String get tagDefect => 'Défaut';

  @override
  String get tagUtility => 'Compteur';

  @override
  String get tagView => 'Vue';

  @override
  String get photoNoteHint =>
      'Ajouter une note (ex. trace d\'humidité, fissure)...';

  @override
  String get noPhotosYet =>
      'Prenez des photos classées rapidement pendant la visite.';

  @override
  String get defectsShort => 'défauts';

  @override
  String get flatDetailsTitle => 'Détails du bien';

  @override
  String get flatTitleLabel => 'Titre';

  @override
  String get flatTitleHint => 'ex. T2 lumineux Bastille';

  @override
  String get addressLabel => 'Adresse';

  @override
  String get neighborhoodLabel => 'Quartier';

  @override
  String get listingUrlLabel => 'Lien annonce (SeLoger, Leboncoin...)';

  @override
  String get openListing => 'Ouvrir l\'annonce';

  @override
  String get roomsLabel => 'Pièces';

  @override
  String get floorLabel => 'Étage';

  @override
  String get elevatorLabel => 'Ascenseur';

  @override
  String get commuteLabel => 'Trajet (min)';

  @override
  String get locationRatingLabel => 'Ambiance quartier';

  @override
  String get notesLabel => 'Notes';

  @override
  String get costBreakdownTitle => 'Calcul coût réel';

  @override
  String get advertisedRentLabel => 'Loyer affiché';

  @override
  String get communityFeesLabel => 'Charges';

  @override
  String get utilitiesLabel => 'Énergie / eau est.';

  @override
  String get depositMonthsLabel => 'Dépôt (mois)';

  @override
  String get agencyFeeLabel => 'Honoraires agence';

  @override
  String get otherInitialLabel => 'Autres frais d\'entrée';

  @override
  String get areaLabel => 'Surface';

  @override
  String get realMonthlyLabel => 'Coût mensuel réel';

  @override
  String get moveInCashLabel => 'Budget d\'entrée';

  @override
  String get pricePerAreaLabel => 'Prix /';

  @override
  String get checklistTitle => 'Checklist tactile';

  @override
  String get ratingGood => 'Bon';

  @override
  String get ratingFair => 'Moyen';

  @override
  String get ratingPoor => 'Mauvais';

  @override
  String get ratingUnknown => '—';

  @override
  String get checkWaterPressure => 'Pression d\'eau';

  @override
  String get checkWindowsGlazing => 'Fenêtres & vitrage';

  @override
  String get checkDampness => 'Sans humidité';

  @override
  String get checkHeatingAc => 'Chauffage / Clim';

  @override
  String get checkElectricalPanel => 'Tableau électrique';

  @override
  String get checkBoilerAppliances => 'Chaudière / équip.';

  @override
  String get checkElevatorAccess => 'Immeuble & accès';

  @override
  String get checkNaturalLight => 'Lumière naturelle';

  @override
  String get checkMobileSignal => 'Réseau mobile';

  @override
  String get checkNeighborhoodVibe => 'Vie de rue';

  @override
  String get compareTitle => 'Comparateur radar';

  @override
  String get compareEmpty =>
      'Ajoutez au moins 2 logements pour les comparer sur le radar.';

  @override
  String get selectUpToThree => 'Choisissez jusqu\'à 3 biens';

  @override
  String get prioritiesTitle => 'Vos priorités';

  @override
  String get prioritiesSubtitle =>
      'Ajustez les curseurs pour recalculer le classement';

  @override
  String get comparisonTableTitle => 'Comparaison directe';

  @override
  String get winnerBadge => 'TOP';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageSystem => 'Par défaut';

  @override
  String get themeLabel => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Papier clair';

  @override
  String get themeDark => 'Carbone sombre';

  @override
  String get currencyLabel => 'Devise';

  @override
  String get areaUnitLabel => 'Unité surface';

  @override
  String get monthlyBudgetLabel => 'Budget mensuel cible';

  @override
  String get micCalibrationLabel => 'Calibration micro';

  @override
  String get privacyBadgeTitle => '100 % Hors ligne · Sans compte';

  @override
  String get privacyBadgeSubtitle =>
      'Toutes vos visites, mesures sonores, calculs solaires et photos restent sur votre téléphone.';

  @override
  String get perMonthShort => '/mois';
}
