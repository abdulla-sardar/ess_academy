import 'package:flutter/material.dart';

/// كل ثوابت نظام التحفيز: المستويات، الأوسمة، العبارات، مكافآت XP.
/// محرّك التحفيز (GamificationService) يقرأ من هنا.

// ===== مكافآت XP =====
class XpRewards {
  XpRewards._();
  static const int watchLecture = 10;   // مشاهدة محاضرة
  static const int openPdf = 6;          // فتح ملف PDF
  static const int solveQuiz = 20;       // حل كويز
  static const int perfectQuiz = 15;     // إضافي عند العلامة الكاملة
  static const int dailyGoalDone = 25;   // إكمال الهدف اليومي
  static const int challengeDone = 30;   // إكمال التحدي
  static const int focusSession = 15;    // إكمال جلسة تركيز (بومودورو)
}

// ===== المستويات =====
class GameLevels {
  GameLevels._();

  /// عتبات XP لكل مستوى (المؤشر = رقم المستوى - 1)
  static const List<int> thresholds = [
    0, 100, 250, 500, 900, 1500, 2400, 3600, 5200, 7500, 11000, 16000,
  ];

  static const List<String> titles = [
    'مبتدئ',        // 1
    'طالب نشيط',    // 2
    'مجتهد',        // 3
    'متميّز',       // 4
    'متفوّق',       // 5
    'نجم الصف',     // 6
    'محترف',        // 7
    'خبير',         // 8
    'بطل',          // 9
    'أسطورة',       // 10
    'عبقري',        // 11
    'ESS الذهبي',   // 12
  ];

  /// رقم المستوى (1-based) من نقاط الخبرة
  static int levelFromXp(int xp) {
    var lvl = 1;
    for (var i = 0; i < thresholds.length; i++) {
      if (xp >= thresholds[i]) lvl = i + 1;
    }
    return lvl;
  }

  static String titleFor(int level) =>
      titles[(level - 1).clamp(0, titles.length - 1)];

  /// عتبة بداية المستوى الحالي
  static int currentFloor(int level) =>
      thresholds[(level - 1).clamp(0, thresholds.length - 1)];

  /// عتبة المستوى التالي (أو نفس الأخيرة لو وصل للقمة)
  static int nextCeil(int level) {
    if (level >= thresholds.length) return thresholds.last;
    return thresholds[level];
  }

  /// نسبة التقدّم داخل المستوى الحالي (0..1)
  static double progress(int xp) {
    final lvl = levelFromXp(xp);
    final floor = currentFloor(lvl);
    final ceil = nextCeil(lvl);
    if (ceil <= floor) return 1.0;
    return ((xp - floor) / (ceil - floor)).clamp(0.0, 1.0);
  }

  static bool isMax(int level) => level >= thresholds.length;
}

// ===== الأوسمة =====
/// تعريف وسام — `unlocked` تقرأ من خريطة إحصائيات الطالب
class BadgeDef {
  final String id;
  final String emoji;
  final String title;
  final String desc;
  final BadgeCategory category;
  final Color color;
  final bool Function(Map<String, dynamic> s) unlocked;

  const BadgeDef({
    required this.id,
    required this.emoji,
    required this.title,
    required this.desc,
    required this.category,
    required this.color,
    required this.unlocked,
  });
}

enum BadgeCategory { streak, quiz, points, time, diversity, social, level }

class GameBadges {
  GameBadges._();

  static int _i(Map<String, dynamic> s, String k) => (s[k] ?? 0) as int;
  static bool _b(Map<String, dynamic> s, String k) => s[k] == true;

  static final List<BadgeDef> all = [
    // ---- السلاسل ----
    BadgeDef(id: 'streak_3', emoji: '🔥', title: 'بداية الشرارة', desc: '٣ أيام متتالية', category: BadgeCategory.streak, color: const Color(0xFFFF7043), unlocked: (s) => _i(s, 'streakBest') >= 3),
    BadgeDef(id: 'streak_7', emoji: '🔥', title: 'أسبوع كامل', desc: '٧ أيام متتالية', category: BadgeCategory.streak, color: const Color(0xFFFF5722), unlocked: (s) => _i(s, 'streakBest') >= 7),
    BadgeDef(id: 'streak_14', emoji: '🔥', title: 'أسبوعين بلا توقّف', desc: '١٤ يوم متتالي', category: BadgeCategory.streak, color: const Color(0xFFE64A19), unlocked: (s) => _i(s, 'streakBest') >= 14),
    BadgeDef(id: 'streak_30', emoji: '🌋', title: 'شهر من النار', desc: '٣٠ يوم متتالي', category: BadgeCategory.streak, color: const Color(0xFFD84315), unlocked: (s) => _i(s, 'streakBest') >= 30),
    BadgeDef(id: 'streak_100', emoji: '💯', title: 'المئة الذهبية', desc: '١٠٠ يوم متتالي', category: BadgeCategory.streak, color: const Color(0xFFFFD700), unlocked: (s) => _i(s, 'streakBest') >= 100),

    // ---- الكويزات ----
    BadgeDef(id: 'quiz_1', emoji: '🎯', title: 'أول اختبار', desc: 'حليت أول كويز', category: BadgeCategory.quiz, color: const Color(0xFF2E7D32), unlocked: (s) => _i(s, 'quizzesDone') >= 1),
    BadgeDef(id: 'quiz_10', emoji: '📚', title: 'مثابر', desc: '١٠ كويزات', category: BadgeCategory.quiz, color: const Color(0xFF1B5E20), unlocked: (s) => _i(s, 'quizzesDone') >= 10),
    BadgeDef(id: 'quiz_50', emoji: '🧠', title: 'آلة اختبارات', desc: '٥٠ كويز', category: BadgeCategory.quiz, color: const Color(0xFF004D40), unlocked: (s) => _i(s, 'quizzesDone') >= 50),
    BadgeDef(id: 'perfect_1', emoji: '⭐', title: 'علامة كاملة', desc: '١٠٠٪ بأي كويز', category: BadgeCategory.quiz, color: const Color(0xFFFFC107), unlocked: (s) => _i(s, 'perfectQuizzes') >= 1),
    BadgeDef(id: 'perfect_5', emoji: '🌟', title: 'دقّة عالية', desc: '٥ علامات كاملة', category: BadgeCategory.quiz, color: const Color(0xFFFFB300), unlocked: (s) => _i(s, 'perfectQuizzes') >= 5),
    BadgeDef(id: 'perfect_20', emoji: '💎', title: 'المثالي', desc: '٢٠ علامة كاملة', category: BadgeCategory.quiz, color: const Color(0xFF00B8D4), unlocked: (s) => _i(s, 'perfectQuizzes') >= 20),

    // ---- المحاضرات ----
    BadgeDef(id: 'lec_1', emoji: '▶️', title: 'أول محاضرة', desc: 'شفت أول محاضرة', category: BadgeCategory.diversity, color: const Color(0xFF16336B), unlocked: (s) => _i(s, 'lecturesWatched') >= 1),
    BadgeDef(id: 'lec_25', emoji: '🎬', title: 'مشاهد نهم', desc: '٢٥ محاضرة', category: BadgeCategory.diversity, color: const Color(0xFF6A1B9A), unlocked: (s) => _i(s, 'lecturesWatched') >= 25),
    BadgeDef(id: 'lec_100', emoji: '🏛️', title: 'مكتبة متحرّكة', desc: '١٠٠ محاضرة', category: BadgeCategory.diversity, color: const Color(0xFF4A148C), unlocked: (s) => _i(s, 'lecturesWatched') >= 100),

    // ---- النقاط ----
    BadgeDef(id: 'pts_100', emoji: '🥉', title: '١٠٠ نقطة', desc: 'وصلت ١٠٠ نقطة', category: BadgeCategory.points, color: const Color(0xFFCD7F32), unlocked: (s) => _i(s, 'points') >= 100),
    BadgeDef(id: 'pts_500', emoji: '🥈', title: '٥٠٠ نقطة', desc: 'وصلت ٥٠٠ نقطة', category: BadgeCategory.points, color: const Color(0xFFB0BEC5), unlocked: (s) => _i(s, 'points') >= 500),
    BadgeDef(id: 'pts_1000', emoji: '🥇', title: 'الألف', desc: 'وصلت ١٠٠٠ نقطة', category: BadgeCategory.points, color: const Color(0xFFFFD700), unlocked: (s) => _i(s, 'points') >= 1000),
    BadgeDef(id: 'pts_5000', emoji: '👑', title: 'إمبراطور النقاط', desc: 'وصلت ٥٠٠٠ نقطة', category: BadgeCategory.points, color: const Color(0xFF9C27B0), unlocked: (s) => _i(s, 'points') >= 5000),

    // ---- المستويات ----
    BadgeDef(id: 'lvl_5', emoji: '🌠', title: 'متفوّق', desc: 'وصلت المستوى ٥', category: BadgeCategory.level, color: const Color(0xFF3949AB), unlocked: (s) => _i(s, 'level') >= 5),
    BadgeDef(id: 'lvl_10', emoji: '🏆', title: 'أسطورة', desc: 'وصلت المستوى ١٠', category: BadgeCategory.level, color: const Color(0xFFFFD700), unlocked: (s) => _i(s, 'level') >= 10),

    // ---- الوقت ----
    BadgeDef(id: 'early_bird', emoji: '🌅', title: 'بومة الصباح', desc: 'درست قبل ٧ صباحاً', category: BadgeCategory.time, color: const Color(0xFFFF9800), unlocked: (s) => _b(s, 'flagEarlyBird')),
    BadgeDef(id: 'night_owl', emoji: '🦉', title: 'بومة الليل', desc: 'درست بعد منتصف الليل', category: BadgeCategory.time, color: const Color(0xFF283593), unlocked: (s) => _b(s, 'flagNightOwl')),
    BadgeDef(id: 'weekend', emoji: '📆', title: 'محارب العطلة', desc: 'درست بيوم عطلة', category: BadgeCategory.time, color: const Color(0xFF00897B), unlocked: (s) => _b(s, 'flagWeekend')),

    // ---- التنوّع ----
    BadgeDef(id: 'diverse_3', emoji: '🎨', title: 'متعدد المواهب', desc: '٣ مواد بيوم واحد', category: BadgeCategory.diversity, color: const Color(0xFF00ACC1), unlocked: (s) => _i(s, 'maxSubjectsInDay') >= 3),
    BadgeDef(id: 'diverse_5', emoji: '🌈', title: 'موسوعة', desc: '٥ مواد بيوم واحد', category: BadgeCategory.diversity, color: const Color(0xFFEC407A), unlocked: (s) => _i(s, 'maxSubjectsInDay') >= 5),

    // ---- التركيز (بومودورو) ----
    BadgeDef(id: 'focus_1', emoji: '🍅', title: 'أول تركيز', desc: 'أنجزت أول جلسة تركيز', category: BadgeCategory.time, color: const Color(0xFFE53935), unlocked: (s) => _i(s, 'focusSessions') >= 1),
    BadgeDef(id: 'focus_10', emoji: '🎯', title: 'مركّز', desc: '١٠ جلسات تركيز', category: BadgeCategory.time, color: const Color(0xFFD81B60), unlocked: (s) => _i(s, 'focusSessions') >= 10),
    BadgeDef(id: 'focus_50', emoji: '🧘', title: 'سيّد التركيز', desc: '٥٠ جلسة تركيز', category: BadgeCategory.time, color: const Color(0xFF8E24AA), unlocked: (s) => _i(s, 'focusSessions') >= 50),

    // ---- الهدف والتحدّي ----
    BadgeDef(id: 'goal_7', emoji: '✅', title: 'منضبط', desc: 'حقّقت الهدف ٧ أيام', category: BadgeCategory.streak, color: const Color(0xFF43A047), unlocked: (s) => _i(s, 'goalsHit') >= 7),
    BadgeDef(id: 'challenge_10', emoji: '⚡', title: 'صائد التحديات', desc: 'أنجزت ١٠ تحديات', category: BadgeCategory.quiz, color: const Color(0xFFFFA000), unlocked: (s) => _i(s, 'challengesDone') >= 10),

    // ---- اجتماعي ----
    BadgeDef(id: 'top10', emoji: '🔟', title: 'ضمن العشرة', desc: 'دخلت أفضل ١٠', category: BadgeCategory.social, color: const Color(0xFF5E35B1), unlocked: (s) => _i(s, 'bestRank') >= 1 && _i(s, 'bestRank') <= 10),
    BadgeDef(id: 'top3', emoji: '🏅', title: 'منصّة التتويج', desc: 'دخلت أفضل ٣', category: BadgeCategory.social, color: const Color(0xFFD81B60), unlocked: (s) => _i(s, 'bestRank') >= 1 && _i(s, 'bestRank') <= 3),
    BadgeDef(id: 'rank1', emoji: '👑', title: 'الأول', desc: 'صرت المركز الأول', category: BadgeCategory.social, color: const Color(0xFFFFD700), unlocked: (s) => _i(s, 'bestRank') == 1),
  ];

  static BadgeDef? byId(String id) {
    for (final b in all) {
      if (b.id == id) return b;
    }
    return null;
  }
}

// ===== مخزون العبارات التحفيزية (احتياطي + للتنويع) =====
class MotivationQuotes {
  MotivationQuotes._();

  /// عبارات عامة — يُختار منها حسب فهرس ثابت (يوم السنة) حتى ما تتكرر بسرعة
  static const List<String> general = [
    'النجاح مو صدفة، هو عرق وإصرار 💪',
    'كل صفحة تقراها اليوم تقرّبك خطوة من حلمك ✨',
    'ما تحتاج تكون مثالي، بس لا تتوقّف 🚀',
    'الوزاري امتحان أيام، بس نتيجته سنين — استثمر بنفسك 🎓',
    'الي يتعب اليوم، يرتاح بكرة 🌟',
    'ركّز على التقدّم مو الكمال 📈',
    'دقيقة دراسة الحين خير من ساعة ندم بعدين ⏳',
    'أنت أقوى من أي مادة صعبة 🦁',
    'الاستمرارية أهم من الشدّة — يوم بيوم 🔁',
    'حلمك يستاهل التعب — كمّل 💎',
    'كل خبير كان يوم مبتدئ، المهم تبدي 🌱',
    'العقل مثل العضلة، كل ما تدرّبه يقوى 🧠',
    'لا تقارن نفسك بغيرك، قارنها بنفسك امبارح 🪞',
    'الصبر مفتاح الفرج، والمذاكرة مفتاح النجاح 🔑',
    'خطوة صغيرة كل يوم تصير مسافة كبيرة بالشهر 👣',
  ];

  static String forDay(int dayOfYear) =>
      general[dayOfYear % general.length];
}
