// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navWins => 'Wins';

  @override
  String get navYou => 'Tú';

  @override
  String get greetingMorning => 'BUENOS DÍAS,';

  @override
  String get greetingAfternoon => 'BUENAS TARDES,';

  @override
  String get greetingEvening => 'BUENAS NOCHES,';

  @override
  String level(int value) {
    return 'NIVEL $value';
  }

  @override
  String xpProgress(String current, String total) {
    return '$current / $total XP';
  }

  @override
  String get completed => 'HECHAS';

  @override
  String get created => 'CREADAS';

  @override
  String get ready => 'LISTO';

  @override
  String get startQuest => 'Pedir misión';

  @override
  String get openQuest => 'Abrir misión';

  @override
  String get heroEmptyTitle => 'El mundo espera.';

  @override
  String get heroEmptySubtitle =>
      'Pide un drop. La app o un mentor elige el resto.';

  @override
  String get requestMission => 'Pedir misión';

  @override
  String get pickMissionType => '¿De dónde viene la misión?';

  @override
  String get sourceAppTitle => 'Misión de la app';

  @override
  String get sourceAppHint =>
      'Se genera ahora. Eliges tiempo, lugar y dificultad.';

  @override
  String get sourceMentorTitle => 'Misión de mentor';

  @override
  String get sourceMentorHint => 'Retos escritos por mentores de la comunidad.';

  @override
  String get liveMission => 'Misión en curso';

  @override
  String get pendingReviewTitle => 'Esperando validación';

  @override
  String get pendingReviewBody =>
      'La prueba fue enviada. El XP entra cuando alguien de la comunidad la valide.';

  @override
  String get validateMissions => 'Validar misiones';

  @override
  String reviewsToday(int count) {
    return '$count validaciones hoy';
  }

  @override
  String get approveProof => 'Validar';

  @override
  String get rejectProof => 'Rechazar';

  @override
  String get reviewEmpty => 'Ninguna prueba esperando ahora.';

  @override
  String get mentorDuty =>
      'Cualquier persona valida la prueba. No hace falta ser mentor.';

  @override
  String get noMentorMissions => 'No hay misiones de mentor ahora.';

  @override
  String get recent => 'RECIENTE';

  @override
  String get seeAll => 'Ver todo  →';

  @override
  String get recentEmpty => 'Termina una quest para empezar el historial.';

  @override
  String get pickDifficulty => '¿Qué nivel?';

  @override
  String get howLong => '¿Cuánto tiempo tienes?';

  @override
  String get whereAreYou => '¿Dónde estás?';

  @override
  String minutesCount(int count) {
    return '$count min';
  }

  @override
  String get generateQuest => 'Generar misión';

  @override
  String get placeStreet => 'Calle';

  @override
  String get placeStore => 'Tienda';

  @override
  String get placeHome => 'Casa';

  @override
  String get placeCafe => 'Café';

  @override
  String get placePark => 'Parque';

  @override
  String get placeWork => 'Trabajo';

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
  String get difficultyMid => 'Media';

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
  String get sourceCommunity => 'Comunidad';

  @override
  String get sourceMentor => 'Mentor';

  @override
  String get exploreTitle => 'Explorar';

  @override
  String get explorePeople => 'Jugadores';

  @override
  String get exploreHard => 'Más difíciles';

  @override
  String get explorePopular => 'Más jugadas';

  @override
  String get exploreRated => 'Mejor nota';

  @override
  String playsCount(int count) {
    return '$count plays';
  }

  @override
  String get rateMission => 'Valora esta misión';

  @override
  String get rateHint => '¿Qué tal esta?';

  @override
  String get rateContinue => 'Enviar valoración';

  @override
  String get needRating => 'Elige una nota del 1 al 5.';

  @override
  String get filterAll => 'Todas';

  @override
  String get offlineBanner =>
      'Sin conexión. Mostrando lo guardado en este aparato.';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get noQuest => 'No hay quest en juego.';

  @override
  String get anywhere => 'EN CUALQUIER LUGAR';

  @override
  String timeLeft(String value) {
    return 'TIEMPO  $value';
  }

  @override
  String get timeUp => 'SE ACABÓ';

  @override
  String get acceptQuest => 'Aceptar quest';

  @override
  String get sendProof => 'Enviar foto / vídeo';

  @override
  String get catalogHint =>
      'Esta quest está en el catálogo. Empieza otra desde Home.';

  @override
  String get openMap => 'Abrir mapa';

  @override
  String get skipQuest => 'Saltar quest';

  @override
  String get proofTitle => 'Prueba';

  @override
  String get proofHint =>
      'Cierra la quest con una foto o un vídeo corto. Funciona en cualquier lugar.';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get gallery => 'Galería';

  @override
  String get recordVideo => 'Grabar vídeo';

  @override
  String get photoReady => 'Foto lista.';

  @override
  String get videoReady => 'Vídeo listo.';

  @override
  String get useMyLocation => 'Usar mi ubicación';

  @override
  String get locationSaved => 'Ubicación guardada';

  @override
  String get iDidThis => 'Hice esta quest';

  @override
  String get claimXp => 'Reclamar XP';

  @override
  String get questClear => 'QUEST CLEAR';

  @override
  String get newWins => 'NUEVOS WINS';

  @override
  String get backHome => 'Volver a home';

  @override
  String get skipTitle => 'Saltar quest';

  @override
  String get skipBody => 'Salta esta y recibe otra.';

  @override
  String confirmSkip(String price) {
    return 'Confirmar salto · $price';
  }

  @override
  String get skipMock =>
      'Pago simulado. No se cobra nada hasta configurar un gateway.';

  @override
  String get skipUnavailable => 'El pago real aún no está disponible.';

  @override
  String get createMission => 'Crear quest';

  @override
  String get mentorChallenge => 'Reto de mentor';

  @override
  String get createDisabled => 'La creación de quests está desactivada.';

  @override
  String get createHint =>
      'Sin ilegalidad, invasión, violencia o riesgo extremo. El texto se revisa.';

  @override
  String get createMentorCta => 'Crear reto de mentor';

  @override
  String get fieldTitle => 'Título';

  @override
  String get fieldDescription => 'Descripción';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String get fieldDifficulty => 'Dificultad';

  @override
  String fieldTime(int count) {
    return 'Tiempo · $count min';
  }

  @override
  String get fieldProof => 'Prueba';

  @override
  String get fieldXpOptional => 'XP (opcional)';

  @override
  String get fieldRulesOptional => 'Reglas (opcional)';

  @override
  String get publish => 'Publicar';

  @override
  String missionCreated(String label) {
    return 'Quest creada · $label';
  }

  @override
  String get cameraError => 'No se pudo usar la cámara. Revisa el permiso.';

  @override
  String get videoError => 'No se pudo grabar el vídeo. Revisa el permiso.';

  @override
  String get needMedia => 'Envía una foto o un vídeo corto.';

  @override
  String get needLocation => 'Guarda tu ubicación.';

  @override
  String get needConfirm => 'Confirma que hiciste la quest o envía una foto.';

  @override
  String get gpsOff => 'El GPS está apagado.';

  @override
  String get locationDenied =>
      'Permiso de ubicación denegado. Las quests sin GPS siguen.';

  @override
  String get locationFail => 'No se pudo leer la ubicación ahora.';

  @override
  String get loginSubtitle => 'Entra y mira a qué vas a decir que sí.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Contraseña';

  @override
  String get forgotPassword => 'Olvidé la contraseña';

  @override
  String get signIn => 'Entrar';

  @override
  String get noAccount => '¡No tengo cuenta! ';

  @override
  String get createOneNow => 'Crear una ahora';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get registerHint =>
      'Nombre, usuario y una contraseña. El resto pasa afuera.';

  @override
  String get name => 'Nombre';

  @override
  String get username => 'Username';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get continueAction => 'Continuar';

  @override
  String get needBirthDate => 'Añade tu fecha de nacimiento.';

  @override
  String get forgotTitle => 'Recuperar contraseña';

  @override
  String get forgotHint => 'Enviaremos un código a tu email.';

  @override
  String get send => 'Enviar';

  @override
  String get resetPassword => 'Restablecer contraseña';

  @override
  String get forgotDev =>
      'Modo desarrollo: el token aparece aquí porque el email no está configurado.';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get code => 'Código';

  @override
  String get savePassword => 'Guardar contraseña';

  @override
  String get passwordUpdated => 'Contraseña actualizada. Entra con la nueva.';

  @override
  String get onboardingTitle => '¿A qué te apuntas?';

  @override
  String get onboardingHint =>
      'Esto cambia las quests que ves. Lo puedes ajustar después.';

  @override
  String availableTime(int count) {
    return 'Tiempo disponible · $count min';
  }

  @override
  String get useLocation => 'Usar ubicación';

  @override
  String get useLocationHint =>
      'Solo cuando la quest lo pida. Sin GPS, la app sigue.';

  @override
  String get letsGo => 'Vamos';

  @override
  String get save => 'Guardar';

  @override
  String get prefsSaved => 'Preferencias guardadas.';

  @override
  String get pickCategory => 'Elige al menos una categoría.';

  @override
  String totalXp(String value) {
    return '$value XP en total';
  }

  @override
  String get completedShort => 'hechas';

  @override
  String get createdShort => 'creadas';

  @override
  String get history => 'Historial';

  @override
  String get mentor => 'Mentor';

  @override
  String get preferences => 'Preferencias';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get signOut => 'Salir';

  @override
  String get galleryError => 'No se pudo abrir la galería.';

  @override
  String get historyEmpty => 'Aún no hay quests terminadas.';

  @override
  String get prefsFine => 'Ajuste fino';

  @override
  String get achievementsTitle => 'Logros';

  @override
  String achievementsCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get seeAllAchievements => 'Ver todas';

  @override
  String get filterDone => 'Hechas';

  @override
  String get filterOpen => 'Abiertas';

  @override
  String percentDone(int value) {
    return '$value% hechas';
  }

  @override
  String get hallTitle => 'Mural de 500 días';

  @override
  String get ranksTitle => 'Ranks';

  @override
  String get leaderboard => 'Ranking';

  @override
  String get yourRank => 'Tu rank';

  @override
  String get rankRookie => 'Novato';

  @override
  String get rankExplorer => 'Explorador';

  @override
  String get rankHunter => 'Cazador';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankLegend => 'Leyenda';

  @override
  String nextRank(String name, int level) {
    return 'Siguiente: $name en el nivel $level';
  }

  @override
  String get rankMax => 'Llegaste a la cima.';

  @override
  String get noWinsYet => 'Termina misiones para desbloquear logros.';

  @override
  String get notificationsEmpty => 'Aún no hay notificaciones.';

  @override
  String get mapGpsOff =>
      'El GPS está apagado. El mapa sigue mostrando el pin.';

  @override
  String get mapDenied => 'Permiso de ubicación denegado.';

  @override
  String get mapFail => 'No se pudo leer la ubicación.';

  @override
  String missionLabel(String code) {
    return 'QUEST #$code';
  }

  @override
  String get networkError =>
      'Sin conexión. Revisa internet e inténtalo de nuevo.';

  @override
  String get apiTimeout => 'La API tardó demasiado en responder.';

  @override
  String get apiUnavailable => 'La API no está disponible ahora.';

  @override
  String get unexpectedError => 'Algo inesperado ocurrió.';

  @override
  String get genericError => 'No se pudo terminar ahora.';

  @override
  String get mentorNotYet => 'Todavía no';

  @override
  String get mentorOnlyCreates => 'Los mentores solo crean los retos.';

  @override
  String get mentorListTitle => 'Mentores';

  @override
  String get mentorListEmpty => 'Ningún mentor activo ahora.';

  @override
  String get becomeMentorNow => 'Sé mentor ahora mismo';

  @override
  String becomeMentorPrice(String price) {
    return '$price al mes';
  }

  @override
  String mentorActiveHint(String type) {
    return 'Tipo $type. Puedes crear retos para la comunidad.';
  }

  @override
  String mentorInactiveHint(int percent) {
    return 'El día 1 de cada mes, cerca del $percent% de usuarios activos entra al sorteo. También puedes activar Premium.';
  }

  @override
  String get mentorPremiumType => 'Premium';

  @override
  String get mentorLotteryType => 'sorteo';

  @override
  String get missionsCreated => 'quests creadas';

  @override
  String get communityCompletions => 'cierres de la comunidad';

  @override
  String get createChallenge => 'Crear reto';

  @override
  String get buyMock => 'Compra simulada en este MVP.';

  @override
  String get gatewayMissing => 'El gateway aún no está configurado.';

  @override
  String becomeMentor(String price) {
    return 'Ser Mentor · $price';
  }

  @override
  String get mentorActive => 'Mentor Premium activo.';

  @override
  String get catExplore => 'Explorar';

  @override
  String get catFitness => 'Mover';

  @override
  String get catSocial => 'Social';

  @override
  String get catCreative => 'Crear';

  @override
  String get catFood => 'Comida';

  @override
  String get catCity => 'Ciudad';

  @override
  String get catCourage => 'Coraje';

  @override
  String get catPhoto => 'Foto';

  @override
  String get catNature => 'Naturaleza';

  @override
  String get catRandom => 'Aleatorio';
}
