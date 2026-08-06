import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/student/screens/student_home_screen.dart';
import '../features/teacher/screens/teacher_dashboard_screen.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String studentHome = '/student/home';
  static const String teacherHome = '/teacher/home';
  static const String adminHome = '/admin/home';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: studentHome,
        builder: (context, state) => const StudentHomeScreen(),
      ),
      GoRoute(
        path: teacherHome,
        builder: (context, state) => const TeacherDashboardScreen(),
      ),
      GoRoute(
        path: adminHome,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('صفحة غير موجودة: ${state.error}'),
      ),
    ),
  );
}