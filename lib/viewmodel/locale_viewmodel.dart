import 'package:flutter/material.dart';

/// ViewModel managing active app language/locale (English & Nepali)
class LocaleViewModel extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  bool get isNepali => _locale.languageCode == 'ne';
  bool get isEnglish => _locale.languageCode == 'en';

  String get currentLanguageLabel => isNepali ? 'नेपाली 🇳🇵' : 'English 🇬🇧';

  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();
  }

  void toggleLanguage() {
    if (_locale.languageCode == 'en') {
      _locale = const Locale('ne');
    } else {
      _locale = const Locale('en');
    }
    notifyListeners();
  }

  void switchToEnglish() => setLocale(const Locale('en'));
  void switchToNepali() => setLocale(const Locale('ne'));
}
