class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'الإيميل مطلوب';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'إيميل غير صحيح';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 6) return 'كلمة المرور أقل من 6 أحرف';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.isEmpty) return 'الاسم مطلوب';
    if (value.length < 3) return 'الاسم قصير جداً';
    return null;
  }

  static String? required(String? value, {String message = 'هذا الحقل مطلوب'}) {
    if (value == null || value.isEmpty) return message;
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'رقم الهاتف مطلوب';
    if (value.length < 10) return 'رقم الهاتف غير صحيح';
    return null;
  }
}
