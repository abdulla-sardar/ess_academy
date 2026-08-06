import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../services/auth_service.dart';
import '../widgets/aurora_background.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final error = await AuthService.resetPassword(_emailController.text.trim());
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Directionality(textDirection: TextDirection.rtl,
          child: Text(error, style: const TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _sent = true);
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.08) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.arrow_forward, color: textColor, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Icon
                    Center(
                      child: Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [BoxShadow(color: const Color(0xFF16336B).withOpacity(0.4), blurRadius: 30)],
                        ),
                        child: Icon(_sent ? Icons.mark_email_read : Icons.lock_reset, color: Colors.white, size: 44),
                      ),
                    ),
                    const SizedBox(height: 28),

                    if (!_sent) ...[
                      Text('نسيت كلمة المرور؟', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: textColor), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text('لا تقلق! أدخل إيميلك وراح نرسل لك رابط لإعادة تعيين كلمة المرور',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor, height: 1.6), textAlign: TextAlign.center),
                      const SizedBox(height: 32),

                      AuthTextField(hint: 'البريد الإلكتروني', controller: _emailController, icon: Icons.mail_outline, iconColor: const Color(0xFF6E8FC9), keyboardType: TextInputType.emailAddress, validator: Validators.email),
                      const SizedBox(height: 24),

                      GestureDetector(
                        onTap: _isLoading ? null : _send,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: const Color(0xFF16336B).withOpacity(0.5), blurRadius: 24, offset: const Offset(0, 10))],
                          ),
                          child: Center(
                            child: _isLoading
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : const Text('إرسال الرابط', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                        ),
                      ),
                    ] else ...[
                      Text('تم الإرسال! ✅', style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: textColor), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text('أرسلنا رابط إعادة التعيين إلى\n${_emailController.text}',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: subColor, height: 1.6), textAlign: TextAlign.center),
                      const SizedBox(height: 32),

                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Center(
                            child: Text('العودة لتسجيل الدخول', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('تذكرت كلمة المرور؟ سجّل دخول',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: subColor)),
                      ),
                    ),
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
