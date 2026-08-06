/// أوزان المواد - أقصى نقاط يحصلها الطالب من كل مادة عند الدرجة الكاملة
///
/// المعادلة: النقاط = (نتيجة الطالب ÷ الدرجة الكاملة) × وزن المادة
class SubjectWeights {
  static const Map<String, int> weights = {
    // علمي
    'الرياضيات': 6,
    'الفيزياء': 4,
    'الكيمياء': 4,
    'الأحياء': 4,
    // أدبي
    'التاريخ': 6,
    'الجغرافية': 4,
    'الاقتصاد': 4,
    'علم الاجتماع': 4,
    // لغات (مشتركة)
    'اللغة الإنجليزية': 4,
    'اللغة العربية': 3,
    'اللغة الكردية': 3,
    // تربية (مشتركة)
    'التربية الإسلامية': 1,
    'التربية المسيحية': 1,
    'التربية الوطنية': 1,
  };

  /// وزن المادة (افتراضي 3 إذا غير معروفة)
  static int weightFor(String subject) => weights[subject] ?? 3;

  /// حساب النقاط المكتسبة من كويز
  /// [score] نتيجة الطالب، [total] الدرجة الكاملة، [subject] المادة
  static double pointsEarned({required int score, required int total, required String subject}) {
    if (total <= 0) return 0;
    final ratio = score / total;
    return ratio * weightFor(subject);
  }
}
