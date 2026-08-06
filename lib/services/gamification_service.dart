import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'auth_service.dart';
import '../core/constants/gamification_data.dart';

/// نتيجة تسجيل نشاط — تُستخدم لإظهار مكافآت فورية للطالب
class ActivityResult {
  final int xpGained;
  final int streak;
  final int level;
  final bool leveledUp;
  final bool goalJustDone;
  final bool challengeJustDone;
  final List<BadgeDef> newBadges;
  const ActivityResult({
    this.xpGained = 0,
    this.streak = 0,
    this.level = 1,
    this.leveledUp = false,
    this.goalJustDone = false,
    this.challengeJustDone = false,
    this.newBadges = const [],
  });
}

/// حالة التحفيز الكاملة — تُقرأ بالرئيسية/شاشة الإنجازات
class GamiState {
  final int xp;
  final int level;
  final String levelTitle;
  final double levelProgress; // 0..1
  final bool isMaxLevel;
  final int streak;
  final int bestStreak;
  final int freezes;
  final int dailyTarget;
  final int dailyProgress;
  final bool dailyDone;
  final List<String> unlockedBadges;
  final Map<String, dynamic>? challenge;
  final String smartMessage;
  const GamiState({
    required this.xp,
    required this.level,
    required this.levelTitle,
    required this.levelProgress,
    required this.isMaxLevel,
    required this.streak,
    required this.bestStreak,
    required this.freezes,
    required this.dailyTarget,
    required this.dailyProgress,
    required this.dailyDone,
    required this.unlockedBadges,
    required this.challenge,
    required this.smartMessage,
  });
}

/// محرّك التحفيز: سلسلة ذكية + XP/مستويات + هدف متكيّف + أوسمة + تحديات + رسائل ذكية
class GamificationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===== أدوات التاريخ =====
  static String _ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime _parse(String s) {
    final p = s.split('-');
    return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  static int _daysBetween(String a, String b) =>
      _parse(b).difference(_parse(a)).inDays;

  static int _dayOfYear(DateTime d) =>
      d.difference(DateTime(d.year, 1, 1)).inDays;

  // ===== تسجيل نشاط (يُستدعى عند مشاهدة محاضرة / حل كويز) =====
  /// type: 'lecture' | 'pdf' | 'quiz'
  static Future<ActivityResult> recordActivity({
    required String type,
    String subject = '',
    int quizScore = 0,
    int quizTotal = 0,
  }) async {
    final user = AuthService.currentUser;
    if (user == null) return const ActivityResult();

    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();
    final data = snap.data() ?? {};

    final now = DateTime.now();
    final today = _ymd(now);

    // ---- السلسلة (مع التجميد) ----
    final lastDate = data['streakLastDate'] as String?;
    int streak = (data['streakCount'] ?? 0) as int;
    int best = (data['streakBest'] ?? 0) as int;
    int freezes = (data['streakFreezes'] ?? 2) as int;
    if (lastDate == null) {
      streak = 1;
    } else if (lastDate != today) {
      final diff = _daysBetween(lastDate, today);
      if (diff == 1) {
        streak += 1; // يوم تالي مباشرة
      } else if (diff == 2 && freezes > 0) {
        freezes -= 1; // تجميد يغطّي يوم واحد فايت
        streak += 1;
      } else {
        streak = 1; // انكسرت
      }
    }
    if (streak > best) best = streak;

    // ---- الهدف اليومي (تصفير + تكيّف عند يوم جديد) ----
    final goalDate = data['dailyGoalDate'] as String?;
    int target = (data['dailyGoalTarget'] ?? 30) as int;
    int progress = (data['dailyGoalProgress'] ?? 0) as int;
    int goalsHit = (data['goalsHit'] ?? 0) as int;
    bool goalAwarded = data['dailyGoalDoneAwarded'] == true;
    if (goalDate != today) {
      if (goalDate != null) {
        // تكيّف: لو حقّق أمس نرفع الهدف، لو كافح ننزّله
        if (progress >= target) {
          target = (target + 10).clamp(20, 80);
        } else if (progress < target / 2) {
          target = (target - 10).clamp(20, 80);
        }
      }
      progress = 0;
      goalAwarded = false;
    }

    // ---- عدّادات ----
    int xp = (data['xp'] ?? 0) as int;
    final oldLevel = GameLevels.levelFromXp(xp);
    int lecturesWatched = (data['lecturesWatched'] ?? 0) as int;
    int quizzesDone = (data['quizzesDone'] ?? 0) as int;
    int perfectQuizzes = (data['perfectQuizzes'] ?? 0) as int;
    int challengesDone = (data['challengesDone'] ?? 0) as int;
    int focusSessions = (data['focusSessions'] ?? 0) as int;

    int gained = 0;
    if (type == 'lecture') {
      gained += XpRewards.watchLecture;
      lecturesWatched += 1;
    } else if (type == 'pdf') {
      gained += XpRewards.openPdf;
      lecturesWatched += 1;
    } else if (type == 'quiz') {
      gained += XpRewards.solveQuiz;
      quizzesDone += 1;
      if (quizTotal > 0 && quizScore >= quizTotal) {
        gained += XpRewards.perfectQuiz;
        perfectQuizzes += 1;
      }
    } else if (type == 'focus') {
      gained += XpRewards.focusSession;
      focusSessions += 1;
    }
    xp += gained;
    progress += gained;

    // إكمال الهدف اليومي (مكافأة مرة وحدة)
    bool goalJustDone = false;
    if (!goalAwarded && progress >= target) {
      goalAwarded = true;
      goalsHit += 1;
      goalJustDone = true;
      xp += XpRewards.dailyGoalDone;
    }

    // ---- التنوّع (مواد اليوم) ----
    final tsDate = data['todaySubjectsDate'] as String?;
    List<String> todaySubjects = (tsDate == today)
        ? List<String>.from(data['todaySubjects'] ?? [])
        : [];
    if (subject.isNotEmpty && !todaySubjects.contains(subject)) {
      todaySubjects.add(subject);
    }
    int maxSubjectsInDay = (data['maxSubjectsInDay'] ?? 0) as int;
    if (todaySubjects.length > maxSubjectsInDay) {
      maxSubjectsInDay = todaySubjects.length;
    }

    // ---- أعلام الوقت ----
    final hour = now.hour;
    final weekday = now.weekday; // الجمعة=5، السبت=6
    final flagEarlyBird = data['flagEarlyBird'] == true || hour < 7;
    final flagNightOwl = data['flagNightOwl'] == true || hour < 4;
    final flagWeekend = data['flagWeekend'] == true || weekday == 5 || weekday == 6;

    // ---- التحدّي اليومي (توليد/تقدّم) ----
    final challenge = _ensureChallenge(data, today, subject: subject);
    bool challengeJustDone = false;
    if (challenge != null && challenge['done'] != true) {
      final ct = challenge['type'];
      final cSubject = (challenge['subject'] ?? '').toString();
      int cProg = (challenge['progress'] ?? 0) as int;
      if (ct == 'lecture' && (type == 'lecture' || type == 'pdf')) {
        cProg += 1;
      } else if (ct == 'quiz' && type == 'quiz') {
        cProg += 1;
      } else if (ct == 'subject_quiz' && type == 'quiz' && subject == cSubject) {
        cProg += 1;
      } else if (ct == 'xp') {
        cProg = progress; // تقدّم XP اليوم
      }
      challenge['progress'] = cProg;
      if (cProg >= (challenge['target'] ?? 1)) {
        challenge['done'] = true;
        challengesDone += 1;
        challengeJustDone = true;
        xp += XpRewards.challengeDone;
      }
    }

    final newLevel = GameLevels.levelFromXp(xp);

    // ---- تقييم الأوسمة ----
    final stats = {
      'streakBest': best,
      'quizzesDone': quizzesDone,
      'perfectQuizzes': perfectQuizzes,
      'lecturesWatched': lecturesWatched,
      'points': ((data['points'] ?? 0) as num).toInt(),
      'level': newLevel,
      'flagEarlyBird': flagEarlyBird,
      'flagNightOwl': flagNightOwl,
      'flagWeekend': flagWeekend,
      'maxSubjectsInDay': maxSubjectsInDay,
      'goalsHit': goalsHit,
      'challengesDone': challengesDone,
      'focusSessions': focusSessions,
      'bestRank': (data['bestRank'] ?? 0) as int,
    };
    final unlocked = List<String>.from(data['badges'] ?? []);
    final newBadges = <BadgeDef>[];
    for (final b in GameBadges.all) {
      if (!unlocked.contains(b.id) && b.unlocked(stats)) {
        unlocked.add(b.id);
        newBadges.add(b);
      }
    }

    // ---- الكتابة ----
    await ref.set({
      'xp': xp,
      'streakCount': streak,
      'streakBest': best,
      'streakLastDate': today,
      'streakFreezes': freezes,
      'dailyGoalDate': today,
      'dailyGoalTarget': target,
      'dailyGoalProgress': progress,
      'dailyGoalDoneAwarded': goalAwarded,
      'goalsHit': goalsHit,
      'lecturesWatched': lecturesWatched,
      'quizzesDone': quizzesDone,
      'perfectQuizzes': perfectQuizzes,
      'challengesDone': challengesDone,
      'focusSessions': focusSessions,
      'todaySubjects': todaySubjects,
      'todaySubjectsDate': today,
      'maxSubjectsInDay': maxSubjectsInDay,
      'flagEarlyBird': flagEarlyBird,
      'flagNightOwl': flagNightOwl,
      'flagWeekend': flagWeekend,
      'badges': unlocked,
      'todayChallenge': challenge,
    }, SetOptions(merge: true));

    return ActivityResult(
      xpGained: gained,
      streak: streak,
      level: newLevel,
      leveledUp: newLevel > oldLevel,
      goalJustDone: goalJustDone,
      challengeJustDone: challengeJustDone,
      newBadges: newBadges,
    );
  }

  // ===== توليد التحدّي اليومي =====
  static Map<String, dynamic>? _ensureChallenge(
      Map<String, dynamic> data, String today, {String subject = ''}) {
    final existing = data['todayChallenge'] as Map?;
    if (existing != null && existing['date'] == today) {
      return Map<String, dynamic>.from(existing);
    }
    // مادة ضعيفة (أقل نقاط) لتخصيص التحدّي
    String weak = '';
    final sp = (data['subjectPoints'] as Map?) ?? {};
    if (sp.isNotEmpty) {
      num lowest = double.infinity;
      sp.forEach((k, v) {
        final val = (v ?? 0) as num;
        if (val < lowest) { lowest = val; weak = k.toString(); }
      });
    } else if (subject.isNotEmpty) {
      weak = subject;
    }

    // مجموعة قوالب — نختار حسب يوم السنة
    final dayIdx = _dayOfYear(DateTime.now());
    final templates = <Map<String, dynamic>>[
      {'type': 'quiz', 'target': 1, 'text': 'حل كويز واحد اليوم 🎯'},
      {'type': 'lecture', 'target': 2, 'text': 'شوف محاضرتين اليوم 🎬'},
      {'type': 'xp', 'target': 40, 'text': 'اجمع ٤٠ نقطة خبرة اليوم ⚡'},
      if (weak.isNotEmpty)
        {'type': 'subject_quiz', 'subject': weak, 'target': 1, 'text': 'قوّي نقطة ضعفك: حل كويز بـ$weak 💪'},
    ];
    final chosen = Map<String, dynamic>.from(templates[dayIdx % templates.length]);
    chosen['date'] = today;
    chosen['progress'] = 0;
    chosen['done'] = false;
    chosen['id'] = 'ch_$today';
    return chosen;
  }

  // ===== قراءة حالة التحفيز للعرض =====
  static Future<GamiState> load() async {
    final user = AuthService.currentUser;
    final empty = _emptyState();
    if (user == null) return empty;
    try {
      final snap = await _db.collection('users').doc(user.uid).get();
      final data = snap.data() ?? {};
      final today = _ymd(DateTime.now());

      final xp = (data['xp'] ?? 0) as int;
      final level = GameLevels.levelFromXp(xp);

      // السلسلة قد تكون "منتهية" لو فات يومين بدون تجميد — نعرضها كما هي بآخر تحديث
      final streak = (data['streakCount'] ?? 0) as int;

      // الهدف اليومي (لو يوم جديد ما سجّل نشاط بعد، نعرض هدف اليوم فارغ)
      final goalDate = data['dailyGoalDate'] as String?;
      final target = (data['dailyGoalTarget'] ?? 30) as int;
      final progress = (goalDate == today) ? (data['dailyGoalProgress'] ?? 0) as int : 0;
      final dailyDone = (goalDate == today) && (data['dailyGoalDoneAwarded'] == true);

      // التحدّي
      final challenge = _ensureChallenge(data, today);

      // الرسالة: نفضّل رسالة الـ AI ليوم اليوم إن وُجدت، وإلا قواعد + نولّد بالخلفية
      String msg;
      final aiDate = data['aiMessageDate'] as String?;
      final aiMsg = (data['aiMessage'] ?? '').toString();
      if (aiDate == today && aiMsg.isNotEmpty) {
        msg = aiMsg;
      } else {
        msg = _smartMessage(data, today);
        _refreshAiMessage(data, today); // fire-and-forget — تجهز لفتحة اليوم الجاية
      }

      return GamiState(
        xp: xp,
        level: level,
        levelTitle: GameLevels.titleFor(level),
        levelProgress: GameLevels.progress(xp),
        isMaxLevel: GameLevels.isMax(level),
        streak: streak,
        bestStreak: (data['streakBest'] ?? 0) as int,
        freezes: (data['streakFreezes'] ?? 2) as int,
        dailyTarget: target,
        dailyProgress: progress,
        dailyDone: dailyDone,
        unlockedBadges: List<String>.from(data['badges'] ?? []),
        challenge: challenge,
        smartMessage: msg,
      );
    } catch (_) {
      return empty;
    }
  }

  static GamiState _emptyState() => GamiState(
        xp: 0, level: 1, levelTitle: GameLevels.titleFor(1), levelProgress: 0,
        isMaxLevel: false, streak: 0, bestStreak: 0, freezes: 2,
        dailyTarget: 30, dailyProgress: 0, dailyDone: false,
        unlockedBadges: const [], challenge: null,
        smartMessage: MotivationQuotes.forDay(_dayOfYear(DateTime.now())),
      );

  /// تحديث أفضل مرتبة (يُستدعى من شاشة المراتب لتفعيل الأوسمة الاجتماعية)
  static Future<void> updateBestRank(int rank) async {
    final user = AuthService.currentUser;
    if (user == null || rank <= 0) return;
    try {
      final ref = _db.collection('users').doc(user.uid);
      final snap = await ref.get();
      final data = snap.data() ?? {};
      final prev = (data['bestRank'] ?? 0) as int;
      if (prev != 0 && prev <= rank) return; // عندنا أفضل
      final unlocked = List<String>.from(data['badges'] ?? []);
      final stats = {
        'streakBest': (data['streakBest'] ?? 0) as int,
        'quizzesDone': (data['quizzesDone'] ?? 0) as int,
        'perfectQuizzes': (data['perfectQuizzes'] ?? 0) as int,
        'lecturesWatched': (data['lecturesWatched'] ?? 0) as int,
        'points': ((data['points'] ?? 0) as num).toInt(),
        'level': GameLevels.levelFromXp((data['xp'] ?? 0) as int),
        'flagEarlyBird': data['flagEarlyBird'] == true,
        'flagNightOwl': data['flagNightOwl'] == true,
        'flagWeekend': data['flagWeekend'] == true,
        'maxSubjectsInDay': (data['maxSubjectsInDay'] ?? 0) as int,
        'goalsHit': (data['goalsHit'] ?? 0) as int,
        'challengesDone': (data['challengesDone'] ?? 0) as int,
        'bestRank': rank,
      };
      for (final b in GameBadges.all) {
        if (!unlocked.contains(b.id) && b.unlocked(stats)) unlocked.add(b.id);
      }
      await ref.set({'bestRank': rank, 'badges': unlocked}, SetOptions(merge: true));
    } catch (_) {}
  }

  // ===== رسالة الـ AI (Cloud Function → Claude) =====
  /// يولّد رسالة تحفيزية بالـ AI ويخزّنها بوثيقة المستخدم (مرة باليوم).
  /// fire-and-forget: لو فشل أو ماكو نت، التطبيق يبقى يستعمل رسالة القواعد.
  static Future<void> _refreshAiMessage(Map<String, dynamic> data, String today) async {
    final user = AuthService.currentUser;
    if (user == null) return;
    try {
      // أضعف مادة (أقل نقاط)
      String weak = '';
      final sp = (data['subjectPoints'] as Map?) ?? {};
      if (sp.isNotEmpty) {
        num lowest = double.infinity;
        sp.forEach((k, v) {
          final val = (v ?? 0) as num;
          if (val < lowest) { lowest = val; weak = k.toString(); }
        });
      }
      final level = GameLevels.levelFromXp((data['xp'] ?? 0) as int);
      final functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
      final res = await functions.httpsCallable('aiMotivation').call({
        'name': data['name'] ?? '',
        'streak': data['streakCount'] ?? 0,
        'level': level,
        'levelTitle': GameLevels.titleFor(level),
        'weakSubject': weak,
        'branch': data['branch'] ?? '',
      });
      final msg = ((res.data as Map?)?['message'] ?? '').toString().trim();
      if (msg.isNotEmpty) {
        await _db.collection('users').doc(user.uid).set({
          'aiMessage': msg,
          'aiMessageDate': today,
        }, SetOptions(merge: true));
      }
    } catch (_) {/* صامت — نعتمد على رسالة القواعد */}
  }

  // ===== محرّك الرسالة الذكية (قواعد بالأولوية) =====
  static String _smartMessage(Map<String, dynamic> data, String today) {
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12
        ? 'صباح الخير ☀️'
        : (hour < 18 ? 'مساء الخير 🌤️' : 'مساء الخير 🌙');

    final lastDate = data['streakLastDate'] as String?;
    final streak = (data['streakCount'] ?? 0) as int;

    // أولوية ١: السلسلة بخطر (آخر نشاط أمس وما دخل اليوم)
    if (lastDate != null && lastDate != today) {
      final diff = _daysBetween(lastDate, today);
      if (diff == 1 && streak >= 2) {
        return '$greeting — سلسلتك $streak أيام 🔥 ادخل وذاكر اليوم لا تنكسر!';
      }
      if (diff >= 2) {
        return '$greeting — اشتقنالك! 👋 صار $diff يوم ما دخلت، نرجع نبدي من اليوم؟';
      }
    }

    // أولوية ٢: عنده سلسلة فعّالة اليوم
    if (lastDate == today && streak >= 3) {
      return '$greeting — ماشي بثبات! سلسلتك $streak أيام 🔥 كمّل!';
    }

    // أولوية ٣: مادة ضعيفة
    final sp = (data['subjectPoints'] as Map?) ?? {};
    if (sp.isNotEmpty) {
      String weak = '';
      num lowest = double.infinity;
      sp.forEach((k, v) {
        final val = (v ?? 0) as num;
        if (val < lowest) { lowest = val; weak = k.toString(); }
      });
      if (weak.isNotEmpty && lowest < 50) {
        return '$greeting — شكلك تحتاج تقوّي $weak شوية 💪 نبدي بيها اليوم؟';
      }
    }

    // أولوية ٤: عبارة عامة (تتغير كل يوم)
    return '$greeting — ${MotivationQuotes.forDay(_dayOfYear(now))}';
  }
}
