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
  String get scoreLabel => 'Nota';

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
  String get solarHint =>
      'Apunta el móvil hacia la ventana o gira el dial con el dedo';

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
  String get peakLabel => 'Pico';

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
  String get checklistTitle => 'Checklist';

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
  String get compareTitle => 'Comparar pisos';

  @override
  String get compareEmpty =>
      'Añade al menos 2 pisos para compararlos en el gráfico radar.';

  @override
  String get selectUpToThree => 'Elige hasta 3 pisos';

  @override
  String get prioritiesTitle => 'Tus prioridades';

  @override
  String get prioritiesSubtitle => 'Mueve un control y la clasificación cambia';

  @override
  String get comparisonTableTitle => 'Comparativa directa';

  @override
  String get winnerBadge => 'Mejor';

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
  String get themeLight => 'Papel vegetal';

  @override
  String get themeDark => 'Cianotipo';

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

  @override
  String get statusToVisit => 'Por visitar';

  @override
  String get statusVisited => 'Visitado';

  @override
  String get statusApplied => 'Solicitado';

  @override
  String get statusDiscarded => 'Descartado';

  @override
  String get statusLabel => 'Estado';

  @override
  String get filterFavorites => 'Favoritos';

  @override
  String get favoriteAdd => 'Añadir a favoritos';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String get noResults =>
      'Ningún piso coincide. Quita la búsqueda o los filtros.';

  @override
  String get clearFilters => 'Quitar filtros';

  @override
  String get appointmentTitle => 'Cita';

  @override
  String get appointmentAdd => 'Poner fecha y hora';

  @override
  String get appointmentRemove => 'Quitar cita';

  @override
  String get nextVisitTitle => 'Próxima visita';

  @override
  String get reminderLabel => 'Aviso';

  @override
  String get reminderNone => 'Sin aviso';

  @override
  String get reminder30 => '30 min antes';

  @override
  String get reminder60 => '1 hora antes';

  @override
  String get reminder120 => '2 horas antes';

  @override
  String get reminderDay => '1 día antes';

  @override
  String get reminderPast =>
      'La hora de ese aviso ya ha pasado, así que no te llegará.';

  @override
  String get notificationsDenied =>
      'Las notificaciones están desactivadas. Actívalas en los ajustes del móvil para recibir avisos.';

  @override
  String notificationBody(String time) {
    return 'Tu visita empieza a las $time.';
  }

  @override
  String get sectionSummary => 'Resumen';

  @override
  String get sectionMeasure => 'Medir';

  @override
  String get sectionCosts => 'Costes';

  @override
  String get sectionNotes => 'Notas';

  @override
  String get guidedStart => 'Empezar visita guiada';

  @override
  String get guidedTitle => 'Visita guiada';

  @override
  String guidedStep(String current, String total) {
    return 'Paso $current de $total';
  }

  @override
  String get guidedNext => 'Siguiente';

  @override
  String get guidedBack => 'Atrás';

  @override
  String get guidedFinish => 'Terminar visita';

  @override
  String get guidedDone => 'Visita terminada y marcada como visitada';

  @override
  String get guidedArrival => 'La calle y el portal';

  @override
  String get guidedArrivalHint =>
      'Mira alrededor antes de entrar. ¿Cómo sería volver aquí de noche?';

  @override
  String get guidedCondition => 'Estado del piso';

  @override
  String get guidedConditionHint =>
      'Abre grifos, mueve persianas, mira detrás de los muebles.';

  @override
  String get guidedLight => 'Sol por las ventanas';

  @override
  String get guidedLightHint =>
      'Ponte en cada ventana principal y apunta el móvil hacia fuera.';

  @override
  String get guidedNoise => 'Ruido';

  @override
  String get guidedNoiseHint =>
      'Pide silencio diez segundos: una vez con la ventana cerrada y otra abierta.';

  @override
  String get guidedPhotos => 'Fotos';

  @override
  String get guidedPhotosHint =>
      'Fotografía cada habitación, cada defecto y cada contador.';

  @override
  String get guidedQuestionsHint =>
      'Pregunta ahora. Después, por mensaje, cuesta más que respondan.';

  @override
  String get guidedVerdict => 'Primera impresión';

  @override
  String get guidedVerdictHint => 'Apúntalo antes de ver el siguiente.';

  @override
  String get questionsTitle => 'Preguntas para el casero';

  @override
  String get questionAdd => 'Añadir pregunta';

  @override
  String get questionAnswerHint => 'Respuesta';

  @override
  String get questionRemove => 'Quitar pregunta';

  @override
  String get qIncluded => '¿Qué gastos incluye el alquiler?';

  @override
  String get qDeposit => '¿Cuánto es la fianza y cuándo se devuelve?';

  @override
  String get qDuration => '¿Cuánto dura el contrato y cómo puedo irme antes?';

  @override
  String get qPriceUpdate => '¿Cómo se actualiza el alquiler cada año?';

  @override
  String get qRegistration => '¿Puedo empadronarme aquí?';

  @override
  String get qRepairs => '¿Quién paga las reparaciones y cuánto tardan?';

  @override
  String get qNeighbors => '¿Cómo son los vecinos?';

  @override
  String get qWhyFree => '¿Por qué se fueron los anteriores inquilinos?';

  @override
  String get qPets => '¿Se admiten mascotas?';

  @override
  String get qMoveIn => '¿Cuándo podría entrar?';

  @override
  String get prosTitle => 'Lo que me gusta';

  @override
  String get consTitle => 'Lo que me frena';

  @override
  String get addItemHint => 'Escribe y añade';

  @override
  String get addLabel => 'Añadir';

  @override
  String get removeLabel => 'Quitar';

  @override
  String get checklistEdit => 'Editar checklist';

  @override
  String get checklistEditHint =>
      'Elige qué revisar en cada piso. Los puntos ocultos no cuentan para la nota.';

  @override
  String get checklistAddHint => 'Nuevo punto a revisar';

  @override
  String get windowAdd => 'Añadir ventana';

  @override
  String get windowRemove => 'Quitar esta ventana';

  @override
  String get windowName => 'Nombre de la ventana';

  @override
  String windowDefaultName(String number) {
    return 'Ventana $number';
  }

  @override
  String get homeSun => 'Sol directo en casa';

  @override
  String get sunNone => 'Sin sol directo';

  @override
  String get clockNote =>
      'Hora de reloj local, con el cambio de verano incluido. Los edificios de enfrente son una estimación.';

  @override
  String get slotLabel => 'Franja horaria';

  @override
  String get slotMorning => 'Mañana';

  @override
  String get slotAfternoon => 'Mediodía';

  @override
  String get slotEvening => 'Tarde';

  @override
  String get slotNight => 'Noche';

  @override
  String get slotWorstNote => 'Para la nota cuenta la franja más ruidosa.';

  @override
  String get clearReading => 'Borrar esta medición';

  @override
  String get backupTitle => 'Copia de seguridad';

  @override
  String get backupExport => 'Crear copia';

  @override
  String get backupExportHint =>
      'Un archivo con todos los pisos, fotos y ajustes. Guárdalo fuera de este móvil.';

  @override
  String get backupRestore => 'Restaurar copia';

  @override
  String get backupRestoreHint => 'Elige un archivo .flatlensbackup';

  @override
  String backupConfirm(String count) {
    return 'La copia tiene $count pisos. «Añadir» conserva lo que tienes ahora. «Reemplazar» lo borra antes.';
  }

  @override
  String get backupReplace => 'Reemplazar';

  @override
  String get backupRestored => 'Copia restaurada';

  @override
  String get storageError =>
      'No se ha podido guardar. Libera espacio en el móvil e inténtalo de nuevo.';

  @override
  String get loadError =>
      'No se han podido abrir tus pisos. Cierra la app y vuelve a abrirla antes de añadir nada.';

  @override
  String get exportError =>
      'No se ha podido crear el archivo. Inténtalo de nuevo.';

  @override
  String get photoError =>
      'No se ha podido añadir la foto. Revisa los permisos de cámara y fotos.';

  @override
  String get photoMissing => 'Archivo de foto no disponible';

  @override
  String get photoDeleteConfirm => '¿Eliminar esta foto?';

  @override
  String get provisionalScore => 'Nota provisional';

  @override
  String measuredCount(String count) {
    return '$count de 5 apartados medidos';
  }

  @override
  String get noScoreYet => 'Aún sin mediciones';

  @override
  String get setAsCover => 'Usar de portada';

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'E';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'O';

  @override
  String get yearlyCost => 'Coste del primer año';

  @override
  String overBudget(String amount) {
    return '$amount por encima del presupuesto';
  }

  @override
  String underBudget(String amount) {
    return '$amount por debajo del presupuesto';
  }

  @override
  String get compareLimit => 'El máximo son tres. Quita uno antes.';
}
