import 'package:material_ui/material_ui.dart';

final class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.shortLabel,
  });

  final String code;
  final String nativeName;
  final String shortLabel;

  Locale get locale => Locale(code);

  static const english = AppLanguage(code: 'en', nativeName: 'English', shortLabel: 'EN');
  static const italian = AppLanguage(code: 'it', nativeName: 'Italiano', shortLabel: 'IT');
  static const french = AppLanguage(code: 'fr', nativeName: 'Français', shortLabel: 'FR');
  static const spanish = AppLanguage(code: 'es', nativeName: 'Español', shortLabel: 'ES');

  static const List<AppLanguage> all = [english, italian, french, spanish];

  static List<Locale> get supportedLocales => [for (final l in all) l.locale];

  static AppLanguage fromCode(String? code) {
    if (code == null || code.isEmpty) return english;
    final base = code.toLowerCase().split(RegExp(r'[-_]')).first;
    return all.firstWhere(
      (lang) => lang.code == base,
      orElse: () => english,
    );
  }
}