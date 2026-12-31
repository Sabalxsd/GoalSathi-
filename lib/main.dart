import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'localization/app_localizations.dart';
import 'model/user_model.dart';
import 'view/authentication/widgets/sign_up.dart';
import 'view/dashboard/admin_dashboard_screen.dart';
import 'view/dashboard/coach_dashboard_screen.dart';
import 'view/dashboard/player_dashboard_screen.dart';
import 'view/widgets/app_loading_indicator.dart';
import 'viewmodel/admin_dashboard_viewmodel.dart';
import 'viewmodel/auth_viewmodel.dart';
import 'viewmodel/coach_dashboard_viewmodel.dart';
import 'viewmodel/locale_viewmodel.dart';
import 'viewmodel/player_dashboard_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleViewModel()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => AdminDashboardViewModel()),
        ChangeNotifierProvider(create: (_) => CoachDashboardViewModel()),
        ChangeNotifierProvider(create: (_) => PlayerDashboardViewModel()),
      ],
      child: Consumer<LocaleViewModel>(
        builder: (context, localeVM, child) {
          return MaterialApp(
            title: 'Goal Sathi',
            debugShowCheckedModeBanner: false,
            locale: localeVM.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ne'),
            ],
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
            ],
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1F5C3B),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    switch (auth.phase) {
      case AuthPhase.checking:
      case AuthPhase.loadingProfile:
        return const AppLoadingScreen();
      case AuthPhase.signedOut:
        return const SignInPage();
      case AuthPhase.authorized:
        switch (auth.currentUser!.role) {
          case UserRole.player:
            return const PlayerDashboardScreen();
          case UserRole.coach:
            return const CoachDashboardScreen();
          case UserRole.admin:
            return const AdminDashboardScreen();
        }
      case AuthPhase.profileUnavailable:
      case AuthPhase.accountSuspended:
      case AuthPhase.error:
        return _AccessIssueScreen(
          message: auth.errorMessage ?? 'Could not verify your account.',
          canRetry: auth.phase == AuthPhase.error,
        );
    }
  }
}

class _AccessIssueScreen extends StatelessWidget {
  const _AccessIssueScreen({required this.message, required this.canRetry});

  final String message;
  final bool canRetry;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      backgroundColor: const Color(0xFF06130B),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, color: Color(0xFFFF6B5E), size: 48),
                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                if (canRetry)
                  OutlinedButton(
                    onPressed: auth.retryProfileLoad,
                    child: const Text('Retry'),
                  ),
                TextButton(
                  onPressed: auth.signOut,
                  child: const Text('Return to login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
