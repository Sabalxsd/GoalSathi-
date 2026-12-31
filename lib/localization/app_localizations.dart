import 'package:flutter/material.dart';

/// Dictionary class managing English and Nepali translations for Goal Sathi
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Goal Sathi',
      'welcomeBack': 'Welcome back',
      'loginSubtitle': 'Log in to continue your match analysis.',
      'signIn': 'Sign In',
      'signUp': 'Sign Up',
      'createAccount': 'Create an Account',
      'emailOrPhone': 'Email or Phone Number',
      'password': 'Password',
      'forgotPassword': 'Forgot Password?',
      'resetPassword': 'Reset Password',
      'sendResetLink': 'Send Reset Link',
      'verifyEmail': 'Verify Email',
      'enterOtpCode': 'Enter the 6-digit code sent to your email',
      'resendCode': 'Resend Code',
      'dashboard': 'Dashboard',
      'player': 'Player',
      'coach': 'Coach',
      'admin': 'Admin',
      'matchHistory': 'Match History',
      'buildLineup': 'Build Lineup',
      'formation': 'Formation',
      'deleteAccount': 'Delete Account and Personal Data',
      'deleteAccountWarning':
          'Permanently remove your Goal Sathi profile and match data.',
      'confirmDelete': 'Delete Permanently',
      'cancel': 'Cancel',
      'logout': 'Sign Out',
      'language': 'Language',
      'english': 'English',
      'nepali': 'नेपाली',
      'wins': 'Wins',
      'draws': 'Draws',
      'losses': 'Losses',
      'goals': 'Goals',
      'assists': 'Assists',
      'minutes': 'Minutes',
      'rating': 'Rating',
      'searchOpponent': 'Search match by opponent...',
      'all': 'All',
      'completed': 'Completed',
      'upcoming': 'Upcoming',
    },
    'ne': {
      'appTitle': 'गोल साथी',
      'welcomeBack': 'पुनः स्वागत छ',
      'loginSubtitle': 'आफ्नो खेल विश्लेषण जारी राख्न लगइन गर्नुहोस्।',
      'signIn': 'लगइन गर्नुहोस्',
      'signUp': 'साइन अप गर्नुहोस्',
      'createAccount': 'नयाँ खाता बनाउनुहोस्',
      'emailOrPhone': 'इमेल वा फोन नम्बर',
      'password': 'पासवर्ड',
      'forgotPassword': 'पासवर्ड बिर्सनुभयो?',
      'resetPassword': 'पासवर्ड रिसेट गर्नुहोस्',
      'sendResetLink': 'रिसेट लिङ्क पठाउनुहोस्',
      'verifyEmail': 'इमेल प्रमाणीकरण गर्नुहोस्',
      'enterOtpCode': 'आफ्नो इमेलमा पठाइएको ६-अङ्कको कोड प्रविष्ट गर्नुहोस्',
      'resendCode': 'पुनः कोड पठाउनुहोस्',
      'dashboard': 'ड्यासबोर्ड',
      'player': 'खेलाडी',
      'coach': 'प्रशिक्षक',
      'admin': 'प्रशासक',
      'matchHistory': 'खेल इतिहास',
      'buildLineup': 'लाइनअप निर्माण गर्नुहोस्',
      'formation': 'फर्मेसन',
      'deleteAccount': 'खाता र व्यक्तिगत डेटा हटाउनुहोस्',
      'deleteAccountWarning':
          'आफ्नो गोल साथी प्रोफाइल र खेल डेटा स्थायी रूपमा हटाउनुहोस्।',
      'confirmDelete': 'स्थायी रूपमा हटाउनुहोस्',
      'cancel': 'रद्द गर्नुहोस्',
      'logout': 'साइन आउट',
      'language': 'भाषा',
      'english': 'English',
      'nepali': 'नेपाली',
      'wins': 'जीत',
      'draws': 'बराबरी',
      'losses': 'हार',
      'goals': 'गोल',
      'assists': 'पास (असिस्ट)',
      'minutes': 'मिनेट',
      'rating': 'रेटिङ',
      'searchOpponent': 'प्रतिद्वन्द्वी द्वारा खेल खोज्नुहोस्...',
      'all': 'सबै',
      'completed': 'सम्पन्न',
      'upcoming': 'आगामी',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  bool get isNepali => locale.languageCode == 'ne';
}

/// Helper delegate for Flutter MaterialApp localization
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ne'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
