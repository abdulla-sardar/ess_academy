import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/subject_weights.dart';
import '../../../services/firestore_service.dart';
import '../../../services/gamification_service.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final Color color;
  final String? quizId;
  final String? subject;
  final List<Map<String, dynamic>>? questions;

  const QuizScreen({
    super.key,
    required this.title,
    required this.color,
    this.quizId,
    this.subject,
    this.questions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _answered = false;
  int _score = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // إجابات المستخدم المؤقتة للسؤال الحالي
  int? _selectedIndex;          // mcq / truefalse
  final Set<int> _selectedMulti = {}; // multi
  final TextEditingController _textAnswer = TextEditingController();

  late final List<Map<String, dynamic>> _questions;

  static const List<Map<String, dynamic>> _demoQuestions = [
    {'type': 'mcq', 'q': 'ما هو ناتج 15 × 8؟', 'options': ['100', '120', '110', '130'], 'correct': 1, 'points': 1},
    {'type': 'truefalse', 'q': 'العدد 7 عدد أولي', 'options': ['صح', 'خطأ'], 'correct': 0, 'points': 1},
    {'type': 'mcq', 'q': 'الجذر التربيعي لـ 144؟', 'options': ['10', '14', '12', '16'], 'correct': 2, 'points': 1},
  ];

  int get _totalPoints => _questions.fold(0, (s, q) => s + ((q['points'] ?? 1) as int));

  @override
  void initState() {
    super.initState();
    final src = widget.questions ?? _demoQuestions;
    _questions = src.map((q) => Map<String, dynamic>.from(q)).toList();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _textAnswer.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _q => _questions[_currentIndex];
  String get _type => (_q['type'] ?? 'mcq').toString();

  // هل أجاب المستخدم على السؤال الحالي (حتى نفعّل زر التالي)
  bool get _hasAnswer {
    switch (_type) {
      case 'text': return _textAnswer.text.trim().isNotEmpty;
      case 'multi': return _selectedMulti.isNotEmpty;
      default: return _selectedIndex != null;
    }
  }

  void _checkAnswer() {
    if (_answered || !_hasAnswer) return;
    bool correct = false;
    final points = (_q['points'] ?? 1) as int;
    switch (_type) {
      case 'mcq':
      case 'truefalse':
        correct = _selectedIndex == (_q['correct'] ?? 0);
        break;
      case 'multi':
        final correctList = Set<int>.from((_q['correctList'] as List?)?.map((e) => e as int) ?? []);
        correct = _selectedMulti.length == correctList.length && _selectedMulti.containsAll(correctList);
        break;
      case 'text':
        final ans = (_q['answer'] ?? '').toString().trim().toLowerCase();
        correct = _textAnswer.text.trim().toLowerCase() == ans;
        break;
    }
    setState(() {
      _answered = true;
      if (correct) _score += points;
    });
  }

  Future<void> _next() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedIndex = null;
        _selectedMulti.clear();
        _textAnswer.clear();
      });
      _animController.reset();
      _animController.forward();
    } else {
      double weighted = 0;
      bool firstTime = true;
      ActivityResult? gami;
      if (widget.quizId != null && widget.subject != null) {
        weighted = SubjectWeights.pointsEarned(score: _score, total: _totalPoints, subject: widget.subject!);
        firstTime = await FirestoreService.submitQuizResult(
          quizId: widget.quizId!, subject: widget.subject!,
          score: _score, totalPoints: _totalPoints, weightedPoints: weighted);
        // التحفيز: نسجّل النشاط أول مرة فقط (حتى ما نكرر مكافأة XP عند الإعادة)
        if (firstTime) {
          gami = await GamificationService.recordActivity(
            type: 'quiz', subject: widget.subject!,
            quizScore: _score, quizTotal: _totalPoints);
        }
      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => QuizResultScreen(
        title: widget.title, score: _score, total: _totalPoints, color: widget.color,
        weightedPoints: weighted, alreadyDone: !firstTime, gami: gami)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_currentIndex + 1) / _questions.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          title: Text(widget.title),
          backgroundColor: widget.color,
          iconTheme: const IconThemeData(color: AppColors.white),
          titleTextStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(children: [
              Text('${_currentIndex + 1}/${_questions.length}',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: widget.color)),
              const SizedBox(width: 12),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: AppColors.divider, color: widget.color))),
            ]),
            const SizedBox(height: 20),
            Expanded(child: FadeTransition(
              opacity: _fadeAnim,
              child: ListView(children: [
                // بطاقة السؤال
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [widget.color, widget.color.withValues(alpha: 0.8)]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))]),
                  child: Column(children: [
                    // نوع السؤال
                    Align(alignment: Alignment.centerRight, child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                      child: Text(_typeLabel(), style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)))),
                    const SizedBox(height: 10),
                    Text((_q['q'] ?? _q['question'] ?? '').toString(),
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white),
                      textAlign: TextAlign.center),
                  ]),
                ),
                // صورة السؤال
                if (_q['image'] != null) ...[
                  const SizedBox(height: 14),
                  ClipRRect(borderRadius: BorderRadius.circular(16),
                    child: Image.network(_q['image'].toString(), fit: BoxFit.contain,
                      loadingBuilder: (c, child, p) => p == null ? child : Container(
                        height: 160, alignment: Alignment.center,
                        child: const CircularProgressIndicator(color: Color(0xFF16336B))),
                      errorBuilder: (c, e, s) => const SizedBox.shrink())),
                ],
                const SizedBox(height: 20),
                // المحتوى حسب النوع
                _buildAnswerArea(isDark),
              ]),
            )),
            // الزر
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: !_hasAnswer ? null : (_answered ? _next : _checkAnswer),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.color, disabledBackgroundColor: AppColors.divider,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
                child: Text(
                  !_answered ? 'تأكيد الإجابة'
                    : (_currentIndex < _questions.length - 1 ? 'السؤال التالي ←' : 'إنهاء الاختبار'),
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  String _typeLabel() {
    switch (_type) {
      case 'truefalse': return 'صح أو خطأ';
      case 'text': return 'إجابة نصية';
      case 'multi': return 'اختر كل الصحيح';
      default: return 'اختر إجابة';
    }
  }

  Widget _buildAnswerArea(bool isDark) {
    if (_type == 'text') return _textArea(isDark);
    // mcq / truefalse / multi → خيارات
    final options = (_q['options'] as List?) ?? [];
    final multi = _type == 'multi';
    return Column(children: List.generate(options.length, (i) => _optionTile(i, options[i].toString(), isDark, multi)));
  }

  Widget _textArea(bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final correctAns = (_q['answer'] ?? '').toString();
    final userCorrect = _answered && _textAnswer.text.trim().toLowerCase() == correctAns.trim().toLowerCase();
    return Column(children: [
      TextField(
        controller: _textAnswer, enabled: !_answered, textAlign: TextAlign.right,
        onChanged: (_) => setState(() {}),
        style: TextStyle(fontFamily: 'Cairo', fontSize: 15, color: textColor),
        decoration: InputDecoration(
          hintText: 'اكتب جوابك هنا...', hintStyle: const TextStyle(fontFamily: 'Cairo'),
          filled: true, fillColor: isDark ? AppColors.darkSurface : Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: widget.color.withValues(alpha: 0.3)))),
      ),
      if (_answered) ...[
        const SizedBox(height: 12),
        Container(
          width: double.infinity, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: (userCorrect ? AppColors.success : AppColors.error).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(userCorrect ? Icons.check_circle : Icons.cancel, color: userCorrect ? AppColors.success : AppColors.error, size: 18),
              const SizedBox(width: 6),
              Text(userCorrect ? 'إجابة صحيحة' : 'إجابة خاطئة',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: userCorrect ? AppColors.success : AppColors.error)),
            ]),
            if (!userCorrect) ...[
              const SizedBox(height: 4),
              Text('الجواب الصحيح: $correctAns', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor)),
            ],
          ]),
        ),
      ],
    ]);
  }

  Widget _optionTile(int index, String option, bool isDark, bool multi) {
    final labels = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];
    Color bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    Color borderColor = isDark ? Colors.white12 : AppColors.divider;
    Color textColor = isDark ? Colors.white : AppColors.textPrimary;
    IconData? trailingIcon;

    final correctList = Set<int>.from((_q['correctList'] as List?)?.map((e) => e as int) ?? []);
    final correctSingle = (_q['correct'] ?? 0) as int;
    final isSelected = multi ? _selectedMulti.contains(index) : _selectedIndex == index;

    if (_answered) {
      final isCorrectOption = multi ? correctList.contains(index) : index == correctSingle;
      if (isCorrectOption) {
        bgColor = AppColors.successLight; borderColor = AppColors.success; textColor = AppColors.success;
        trailingIcon = Icons.check_circle;
      } else if (isSelected) {
        bgColor = AppColors.errorLight; borderColor = AppColors.error; textColor = AppColors.error;
        trailingIcon = Icons.cancel;
      }
    } else if (isSelected) {
      bgColor = widget.color.withValues(alpha: 0.1); borderColor = widget.color; textColor = widget.color;
    }

    return GestureDetector(
      onTap: _answered ? null : () => setState(() {
        if (multi) {
          if (_selectedMulti.contains(index)) { _selectedMulti.remove(index); } else { _selectedMulti.add(index); }
        } else {
          _selectedIndex = index;
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5)),
        child: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: _answered && (multi ? correctList.contains(index) : index == correctSingle) ? AppColors.success
                : _answered && isSelected ? AppColors.error
                : isSelected ? widget.color : widget.color.withValues(alpha: 0.1),
              borderRadius: multi ? BorderRadius.circular(8) : null,
              shape: multi ? BoxShape.rectangle : BoxShape.circle),
            child: Center(child: Text(labels[index],
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700,
                color: (_answered || isSelected) ? AppColors.white : widget.color))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(option, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w600, color: textColor))),
          if (trailingIcon != null) Icon(trailingIcon, color: textColor, size: 22),
        ]),
      ),
    );
  }
}
