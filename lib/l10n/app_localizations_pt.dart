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
  String get scoreLabel => 'Nota';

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
      'Aponte o telemóvel para a janela ou rode o mostrador';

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
  String get peakLabel => 'Pico';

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
  String get checklistTitle => 'Checklist';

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
  String get compareTitle => 'Comparar casas';

  @override
  String get compareEmpty =>
      'Adicione pelo menos 2 imóveis para comparar no gráfico radar.';

  @override
  String get selectUpToThree => 'Escolha até 3 imóveis';

  @override
  String get prioritiesTitle => 'As suas prioridades';

  @override
  String get prioritiesSubtitle => 'Mova um controlo e a classificação muda';

  @override
  String get comparisonTableTitle => 'Comparação direta';

  @override
  String get winnerBadge => 'Melhor';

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
  String get themeLight => 'Papel vegetal';

  @override
  String get themeDark => 'Cianotipo';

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

  @override
  String get statusToVisit => 'Por visitar';

  @override
  String get statusVisited => 'Visitado';

  @override
  String get statusApplied => 'Candidatado';

  @override
  String get statusDiscarded => 'Descartado';

  @override
  String get statusLabel => 'Estado';

  @override
  String get filterFavorites => 'Favoritos';

  @override
  String get favoriteAdd => 'Adicionar aos favoritos';

  @override
  String get favoriteRemove => 'Remover dos favoritos';

  @override
  String get noResults =>
      'Nenhuma casa corresponde. Limpe a pesquisa ou os filtros.';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get appointmentTitle => 'Marcação';

  @override
  String get appointmentAdd => 'Definir data e hora';

  @override
  String get appointmentRemove => 'Remover marcação';

  @override
  String get nextVisitTitle => 'Próxima visita';

  @override
  String get reminderLabel => 'Lembrete';

  @override
  String get reminderNone => 'Nenhum';

  @override
  String get reminder30 => '30 min antes';

  @override
  String get reminder60 => '1 hora antes';

  @override
  String get reminder120 => '2 horas antes';

  @override
  String get reminderDay => '1 dia antes';

  @override
  String get reminderPast =>
      'A hora desse lembrete já passou, por isso não será avisado.';

  @override
  String get notificationsDenied =>
      'As notificações estão desativadas. Ative-as nas definições do telemóvel.';

  @override
  String notificationBody(String time) {
    return 'A sua visita começa às $time.';
  }

  @override
  String get sectionSummary => 'Resumo';

  @override
  String get sectionMeasure => 'Medir';

  @override
  String get sectionCosts => 'Custos';

  @override
  String get sectionNotes => 'Notas';

  @override
  String get guidedStart => 'Iniciar visita guiada';

  @override
  String get guidedTitle => 'Visita guiada';

  @override
  String guidedStep(String current, String total) {
    return 'Passo $current de $total';
  }

  @override
  String get guidedNext => 'Seguinte';

  @override
  String get guidedBack => 'Voltar';

  @override
  String get guidedFinish => 'Terminar visita';

  @override
  String get guidedDone => 'Visita terminada e marcada como visitada';

  @override
  String get guidedArrival => 'A rua e o prédio';

  @override
  String get guidedArrivalHint =>
      'Olhe à volta antes de entrar. Como seria voltar aqui à noite?';

  @override
  String get guidedCondition => 'Estado da casa';

  @override
  String get guidedConditionHint =>
      'Abra torneiras, mexa nas persianas, veja atrás dos móveis.';

  @override
  String get guidedLight => 'Sol pelas janelas';

  @override
  String get guidedLightHint =>
      'Fique em cada janela principal e aponte o telemóvel para fora.';

  @override
  String get guidedNoise => 'Ruído';

  @override
  String get guidedNoiseHint =>
      'Peça dez segundos de silêncio: uma vez com a janela fechada e outra aberta.';

  @override
  String get guidedPhotos => 'Fotos';

  @override
  String get guidedPhotosHint =>
      'Fotografe cada divisão, cada defeito e cada contador.';

  @override
  String get guidedQuestionsHint =>
      'Pergunte agora. Depois, por mensagem, é mais difícil obter respostas.';

  @override
  String get guidedVerdict => 'Primeira impressão';

  @override
  String get guidedVerdictHint => 'Anote-a antes de ver a seguinte.';

  @override
  String get questionsTitle => 'Perguntas para o senhorio';

  @override
  String get questionAdd => 'Adicionar pergunta';

  @override
  String get questionAnswerHint => 'Resposta';

  @override
  String get questionRemove => 'Remover pergunta';

  @override
  String get qIncluded => 'Que despesas estão incluídas na renda?';

  @override
  String get qDeposit => 'Qual é o valor da caução e quando é devolvida?';

  @override
  String get qDuration => 'Quanto dura o contrato e como posso sair antes?';

  @override
  String get qPriceUpdate => 'Como é atualizada a renda todos os anos?';

  @override
  String get qRegistration => 'Posso registar a minha morada aqui?';

  @override
  String get qRepairs => 'Quem paga as reparações e quanto demoram?';

  @override
  String get qNeighbors => 'Como são os vizinhos?';

  @override
  String get qWhyFree => 'Porque saíram os últimos inquilinos?';

  @override
  String get qPets => 'São permitidos animais?';

  @override
  String get qMoveIn => 'Quando poderia entrar?';

  @override
  String get prosTitle => 'O que me agrada';

  @override
  String get consTitle => 'O que me trava';

  @override
  String get addItemHint => 'Escreva e adicione';

  @override
  String get addLabel => 'Adicionar';

  @override
  String get removeLabel => 'Remover';

  @override
  String get checklistEdit => 'Editar checklist';

  @override
  String get checklistEditHint =>
      'Escolha o que verificar em cada casa. Os pontos ocultos não contam para a nota.';

  @override
  String get checklistAddHint => 'Novo ponto a verificar';

  @override
  String get windowAdd => 'Adicionar janela';

  @override
  String get windowRemove => 'Remover esta janela';

  @override
  String get windowName => 'Nome da janela';

  @override
  String windowDefaultName(String number) {
    return 'Janela $number';
  }

  @override
  String get homeSun => 'Sol direto em casa';

  @override
  String get sunNone => 'Sem sol direto';

  @override
  String get clockNote =>
      'Hora local, com horário de verão incluído. Os prédios vizinhos são uma estimativa.';

  @override
  String get slotLabel => 'Período do dia';

  @override
  String get slotMorning => 'Manhã';

  @override
  String get slotAfternoon => 'Tarde';

  @override
  String get slotEvening => 'Fim do dia';

  @override
  String get slotNight => 'Noite';

  @override
  String get slotWorstNote => 'Para a nota conta o período mais ruidoso.';

  @override
  String get clearReading => 'Apagar esta medição';

  @override
  String get backupTitle => 'Cópia de segurança';

  @override
  String get backupExport => 'Criar cópia';

  @override
  String get backupExportHint =>
      'Um ficheiro com todas as casas, fotos e definições. Guarde-o fora deste telemóvel.';

  @override
  String get backupRestore => 'Restaurar cópia';

  @override
  String get backupRestoreHint => 'Escolha um ficheiro .flatlensbackup';

  @override
  String backupConfirm(String count) {
    return 'A cópia tem $count casas. «Adicionar» mantém o que tem agora. «Substituir» apaga-o primeiro.';
  }

  @override
  String get backupReplace => 'Substituir';

  @override
  String get backupRestored => 'Cópia restaurada';

  @override
  String get storageError =>
      'Não foi possível guardar. Liberte espaço no telemóvel e tente de novo.';

  @override
  String get loadError =>
      'Não foi possível abrir as suas casas. Feche e reabra a app antes de adicionar algo.';

  @override
  String get exportError => 'Não foi possível criar o ficheiro. Tente de novo.';

  @override
  String get photoError =>
      'Não foi possível adicionar a foto. Verifique as permissões.';

  @override
  String get photoMissing => 'Ficheiro da foto indisponível';

  @override
  String get photoDeleteConfirm => 'Eliminar esta foto?';

  @override
  String get provisionalScore => 'Nota provisória';

  @override
  String measuredCount(String count) {
    return '$count de 5 critérios medidos';
  }

  @override
  String get noScoreYet => 'Ainda sem medições';

  @override
  String get setAsCover => 'Usar como capa';

  @override
  String get cardinalN => 'N';

  @override
  String get cardinalE => 'E';

  @override
  String get cardinalS => 'S';

  @override
  String get cardinalW => 'O';

  @override
  String get yearlyCost => 'Custo do primeiro ano';

  @override
  String overBudget(String amount) {
    return '$amount acima do orçamento';
  }

  @override
  String underBudget(String amount) {
    return '$amount abaixo do orçamento';
  }

  @override
  String get compareLimit => 'O máximo são três. Retire uma primeiro.';
}
