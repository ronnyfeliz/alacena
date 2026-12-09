import 'package:flutter/widgets.dart';

const supportedLanguageCodes = [
  'es',
  'en',
  'pt',
  'it',
  'fr',
  'ro',
  'ru',
  'ja',
  'zh',
  'ko',
  'th',
  'el',
  'ar',
  'sk',
  'sv',
  'fi',
  'nb',
  'de',
  'da',
  'cs',
  'pl',
  'zh_TW',
];

String languageCodeFromLocale(Locale locale) {
  final language = locale.languageCode.toLowerCase();
  final script = locale.scriptCode?.toLowerCase();
  final region = locale.countryCode?.toUpperCase();

  if (language == 'zh') {
    return script == 'hant' || {'TW', 'HK', 'MO'}.contains(region)
        ? 'zh_TW'
        : 'zh';
  }
  if (language == 'no') return 'nb';
  return supportedLanguageCodes.contains(language) ? language : 'es';
}

String languageCodeFromTag(String tag) {
  final parts = tag.replaceAll('-', '_').split('_');
  final language = parts.first.toLowerCase();
  final script = parts.length > 1 ? parts[1].toLowerCase() : null;
  final region = parts.length > 2
      ? parts[2].toUpperCase()
      : parts.length > 1 && parts[1].length == 2
      ? parts[1].toUpperCase()
      : null;

  if (language == 'zh') {
    return script == 'hant' || {'TW', 'HK', 'MO'}.contains(region)
        ? 'zh_TW'
        : 'zh';
  }
  if (language == 'no') return 'nb';
  return supportedLanguageCodes.contains(language) ? language : 'es';
}

String preferredLanguageCode({
  required String? storedCode,
  required Locale systemLocale,
}) => storedCode == null
    ? languageCodeFromLocale(systemLocale)
    : languageCodeFromTag(storedCode);

Locale localeFromCode(String code) {
  final normalized = languageCodeFromTag(code);
  if (normalized == 'zh_TW') return const Locale('zh', 'TW');
  return Locale(normalized);
}
