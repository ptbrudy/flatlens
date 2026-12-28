// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'FlatLens';

  @override
  String get tabVisits => 'Visitas';

  @override
  String get tabCompare => 'Comparar';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get newVisit => 'Nueva visita';

  @override
  String get searchHint => 'Buscar pisos o barrios...';

  @override
  String get sortScore => 'Puntuación';

  @override
  String get sortCost => 'Coste real';

  @override
  String get sortRecent => 'Recientes';

  @override
  String get emptyTitle => 'Inspecciona cada piso con precisión';

  @override
  String get emptySubtitle =>
      'Controla horas de sol, ruido real, coste mensual y fotos para la fianza — 100 % offline y sin cuentas.';

  @override
  String get startFirstVisit => 'Empezar primera visita';

  @override
  String get loadSampleFlats => 'Cargar 3 pisos de ejemplo';

  @override
  String get deleteVisit => 'Eliminar visita';

  @override
  String get deleteVisitConfirm =>
      '¿Eliminar este piso y todas sus fotos locales?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get done => 'Listo';

  @override
  String get edit => 'Editar';

  @override
  String get shareExport => 'Compartir y exportar';

  @override
  String get exportPdfTitle => 'Informe de visita (PDF)';

  @override
  String get exportPdfSubtitle =>
      'Resumen completo con nota, sol, ruido, costes y fotos';

  @override
  String get exportDepositTitle => 'Acta de fianza (PDF)';

  @override
  String get exportDepositSubtitle =>
      'Fotos de defectos y contadores con fecha y hora';

  @override
  String get exportPackageTitle => 'Compartir paquete .flatlens';

  @override
  String get exportPackageSubtitle =>
      'Envía datos y fotos offline a tu pareja o compañero';

  @override
  String get importPackageTitle => 'Importar paquete .flatlens';

  @override
  String get importPackageSubtitle =>
      'Añade un piso compartido desde otro móvil';

  @override
  String get packageImported => 'Piso importado en tus visitas';

  @override
  String get importError => 'No se pudo importar este archivo';

  @override
  String get noDefectsForHandover =>
      'Aún no hay fotos de defectos ni contadores.';

  @override
  String get scoreLabel => 'NOTA';

  @override
  String get axisLight => 'Luz';

  @override
  String get axisSilence => 'Silencio';

  @override
  String get axisCost => 'Coste';

  @override
  String get axisCondition => 'Estado';

  @override
  String get axisLocation => 'Zona';

  @override
  String get instrumentSolar => 'Visor solar';

  @override
  String get instrumentNoise => 'Sonómetro';

  @override
  String get instrumentPhotos => 'Fotos';

  @override
  String get instrumentCost => 'Coste real';

  @override
  String get instrumentChecklist => 'Checklist';

  @override
  String get notMeasured => 'Tocar para medir';

  @override
  String get summerSun => 'Verano';

  @override
  String get winterSun => 'Invierno';

  @override
  String get todaySun => 'Hoy';

  @override
  String get solarVisorTitle => 'Visor solar';

  @override
  String get solarHint => 'Apunta hacia la ventana o gira el dial con el dedo';

  @override
  String get followCompass => 'Brújula viva';

  @override
  String get manualDial => 'Dial manual';

  @override
  String get magneticWarning =>
      'Interferencia magnética detectada en interiores — gira el dial manualmente para mayor precisión.';

  @override
  String get obstructionLabel => 'Vista exterior';

  @override
  String get obstructionOpen => 'Despejado';

  @override
  String get obstructionStreet => 'Calle';

  @override
  String get obstructionCourtyard => 'Patio';

  @override
  String get locationLatLabel => 'Latitud / Ciudad';

  @override
  String get useGps => 'Usar GPS';

  @override
  String get gpsUnavailable => 'Ubicación no disponible — elige una ciudad.';

  @override
  String get southHemisphereBadge => 'Hemisferio sur (Norte = más sol)';

  @override
  String get northHemisphereBadge => 'Hemisferio norte (Sur = más sol)';

  @override
  String get sunProfileMorning => 'Sol de mañana';

  @override
  String get sunProfileAfternoon => 'Sol de tarde';

  @override
  String get sunProfileAllDay => 'Sol todo el día';

  @override
  String get sunProfileLow => 'Poco sol directo';

  @override
  String get saveSolar => 'Guardar orientación';

  @override
  String get noiseMeterTitle => 'Medidor de silencio';

  @override
  String get noiseDisclaimer =>
      'Medición orientativa para comparar entre tus visitas. No sustituye a un sonómetro legal homologado.';

  @override
  String get windowClosed => 'Ventana cerrada';

  @override
  String get windowOpen => 'Ventana abierta';

  @override
  String get measure10s => 'Medir 10 s';

  @override
  String get stopMeasure => 'Parar';

  @override
  String get measuring => 'Midiendo...';

  @override
  String get avgLabel => 'MEDIA';

  @override
  String get peakLabel => 'PICO';

  @override
  String get insulationLabel => 'Aislamiento ventana';

  @override
  String get manualDbOverride => 'Ajuste manual dB';

  @override
  String get micPermissionDenied =>
      'Permiso de micrófono denegado. Usa el control manual o actívalo en ajustes.';

  @override
  String get noiseQuiet => 'Muy tranquilo';

  @override
  String get noiseModerate => 'Moderado';

  @override
  String get noiseBusy => 'Calle con tráfico';

  @override
  String get noiseLoud => 'Ruidoso';

  @override
  String get saveNoise => 'Guardar mediciones';

  @override
  String get photosTitle => 'Fotos etiquetadas';

  @override
  String get takePhoto => 'Cámara';

  @override
  String get pickGallery => 'Galería';

  @override
  String get filterAll => 'Todas';

  @override
  String get tagLiving => 'Salón';

  @override
  String get tagKitchen => 'Cocina';

  @override
  String get tagBath => 'Baño';

  @override
  String get tagBedroom => 'Dormitorio';

  @override
  String get tagDefect => 'Defecto';

  @override
  String get tagUtility => 'Contador';

  @override
  String get tagView => 'Vistas';

  @override
  String get photoNoteHint =>
      'Añade una nota (ej. humedad en esquina, golpe)...';

  @override
  String get noPhotosYet => 'Haz fotos etiquetadas al vuelo durante la visita.';

  @override
  String get defectsShort => 'defectos';

  @override
  String get flatDetailsTitle => 'Datos del piso';

  @override
  String get flatTitleLabel => 'Nombre';

  @override
  String get flatTitleHint => 'ej. Ático luminoso en Chamberí';

  @override
  String get addressLabel => 'Dirección';

  @override
  String get neighborhoodLabel => 'Barrio';

  @override
  String get listingUrlLabel => 'Enlace anuncio (Idealista, Fotocasa...)';

  @override
  String get openListing => 'Abrir anuncio';

  @override
  String get roomsLabel => 'Habs.';

  @override
  String get floorLabel => 'Planta';

  @override
  String get elevatorLabel => 'Ascensor';

  @override
  String get commuteLabel => 'Trayecto (min)';

  @override
  String get locationRatingLabel => 'Sensación del barrio';

  @override
  String get notesLabel => 'Notas';

  @override
  String get costBreakdownTitle => 'Calculadora coste real';

  @override
  String get advertisedRentLabel => 'Alquiler anuncio';

  @override
  String get communityFeesLabel => 'Comunidad / gastos';

  @override
  String get utilitiesLabel => 'Suministros est.';

  @override
  String get depositMonthsLabel => 'Fianza (meses)';

  @override
  String get agencyFeeLabel => 'Agencia / garantía';

  @override
  String get otherInitialLabel => 'Otros gastos entrada';

  @override
  String get areaLabel => 'Superficie';

  @override
  String get realMonthlyLabel => 'Coste mensual real';

  @override
  String get moveInCashLabel => 'Dinero para entrar';

  @override
  String get pricePerAreaLabel => 'Precio /';

  @override
  String get checklistTitle => 'Checklist táctil';

  @override
  String get ratingGood => 'Bien';

  @override
  String get ratingFair => 'Regular';

  @override
  String get ratingPoor => 'Mal';

  @override
  String get ratingUnknown => '—';

  @override
  String get checkWaterPressure => 'Presión agua';

  @override
  String get checkWindowsGlazing => 'Ventanas y cierre';

  @override
  String get checkDampness => 'Sin humedades';

  @override
  String get checkHeatingAc => 'Calefacción / A/C';

  @override
  String get checkElectricalPanel => 'Cuadro eléctrico';

  @override
  String get checkBoilerAppliances => 'Caldera y electrod.';

  @override
  String get checkElevatorAccess => 'Portal y escalera';

  @override
  String get checkNaturalLight => 'Luz natural';

  @override
  String get checkMobileSignal => 'Cobertura móvil';

  @override
  String get checkNeighborhoodVibe => 'Ambiente calle';

  @override
  String get compareTitle => 'Comparador radar';

  @override
  String get compareEmpty =>
      'Añade al menos 2 pisos para compararlos en el gráfico radar.';

  @override
  String get selectUpToThree => 'Elige hasta 3 pisos';

  @override
  String get prioritiesTitle => 'Tus prioridades';

  @override
  String get prioritiesSubtitle =>
      'Mueve los deslizadores para recalcular el ranking en vivo';

  @override
  String get comparisonTableTitle => 'Comparativa directa';

  @override
  String get winnerBadge => 'MEJOR';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystem => 'Del sistema';

  @override
  String get themeLabel => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Papel claro';

  @override
  String get themeDark => 'Carbón oscuro';

  @override
  String get currencyLabel => 'Moneda';

  @override
  String get areaUnitLabel => 'Unidad superficie';

  @override
  String get monthlyBudgetLabel => 'Presupuesto mensual';

  @override
  String get micCalibrationLabel => 'Calibración micrófono';

  @override
  String get privacyBadgeTitle => '100 % Offline · Sin cuentas';

  @override
  String get privacyBadgeSubtitle =>
      'Todas tus visitas, mediciones de ruido, cálculos solares y fotos se quedan solo en tu móvil.';

  @override
  String get perMonthShort => '/mes';
}
