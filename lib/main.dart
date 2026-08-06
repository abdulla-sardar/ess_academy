import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';
import 'app/app_theme.dart';
import 'services/storage_service.dart';
import 'core/controllers/theme_controller.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/complete_profile_screen.dart';
import 'features/student/screens/student_home_screen.dart';
import 'features/teacher/screens/teacher_dashboard_screen.dart';
import 'features/admin/screens/admin_dashboard_screen.dart';

/// معالج الإشعارات وقت التطبيق مغلق (لازم يكون top-level)
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
  await GoogleSignIn.instance.initialize();
  await StorageService.init();
  ThemeController.instance.load();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(const ESSAcademyApp());
}

class ESSAcademyApp extends StatelessWidget {
  const ESSAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'ESS Academy',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/forgot-password': (context) => const ForgotPasswordScreen(),
            '/complete-profile': (context) => const CompleteProfileScreen(),
            '/student/home': (context) => const StudentHomeScreen(),
            '/teacher/home': (context) => const TeacherDashboardScreen(),
            '/admin/home': (context) => const AdminDashboardScreen(),
          },
        );
      },
    );
  }
}
