import 'package:intl/intl.dart';
import 'package:why_not/core/l10n/device_locale.dart';
import 'package:why_not/l10n/generated/app_localizations.dart';

export 'package:why_not/l10n/generated/app_localizations.dart';

extension AppL10n on AppLocalizations {
  String greetingFor(DateTime now) {
    if (now.hour < 12) return greetingMorning;
    if (now.hour < 18) return greetingAfternoon;
    return greetingEvening;
  }

  String difficultyLabel(String value) {
    return switch (value) {
      'EASY' => difficultyEasy,
      'MEDIUM' => difficultyMid,
      'HARD' => difficultyHard,
      'MENTOR' => difficultyBoss,
      _ => value,
    };
  }

  String proofLabel(String value) {
    return switch (value) {
      'PHOTO' => proofPhoto,
      'GPS' => proofGps,
      'CONFIRMATION' => proofCheck,
      'PHOTO_GPS' => proofPhotoGps,
      'VIDEO' => proofVideo,
      _ => value,
    };
  }

  String sourceLabel(String value) {
    return switch (value) {
      'SYSTEM' => sourceQuest,
      'USER' => sourceCommunity,
      'MENTOR' => sourceMentor,
      _ => value,
    };
  }

  String categoryLabel(String slug, [String? fallback]) {
    return switch (slug) {
      'exploracao' => catExplore,
      'fitness' => catFitness,
      'social' => catSocial,
      'criatividade' => catCreative,
      'comida' => catFood,
      'cidade' => catCity,
      'coragem' => catCourage,
      'fotografia' => catPhoto,
      'natureza' => catNature,
      'aleatorio' => catRandom,
      _ => fallback ?? slug,
    };
  }

  String rankName(int level) {
    if (level >= 20) return rankLegend;
    if (level >= 15) return rankElite;
    if (level >= 10) return rankHunter;
    if (level >= 5) return rankExplorer;
    return rankRookie;
  }

  int? nextRankLevel(int level) {
    if (level >= 20) return null;
    if (level >= 15) return 20;
    if (level >= 10) return 15;
    if (level >= 5) return 10;
    return 5;
  }

  String rankNameAt(int level) => rankName(level);

  String placeLabel(String? raw) {
    final key = raw?.trim().toLowerCase();
    return switch (key) {
      'street' || 'rua' => placeStreet,
      'store' || 'loja' || 'mercado' || 'supermarket' || 'grocery' => placeStore,
      'home' || 'casa' => placeHome,
      'cafe' || 'café' => placeCafe,
      'park' || 'parque' => placePark,
      'work' || 'trabalho' => placeWork,
      'campus' || 'faculdade' || 'university' => placeCampus,
      'mall' || 'shopping' => placeMall,
      'transit' || 'onibus' || 'metro' || 'subway' => placeTransit,
      'restaurant' || 'eat' || 'padaria' || 'bakery' => placeRestaurant,
      null || '' => anywhere,
      _ => raw!,
    };
  }
}

String difficultyLabel(String value) {
  final lang = deviceLanguageCode();
  return switch (value) {
    'EASY' => switch (lang) { 'pt' => 'Fácil', 'es' => 'Fácil', _ => 'Easy' },
    'MEDIUM' => switch (lang) { 'pt' => 'Médio', 'es' => 'Media', _ => 'Mid' },
    'HARD' => switch (lang) { 'pt' => 'Difícil', 'es' => 'Difícil', _ => 'Hard' },
    'MENTOR' => 'Boss',
    _ => value,
  };
}

String sourceLabel(String value) {
  final lang = deviceLanguageCode();
  return switch (value) {
    'SYSTEM' => 'Quest',
    'USER' => switch (lang) { 'pt' => 'Comunidade', 'es' => 'Comunidad', _ => 'Community' },
    'MENTOR' => 'Mentor',
    _ => value,
  };
}

String formatInt(int value, [String? locale]) {
  return NumberFormat.decimalPattern(locale ?? deviceLanguageCode()).format(value);
}

String formatWhen(DateTime date, [String? locale]) {
  return DateFormat.yMMMd(locale ?? deviceLanguageCode()).format(date.toLocal());
}

String networkMessage(String code) {
  switch (deviceLanguageCode()) {
    case 'pt':
      return switch (code) {
        'NETWORK' => 'Sem conexão. Verifique a internet e tente de novo.',
        'TIMEOUT' => 'A API demorou demais para responder.',
        'API_UNAVAILABLE' => 'A API está indisponível agora.',
        _ => 'Algo saiu do esperado.',
      };
    case 'es':
      return switch (code) {
        'NETWORK' => 'Sin conexión. Revisa internet e inténtalo de nuevo.',
        'TIMEOUT' => 'La API tardó demasiado en responder.',
        'API_UNAVAILABLE' => 'La API no está disponible ahora.',
        _ => 'Algo inesperado ocurrió.',
      };
    default:
      return switch (code) {
        'NETWORK' => 'No connection. Check the internet and try again.',
        'TIMEOUT' => 'The API took too long to respond.',
        'API_UNAVAILABLE' => 'The API is unavailable right now.',
        _ => 'Something unexpected happened.',
      };
  }
}
