import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_theme.dart';

import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/analytics_screen.dart';
import 'screens/arrival_screen.dart';
import 'screens/disease_selection_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/manage_users_screen.dart';
import 'screens/my_medications_screen.dart';
import 'screens/pharmacist_home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/complete_profile_screen.dart';
import 'screens/symptom_history_screen.dart';
import 'screens/symptom_log_screen.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
    await NotificationService().initialize();
    runApp(const MyApp());
  } catch (e, stackTrace) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.red,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Initialization Error:\n$e\n\nStackTrace:\n$stackTrace',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService: authService),
        ),
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
        title: 'Rxmentor',
        debugShowCheckedModeBanner: false,
        themeMode: themeProvider.themeMode,
        darkTheme: AppTheme.dark,
        theme: AppTheme.light,
        initialRoute: ArrivalScreen.route,
        routes: {
          ArrivalScreen.route: (_) => const ArrivalScreen(),
          LoginScreen.route: (_) => const LoginScreen(),
          SignupScreen.route: (_) => const SignupScreen(),
          HomeScreen.route: (_) => const HomeScreen(),
          ProfileScreen.route: (_) => const ProfileScreen(),
          PharmacistHomeScreen.route: (_) => const PharmacistHomeScreen(),
          AnalyticsScreen.route: (_) => const AnalyticsScreen(),
          ManageUsersScreen.route: (_) => const ManageUsersScreen(),
          DiseaseSelectionScreen.route: (_) => const DiseaseSelectionScreen(),
          MyMedicationsScreen.route: (_) => const MyMedicationsScreen(),
          SymptomLogScreen.route: (_) => const SymptomLogScreen(),
          SymptomHistoryScreen.route: (_) => const SymptomHistoryScreen(),
          SettingsScreen.route: (_) => const SettingsScreen(),
          CompleteProfileScreen.route: (_) => const CompleteProfileScreen(),
        },
        onUnknownRoute: (settings) {
          if (settings.name == OtpScreen.route) {
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => OtpScreen(
                phoneNumber: args?['phoneNumber'] ?? '',
              ),
            );
          }
          return MaterialPageRoute(
            builder: (_) => const ArrivalScreen(),
          );
        },
      ),
    ),
  );
  }
}

