// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navHome => 'Início';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navWins => 'Medalhas';

  @override
  String get navYou => 'Você';

  @override
  String get greetingMorning => 'BOM DIA,';

  @override
  String get greetingAfternoon => 'BOA TARDE,';

  @override
  String get greetingEvening => 'BOA NOITE,';

  @override
  String level(int value) {
    return 'NÍVEL $value';
  }

  @override
  String xpProgress(String current, String total) {
    return '$current / $total XP';
  }

  @override
  String get completed => 'FEITAS';

  @override
  String get created => 'CRIADAS';

  @override
  String get ready => 'PRONTO';

  @override
  String get startQuest => 'Solicitar missão';

  @override
  String get openQuest => 'Abrir missão';

  @override
  String get heroEmptyTitle => 'O mundo espera.';

  @override
  String get heroEmptySubtitle =>
      'Pede um drop. O app ou um mentor escolhe o resto.';

  @override
  String get requestMission => 'Solicitar missão';

  @override
  String get pickMissionType => 'De onde vem a missão?';

  @override
  String get sourceAppTitle => 'Missão do app';

  @override
  String get sourceAppHint =>
      'Gerada na hora. Você escolhe tempo, lugar e dificuldade.';

  @override
  String get sourceMentorTitle => 'Missão de mentor';

  @override
  String get sourceMentorHint => 'Desafios criados por mentores da comunidade.';

  @override
  String get liveMission => 'Missão em andamento';

  @override
  String get pendingReviewTitle => 'Aguardando validação';

  @override
  String get pendingReviewBody =>
      'A prova foi enviada. O XP entra quando alguém da comunidade validar.';

  @override
  String get validateMissions => 'Validar missões';

  @override
  String reviewsToday(int count) {
    return '$count validações hoje';
  }

  @override
  String get approveProof => 'Validar';

  @override
  String get rejectProof => 'Recusar';

  @override
  String get reviewEmpty => 'Nenhuma prova esperando agora.';

  @override
  String get mentorDuty =>
      'Qualquer pessoa valida a prova. Não precisa ser mentor.';

  @override
  String get noMentorMissions => 'Nenhuma missão de mentor no momento.';

  @override
  String get recent => 'RECENTE';

  @override
  String get seeAll => 'Ver tudo  →';

  @override
  String get recentEmpty => 'Termine uma quest para começar o histórico.';

  @override
  String get pickDifficulty => 'Qual o nível?';

  @override
  String get howLong => 'Quanto tempo você tem?';

  @override
  String get whereAreYou => 'Onde você está?';

  @override
  String minutesCount(int count) {
    return '$count min';
  }

  @override
  String get generateQuest => 'Gerar missão';

  @override
  String get placeStreet => 'Rua';

  @override
  String get placeStore => 'Loja';

  @override
  String get placeHome => 'Casa';

  @override
  String get placeCafe => 'Café';

  @override
  String get placePark => 'Parque';

  @override
  String get placeWork => 'Trabalho';

  @override
  String get placeCampus => 'Campus';

  @override
  String get placeMall => 'Mall';

  @override
  String get placeTransit => 'Transporte';

  @override
  String get placeRestaurant => 'Comer';

  @override
  String get difficultyEasy => 'Fácil';

  @override
  String get difficultyMid => 'Médio';

  @override
  String get difficultyHard => 'Difícil';

  @override
  String get difficultyBoss => 'Boss';

  @override
  String get proofPhoto => 'Foto';

  @override
  String get proofGps => 'GPS';

  @override
  String get proofCheck => 'Check';

  @override
  String get proofPhotoGps => 'Foto + GPS';

  @override
  String get proofVideo => 'Vídeo';

  @override
  String get sourceQuest => 'Quest';

  @override
  String get sourceCommunity => 'Comunidade';

  @override
  String get sourceMentor => 'Mentor';

  @override
  String get exploreTitle => 'Explorar';

  @override
  String get explorePeople => 'Jogadores';

  @override
  String get exploreHard => 'Mais difíceis';

  @override
  String get explorePopular => 'Mais jogadas';

  @override
  String get exploreRated => 'Melhor nota';

  @override
  String playsCount(int count) {
    return '$count plays';
  }

  @override
  String get rateMission => 'Avalie esta missão';

  @override
  String get rateHint => 'Como foi essa?';

  @override
  String get rateContinue => 'Enviar avaliação';

  @override
  String get needRating => 'Escolha uma nota de 1 a 5.';

  @override
  String get filterAll => 'Todas';

  @override
  String get offlineBanner =>
      'Sem conexão. Mostrando o que está salvo neste aparelho.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get noQuest => 'Nenhuma quest em jogo.';

  @override
  String get anywhere => 'QUALQUER LUGAR';

  @override
  String timeLeft(String value) {
    return 'TEMPO  $value';
  }

  @override
  String get timeUp => 'ACABOU';

  @override
  String get acceptQuest => 'Aceitar quest';

  @override
  String get sendProof => 'Enviar foto / vídeo';

  @override
  String get catalogHint =>
      'Essa quest está no catálogo. Comece outra pela Home.';

  @override
  String get openMap => 'Abrir mapa';

  @override
  String get skipQuest => 'Pular quest';

  @override
  String get proofTitle => 'Prova';

  @override
  String get proofHint =>
      'Feche a quest com uma foto ou um vídeo curto. Funciona em qualquer lugar.';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get gallery => 'Galeria';

  @override
  String get recordVideo => 'Gravar vídeo';

  @override
  String get photoReady => 'Foto pronta.';

  @override
  String get videoReady => 'Vídeo pronto.';

  @override
  String get useMyLocation => 'Usar minha localização';

  @override
  String get locationSaved => 'Localização salva';

  @override
  String get iDidThis => 'Eu fiz essa quest';

  @override
  String get claimXp => 'Resgatar XP';

  @override
  String get questClear => 'QUEST CLEAR';

  @override
  String get newWins => 'NOVOS WINS';

  @override
  String get backHome => 'Voltar pra home';

  @override
  String get skipTitle => 'Pular quest';

  @override
  String get skipBody => 'Pule essa e receba outra.';

  @override
  String confirmSkip(String price) {
    return 'Confirmar pulo · $price';
  }

  @override
  String get skipMock =>
      'Pagamento simulado. Nada é cobrado até um gateway ser configurado.';

  @override
  String get skipUnavailable => 'Pagamento real ainda não está disponível.';

  @override
  String get createMission => 'Criar quest';

  @override
  String get mentorChallenge => 'Desafio de mentor';

  @override
  String get createDisabled => 'A criação de quests está desativada.';

  @override
  String get createHint =>
      'Sem ilegalidade, invasão, violência ou risco extremo. O texto passa por revisão.';

  @override
  String get createMentorCta => 'Criar desafio de mentor';

  @override
  String get fieldTitle => 'Título';

  @override
  String get fieldDescription => 'Descrição';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String get fieldDifficulty => 'Dificuldade';

  @override
  String fieldTime(int count) {
    return 'Tempo · $count min';
  }

  @override
  String get fieldProof => 'Prova';

  @override
  String get fieldXpOptional => 'XP (opcional)';

  @override
  String get fieldRulesOptional => 'Regras (opcional)';

  @override
  String get publish => 'Publicar';

  @override
  String missionCreated(String label) {
    return 'Quest criada · $label';
  }

  @override
  String get cameraError =>
      'Não foi possível usar a câmera. Confira a permissão.';

  @override
  String get videoError =>
      'Não foi possível gravar o vídeo. Confira a permissão.';

  @override
  String get needMedia => 'Manda uma foto ou um vídeo curto.';

  @override
  String get needLocation => 'Salve sua localização.';

  @override
  String get needConfirm => 'Confirme que você fez a quest ou mande uma foto.';

  @override
  String get gpsOff => 'O GPS está desligado.';

  @override
  String get locationDenied =>
      'Permissão de localização negada. Quests sem GPS continuam.';

  @override
  String get locationFail => 'Não foi possível ler a localização agora.';

  @override
  String get loginSubtitle => 'Entre e veja o que você topa fazer agora.';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get forgotPassword => 'Esqueci a senha';

  @override
  String get signIn => 'Entrar';

  @override
  String get noAccount => 'Não tenho conta! ';

  @override
  String get createOneNow => 'Criar uma agora';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get registerHint =>
      'Nome, usuário e uma senha. O resto acontece lá fora.';

  @override
  String get name => 'Nome';

  @override
  String get username => 'Username';

  @override
  String get birthDate => 'Data de nascimento';

  @override
  String get continueAction => 'Continuar';

  @override
  String get needBirthDate => 'Informe sua data de nascimento.';

  @override
  String get forgotTitle => 'Recuperar senha';

  @override
  String get forgotHint => 'Vamos enviar um código para o seu e-mail.';

  @override
  String get send => 'Enviar';

  @override
  String get resetPassword => 'Redefinir senha';

  @override
  String get forgotDev =>
      'Modo de desenvolvimento: o token aparece aqui porque o e-mail não está configurado.';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get code => 'Código';

  @override
  String get savePassword => 'Salvar senha';

  @override
  String get passwordUpdated => 'Senha atualizada. Entre com a nova senha.';

  @override
  String get onboardingTitle => 'O que você topa?';

  @override
  String get onboardingHint =>
      'Isso muda as quests que aparecem. Dá para ajustar depois.';

  @override
  String availableTime(int count) {
    return 'Tempo disponível · $count min';
  }

  @override
  String get useLocation => 'Usar localização';

  @override
  String get useLocationHint =>
      'Só quando a quest pedir. Sem GPS, o app continua.';

  @override
  String get letsGo => 'Bora';

  @override
  String get save => 'Salvar';

  @override
  String get prefsSaved => 'Preferências salvas.';

  @override
  String get pickCategory => 'Escolha pelo menos uma categoria.';

  @override
  String totalXp(String value) {
    return '$value XP no total';
  }

  @override
  String get completedShort => 'concluídas';

  @override
  String get createdShort => 'criadas';

  @override
  String get history => 'Histórico';

  @override
  String get mentor => 'Mentor';

  @override
  String get preferences => 'Preferências';

  @override
  String get notifications => 'Notificações';

  @override
  String get changePhoto => 'Trocar foto';

  @override
  String get signOut => 'Sair';

  @override
  String get galleryError => 'Não foi possível abrir a galeria.';

  @override
  String get historyEmpty => 'Nenhuma quest concluída ainda.';

  @override
  String get prefsFine => 'Ajuste fino';

  @override
  String get achievementsTitle => 'Conquistas';

  @override
  String achievementsCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get seeAllAchievements => 'Ver todas';

  @override
  String get filterDone => 'Concluídas';

  @override
  String get filterOpen => 'Em aberto';

  @override
  String percentDone(int value) {
    return '$value% concluídas';
  }

  @override
  String get hallTitle => 'Mural dos 500 dias';

  @override
  String get ranksTitle => 'Ranks';

  @override
  String get leaderboard => 'Ranking';

  @override
  String get yourRank => 'Seu rank';

  @override
  String get rankRookie => 'Iniciante';

  @override
  String get rankExplorer => 'Explorador';

  @override
  String get rankHunter => 'Caçador';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankLegend => 'Lenda';

  @override
  String nextRank(String name, int level) {
    return 'Próximo: $name no nível $level';
  }

  @override
  String get rankMax => 'Você chegou no topo.';

  @override
  String get noWinsYet => 'Complete missões para desbloquear conquistas.';

  @override
  String get notificationsEmpty => 'Nenhuma notificação ainda.';

  @override
  String get mapGpsOff =>
      'O GPS está desligado. O mapa ainda mostra o ponto da quest.';

  @override
  String get mapDenied => 'Permissão de localização negada.';

  @override
  String get mapFail => 'Não foi possível ler a localização.';

  @override
  String missionLabel(String code) {
    return 'QUEST #$code';
  }

  @override
  String get networkError =>
      'Sem conexão. Verifique a internet e tente de novo.';

  @override
  String get apiTimeout => 'A API demorou demais para responder.';

  @override
  String get apiUnavailable => 'A API está indisponível agora.';

  @override
  String get unexpectedError => 'Algo saiu do esperado.';

  @override
  String get genericError => 'Não foi possível concluir agora.';

  @override
  String get mentorNotYet => 'Ainda não';

  @override
  String get mentorOnlyCreates => 'Mentores só criam os desafios.';

  @override
  String get mentorListTitle => 'Mentores';

  @override
  String get mentorListEmpty => 'Nenhum mentor ativo agora.';

  @override
  String get becomeMentorNow => 'Seja um mentor agora mesmo';

  @override
  String becomeMentorPrice(String price) {
    return '$price por mês';
  }

  @override
  String mentorActiveHint(String type) {
    return 'Tipo $type. Você pode criar desafios para a comunidade.';
  }

  @override
  String mentorInactiveHint(int percent) {
    return 'Todo dia 1º, cerca de $percent% dos usuários ativos são sorteados. Também dá para ativar o Premium.';
  }

  @override
  String get mentorPremiumType => 'Premium';

  @override
  String get mentorLotteryType => 'sorteio';

  @override
  String get missionsCreated => 'quests criadas';

  @override
  String get communityCompletions => 'conclusões da comunidade';

  @override
  String get createChallenge => 'Criar desafio';

  @override
  String get buyMock => 'Compra simulada neste MVP.';

  @override
  String get gatewayMissing => 'Gateway ainda não configurado.';

  @override
  String becomeMentor(String price) {
    return 'Ser Mentor · $price';
  }

  @override
  String get mentorActive => 'Mentor Premium ativo.';

  @override
  String get catExplore => 'Explorar';

  @override
  String get catFitness => 'Mover';

  @override
  String get catSocial => 'Social';

  @override
  String get catCreative => 'Criar';

  @override
  String get catFood => 'Comida';

  @override
  String get catCity => 'Cidade';

  @override
  String get catCourage => 'Coragem';

  @override
  String get catPhoto => 'Foto';

  @override
  String get catNature => 'Natureza';

  @override
  String get catRandom => 'Aleatório';
}
