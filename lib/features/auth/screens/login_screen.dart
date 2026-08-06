import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../services/storage_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/notification_service.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/aurora_background.dart';
import '../widgets/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final error = await AuthService.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Directionality(textDirection: TextDirection.rtl,
          child: Text(error, style: const TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }

    final role = StorageService.userRole;
    // تهيئة الإشعارات بعد الدخول
    NotificationService.init();
    if (role == AppConstants.roleStudent) {
      Navigator.pushReplacementNamed(context, '/student/home');
    } else if (role == AppConstants.roleTeacher) {
      Navigator.pushReplacementNamed(context, '/teacher/home');
    } else if (role == AppConstants.roleAdmin) {
      Navigator.pushReplacementNamed(context, '/admin/home');
    } else {
      Navigator.pushReplacementNamed(context, '/student/home');
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);

    final result = await AuthService.signInWithGoogle();

    if (!mounted) return;
    setState(() => _isGoogleLoading = false);

    // المستخدم لغى — تجاهل بصمت
    if (result.error == '_CANCELED_') return;

    // خطأ
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Directionality(textDirection: TextDirection.rtl,
          child: Text(result.error!, style: const TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }

    // مستخدم جديد — يكمل بياناته
    if (result.needsProfile) {
      Navigator.pushNamed(context, '/complete-profile');
      return;
    }

    // مستخدم راجع — وجّهه حسب دوره
    NotificationService.init();
    final role = result.role;
    if (role == AppConstants.roleTeacher) {
      Navigator.pushReplacementNamed(context, '/teacher/home');
    } else if (role == AppConstants.roleAdmin) {
      Navigator.pushReplacementNamed(context, '/admin/home');
    } else {
      Navigator.pushReplacementNamed(context, '/student/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white60 : AppColors.textSecondary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(26),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    // Logo
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF16336B).withOpacity(0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                            ),
                            child: const Center(
                              child: Text('ESS', style: TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('ESS Academy', style: TextStyle(fontFamily: 'Cairo', fontSize: 26, fontWeight: FontWeight.w800, color: textColor)),
                    const SizedBox(height: 6),
                    Text('إقليم كوردستان', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: subColor, letterSpacing: 1)),
                    const SizedBox(height: 40),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('تسجيل الدخول', style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w700, color: textColor)),
                    ),
                    const SizedBox(height: 20),

                    AuthTextField(
                      hint: 'البريد الإلكتروني',
                      controller: _emailController,
                      icon: Icons.mail_outline,
                      iconColor: const Color(0xFF6E8FC9),
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 14),
                    AuthTextField(
                      hint: 'كلمة المرور',
                      controller: _passwordController,
                      icon: Icons.lock_outline,
                      iconColor: const Color(0xFF5B82C9),
                      isPassword: _obscurePassword,
                      onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
                        child: const Text('نسيت كلمة المرور؟',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6E8FC9))),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Login Button
                    GestureDetector(
                      onTap: _isLoading ? null : _login,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: const Color(0xFF16336B).withOpacity(0.5), blurRadius: 24, offset: const Offset(0, 10))],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : const Text('دخول ←', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Divider
                    Row(children: [
                      Expanded(child: Container(height: 1, color: isDark ? Colors.white12 : AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('أو سجل عبر', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: subColor)),
                      ),
                      Expanded(child: Container(height: 1, color: isDark ? Colors.white12 : AppColors.divider)),
                    ]),
                    const SizedBox(height: 18),

                    // Google - دائري صغير
                    Center(
                      child: GestureDetector(
                        onTap: _isGoogleLoading ? null : _signInWithGoogle,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                            border: Border.all(color: isDark ? Colors.white12 : AppColors.divider, width: 1.5),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: _isGoogleLoading
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF6E8FC9)))
                                : Image.asset('assets/images/google.webp', width: 28, height: 28,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, color: Color(0xFF2C5AAB), size: 30)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Register link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('ما عندك حساب؟ ', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: subColor)),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/register'),
                          child: const Text('سجّل الآن ✨', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF6E8FC9))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
