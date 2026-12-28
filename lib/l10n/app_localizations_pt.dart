// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'FlatLens';

  @override
  String get tabVisits => 'Visitas';

  @override
  String get tabCompare => 'Comparar';

  @override
  String get tabSettings => 'Definições';

  @override
  String get newVisit => 'Nova visita';

  @override
  String get searchHint => 'Procurar imóveis ou bairros...';

  @override
  String get sortScore => 'Nota';

  @override
  String get sortCost => 'Custo real';

  @override
  String get sortRecent => 'Recentes';

  @override
  String get emptyTitle => 'Inspecione cada imóvel com precisão';

  @override
  String get emptySubtitle =>
      'Horas de sol, ruído real, custo mensal e fotos para caução — 100 % offline, sem conta.';

  @override
  String get startFirstVisit => 'Iniciar primeira visita';

  @override
  String get loadSampleFlats => 'Carregar 3 imóveis de exemplo';

  @override
  String get deleteVisit => 'Eliminar visita';

  @override
  String get deleteVisitConfirm =>
      'Eliminar este imóvel e todas as fotos locais?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get done => 'Concluído';

  @override
  String get edit => 'Editar';

  @override
  String get shareExport => 'Partilhar e exportar';

  @override
  String get exportPdfTitle => 'Relatório de visita (PDF)';

  @override
  String get exportPdfSubtitle =>
      'Resumo completo com nota, sol, ruído, custos e fotos';

  @override
  String get exportDepositTitle => 'Registo de caução (PDF)';

  @override
  String get exportDepositSubtitle =>
      'Fotos de defeitos e contadores com data e hora';

  @override
  String get exportPackageTitle => 'Partilhar pacote .flatlens';

  @override
  String get exportPackageSubtitle =>
      'Enviar dados e fotos offline para o seu par ou colega';

  @override
  String get importPackageTitle => 'Importar pacote .flatlens';

  @override
  String get importPackageSubtitle =>
      'Adicionar um imóvel partilhado de outro telemóvel';

  @override
  String get packageImported => 'Imóvel importado para as suas visitas';

  @override
  String get importError => 'Não foi possível importar este ficheiro';

  @override
  String get noDefectsForHandover =>
      'Ainda não há fotos de defeitos ou contadores.';

  @override
  String get scoreLabel => 'NOTA';

  @override
  String get axisLight => 'Luz';

  @override
  String get axisSilence => 'Silêncio';

  @override
  String get axisCost => 'Custo';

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
  String get instrumentCost => 'Custo real';

  @override
  String get instrumentChecklist => 'Checklist';

  @override
  String get notMeasured => 'Tocar para medir';

  @override
  String get summerSun => 'Verão';

  @override
  String get winterSun => 'Inverno';

  @override
  String get todaySun => 'Hoje';

  @override
  String get solarVisorTitle => 'Visor solar';

  @override
  String get solarHint =>
      'Aponte para a janela ou rode o mostrador manualmente';

  @override
  String get followCompass => 'Bússola ativa';

  @override
  String get manualDial => 'Manual';

  @override
  String get magneticWarning =>
      'Interferência magnética detetada — rode o mostrador manualmente.';

  @override
  String get obstructionLabel => 'Vista exterior';

  @override
  String get obstructionOpen => 'Aberta';

  @override
  String get obstructionStreet => 'Rua';

  @override
  String get obstructionCourtyard => 'Pátio';

  @override
  String get locationLatLabel => 'Latitude / Cidade';

  @override
  String get useGps => 'Usar GPS';

  @override
  String get gpsUnavailable => 'Localização indisponível — escolha uma cidade.';

  @override
  String get southHemisphereBadge => 'Hemisfério sul (Norte = mais sol)';

  @override
  String get northHemisphereBadge => 'Hemisfério norte (Sul = mais sol)';

  @override
  String get sunProfileMorning => 'Sol da manhã';

  @override
  String get sunProfileAfternoon => 'Sol da tarde';

  @override
  String get sunProfileAllDay => 'Sol todo o dia';

  @override
  String get sunProfileLow => 'Pouco sol direto';

  @override
  String get saveSolar => 'Guardar orientação';

  @override
  String get noiseMeterTitle => 'Medidor de silêncio';

  @override
  String get noiseDisclaimer =>
      'Medição relativa para comparar visitas. Não substitui um sonómetro certificado.';

  @override
  String get windowClosed => 'Janela fechada';

  @override
  String get windowOpen => 'Janela aberta';

  @override
  String get measure10s => 'Medir 10 s';

  @override
  String get stopMeasure => 'Parar';

  @override
  String get measuring => 'A medir...';

  @override
  String get avgLabel => 'MÉDIA';

  @override
  String get peakLabel => 'PICO';

  @override
  String get insulationLabel => 'Isolamento janela';

  @override
  String get manualDbOverride => 'Ajuste manual dB';

  @override
  String get micPermissionDenied =>
      'Microfone negado. Use o controlo manual ou ative nas definições.';

  @override
  String get noiseQuiet => 'Muito calmo';

  @override
  String get noiseModerate => 'Moderado';

  @override
  String get noiseBusy => 'Rua movimentada';

  @override
  String get noiseLoud => 'Barulhento';

  @override
  String get saveNoise => 'Guardar medições';

  @override
  String get photosTitle => 'Fotos etiquetadas';

  @override
  String get takePhoto => 'Câmara';

  @override
  String get pickGallery => 'Galeria';

  @override
  String get filterAll => 'Todas';

  @override
  String get tagLiving => 'Sala';

  @override
  String get tagKitchen => 'Cozinha';

  @override
  String get tagBath => 'WC';

  @override
  String get tagBedroom => 'Quarto';

  @override
  String get tagDefect => 'Defeito';

  @override
  String get tagUtility => 'Contador';

  @override
  String get tagView => 'Vista';

  @override
  String get photoNoteHint =>
      'Adicione nota (ex. humidade, risco na parede)...';

  @override
  String get noPhotosYet =>
      'Tire fotos organizadas rapidamente durante a visita.';

  @override
  String get defectsShort => 'defeitos';

  @override
  String get flatDetailsTitle => 'Dados do imóvel';

  @override
  String get flatTitleLabel => 'Nome';

  @override
  String get flatTitleHint => 'ex. T2 luminoso no Chiado';

  @override
  String get addressLabel => 'Morada';

  @override
  String get neighborhoodLabel => 'Bairro';

  @override
  String get listingUrlLabel => 'Link do anúncio (Idealista, Imovirtual...)';

  @override
  String get openListing => 'Abrir anúncio';

  @override
  String get roomsLabel => 'Quartos';

  @override
  String get floorLabel => 'Andar';

  @override
  String get elevatorLabel => 'Elevador';

  @override
  String get commuteLabel => 'Trajeto (min)';

  @override
  String get locationRatingLabel => 'Ambiente do bairro';

  @override
  String get notesLabel => 'Notas';

  @override
  String get costBreakdownTitle => 'Custo mensal real';

  @override
  String get advertisedRentLabel => 'Renda anúncio';

  @override
  String get communityFeesLabel => 'Condomínio / taxas';

  @override
  String get utilitiesLabel => 'Despesas est.';

  @override
  String get depositMonthsLabel => 'Caução (meses)';

  @override
  String get agencyFeeLabel => 'Agência';

  @override
  String get otherInitialLabel => 'Outros custos iniciais';

  @override
  String get areaLabel => 'Área';

  @override
  String get realMonthlyLabel => 'Custo mensal real';

  @override
  String get moveInCashLabel => 'Total para entrar';

  @override
  String get pricePerAreaLabel => 'Preço /';

  @override
  String get checklistTitle => 'Checklist tátil';

  @override
  String get ratingGood => 'Bom';

  @override
  String get ratingFair => 'Razoável';

  @override
  String get ratingPoor => 'Mau';

  @override
  String get ratingUnknown => '—';

  @override
  String get checkWaterPressure => 'Pressão de água';

  @override
  String get checkWindowsGlazing => 'Janelas e vidros';

  @override
  String get checkDampness => 'Sem humidade';

  @override
  String get checkHeatingAc => 'Aquec. / A/C';

  @override
  String get checkElectricalPanel => 'Quadro elétrico';

  @override
  String get checkBoilerAppliances => 'Esquentador / equip.';

  @override
  String get checkElevatorAccess => 'Prédio e escadas';

  @override
  String get checkNaturalLight => 'Luz natural';

  @override
  String get checkMobileSignal => 'Rede móvel';

  @override
  String get checkNeighborhoodVibe => 'Ambiente da rua';

  @override
  String get compareTitle => 'Comparador radar';

  @override
  String get compareEmpty =>
      'Adicione pelo menos 2 imóveis para comparar no gráfico radar.';

  @override
  String get selectUpToThree => 'Escolha até 3 imóveis';

  @override
  String get prioritiesTitle => 'As suas prioridades';

  @override
  String get prioritiesSubtitle =>
      'Ajuste os controlos para recalcular o ranking';

  @override
  String get comparisonTableTitle => 'Comparação direta';

  @override
  String get winnerBadge => 'TOP';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystem => 'Predefinição';

  @override
  String get themeLabel => 'Aspeto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Papel claro';

  @override
  String get themeDark => 'Carbono escuro';

  @override
  String get currencyLabel => 'Moeda';

  @override
  String get areaUnitLabel => 'Unidade de área';

  @override
  String get monthlyBudgetLabel => 'Orçamento mensal alvo';

  @override
  String get micCalibrationLabel => 'Calibração microfone';

  @override
  String get privacyBadgeTitle => '100 % Offline · Sem conta';

  @override
  String get privacyBadgeSubtitle =>
      'Visitas, medições de ruído, cálculos solares e fotos ficam apenas no seu dispositivo.';

  @override
  String get perMonthShort => '/mês';
}
