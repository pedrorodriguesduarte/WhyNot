import 'dart:ui' as ui;

const supportedLanguageCodes = {'en', 'pt', 'es'};

String deviceLanguageCode() {
  final code = ui.PlatformDispatcher.instance.locale.languageCode.toLowerCase();
  return supportedLanguageCodes.contains(code) ? code : 'en';
}

String deviceAcceptLanguage() {
  final locale = ui.PlatformDispatcher.instance.locale;
  return locale.toLanguageTag();
}
