import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/app_colors.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPass = TextEditingController();
  final _confirm = TextEditingController();
  bool _o1 = true, _o2 = true, _o3 = true, _saving = false;

  @override
  void dispose() { _current.dispose(); _newPass.dispose(); _confirm.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    String? errorMsg;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        errorMsg = 'ما كو مستخدم مسجّل دخول';
      } else {
        // إعادة المصادقة بكلمة المرور الحالية
        final cred = EmailAuthProvider.credential(email: user.email!, password: _current.text);
        await user.reauthenticateWithCredential(cred);
        // تغيير كلمة المرور
        await user.updatePassword(_newPass.text);
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          errorMsg = 'كلمة المرور الحالية غلط';
          break;
        case 'weak-password':
          errorMsg = 'كلمة المرور الجديدة ضعيفة';
          break;
        case 'requires-recent-login':
          errorMsg = 'سجّل خروج وادخل من جديد ثم حاول';
          break;
        default:
          errorMsg = 'صار خطأ، حاول مرة ثانية';
      }
    } catch (_) {
      errorMsg = 'صار خطأ، حاول مرة ثانية';
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (errorMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Directionality(textDirection: TextDirection.rtl, child: Text(errorMsg, style: const TextStyle(fontFamily: 'Cairo'))),
        backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Directionality(textDirection: TextDirection.rtl, child: Text('تم تغيير كلمة المرور ✅', style: TextStyle(fontFamily: 'Cairo'))),
      backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final fieldBg = isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFEDE9FE);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: const Text('تغيير كلمة المرور', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
          Center(child: Container(width: 80, height: 80,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)])),
            child: const Icon(Icons.lock_reset, color: Colors.white, size: 40))),
          const SizedBox(height: 28),
          _field(_current, 'كلمة المرور الحالية', _o1, () => setState(() => _o1 = !_o1), fieldBg, border, textColor),
          const SizedBox(height: 14),
          _field(_newPass, 'كلمة المرور الجديدة', _o2, () => setState(() => _o2 = !_o2), fieldBg, border, textColor,
            validator: (v) => (v == null || v.length < 6) ? 'على الأقل 6 أحرف' : null),
          const SizedBox(height: 14),
          _field(_confirm, 'تأكيد كلمة المرور', _o3, () => setState(() => _o3 = !_o3), fieldBg, border, textColor,
            validator: (v) => v != _newPass.text ? 'كلمة المرور ما تطابق' : null),
          const SizedBox(height: 30),
          GestureDetector(onTap: _saving ? null : _save, child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]), borderRadius: BorderRadius.circular(16)),
            child: Center(child: _saving
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : const Text('تغيير كلمة المرور', style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))))),
        ])),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, bool obscure, VoidCallback toggle, Color bg, Color border, Color textColor, {String? Function(String?)? validator}) => TextFormField(
    controller: c, obscureText: obscure, textAlign: TextAlign.right, validator: validator,
    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: textColor),
    decoration: InputDecoration(
      hintText: hint, hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.grey),
      filled: true, fillColor: bg,
      prefixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, size: 20, color: Colors.grey), onPressed: toggle),
      suffixIcon: const Icon(Icons.lock_outline, color: Color(0xFF16336B), size: 20),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF16336B), width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.error)),
    ),
  );
}
