import 'package:flutter/material.dart';

/// أنماط المواد (أيقونة + لون) — مصدر واحد مشترك لكل الصفحات
/// بدل ما تتكرر الخريطة بكل شاشة.
class SubjectStyles {
  SubjectStyles._();

  static const Map<String, Map<String, dynamic>> _styles = {
    'الرياضيات': {'icon': Icons.calculate, 'color': Color(0xFF1565C0)},
    'الفيزياء': {'icon': Icons.science, 'color': Color(0xFF7B1FA2)},
    'الكيمياء': {'icon': Icons.biotech, 'color': Color(0xFF00897B)},
    'الأحياء': {'icon': Icons.eco, 'color': Color(0xFF2E7D32)},
    'التاريخ': {'icon': Icons.history_edu, 'color': Color(0xFF6D4C41)},
    'الجغرافية': {'icon': Icons.public, 'color': Color(0xFF00838F)},
    'الاقتصاد': {'icon': Icons.trending_up, 'color': Color(0xFF455A64)},
    'علم الاجتماع': {'icon': Icons.groups, 'color': Color(0xFF5D4037)},
    'اللغة العربية': {'icon': Icons.translate, 'color': Color(0xFFC62828)},
    'اللغة الإنجليزية': {'icon': Icons.language, 'color': Color(0xFF0277BD)},
    'اللغة الكردية': {'icon': Icons.menu_book, 'color': Color(0xFFD84315)},
    'التربية الإسلامية': {'icon': Icons.mosque, 'color': Color(0xFF00695C)},
    'التربية المسيحية': {'icon': Icons.church, 'color': Color(0xFF4527A0)},
    'التربية الوطنية': {'icon': Icons.flag, 'color': Color(0xFF1565C0)},
  };

  static const IconData _fallbackIcon = Icons.book;
  static const Color _fallbackColor = Color(0xFF16336B);

  /// أيقونة المادة (مع احتياطي افتراضي)
  static IconData iconFor(String subject) =>
      (_styles[subject]?['icon'] as IconData?) ?? _fallbackIcon;

  /// لون المادة (مع احتياطي افتراضي)
  static Color colorFor(String subject) =>
      (_styles[subject]?['color'] as Color?) ?? _fallbackColor;

  /// الخريطة الكاملة (للاستخدام في القوائم)
  static Map<String, Map<String, dynamic>> get all => _styles;
}
