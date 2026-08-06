import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/gamification_service.dart';

enum _Phase { focus, shortBreak, longBreak }

/// مؤقّت بومودورو — جلسات تركيز ٢٥ دقيقة + استراحات، مربوطة بنقاط الخبرة
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  Timer? _timer;
  _Phase _phase = _Phase.focus;
  bool _running = false;

  int _focusMinutes = 25; // قابل للتغيير قبل البدء
  static const int _shortBreakMin = 5;
  static const int _longBreakMin = 15;

  late int _remaining; // ثواني
  int _completedFocus = 0; // جلسات التركيز المكتملة هذه الجلسة

  @override
  void initState() {
    super.initState();
    _remaining = _focusMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  int get _phaseTotal {
    switch (_phase) {
      case _Phase.focus: return _focusMinutes * 60;
      case _Phase.shortBreak: return _shortBreakMin * 60;
      case _Phase.longBreak: return _longBreakMin * 60;
    }
  }

  Color get _phaseColor {
    switch (_phase) {
      case _Phase.focus: return const Color(0xFF16336B);
      case _Phase.shortBreak: return const Color(0xFF06B6D4);
      case _Phase.longBreak: return const Color(0xFF00897B);
    }
  }

  String get _phaseLabel {
    switch (_phase) {
      case _Phase.focus: return 'وقت التركيز 🍅';
      case _Phase.shortBreak: return 'استراحة قصيرة ☕';
      case _Phase.longBreak: return 'استراحة طويلة 🌟';
    }
  }

  void _start() {
    if (_running) return;
    setState(() => _running = true);
    WakelockPlus.enable();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining > 0) {
        setState(() => _remaining--);
      } else {
        _onPhaseEnd();
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    WakelockPlus.disable();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    WakelockPlus.disable();
    setState(() {
      _running = false;
      _remaining = _phaseTotal;
    });
  }

  void _skip() {
    _timer?.cancel();
    _goToNextPhase(awardFocus: false);
  }

  Future<void> _onPhaseEnd() async {
    _timer?.cancel();
    WakelockPlus.disable();
    HapticFeedback.heavyImpact();
    final wasFocus = _phase == _Phase.focus;
    _goToNextPhase(awardFocus: wasFocus);
    if (wasFocus) {
      await _awardFocus();
    }
  }

  void _goToNextPhase({required bool awardFocus}) {
    setState(() {
      _running = false;
      if (_phase == _Phase.focus) {
        if (awardFocus) _completedFocus++;
        // كل ٤ جلسات تركيز → استراحة طويلة
        _phase = (_completedFocus % 4 == 0 && _completedFocus > 0)
            ? _Phase.longBreak
            : _Phase.shortBreak;
      } else {
        _phase = _Phase.focus;
      }
      _remaining = _phaseTotal;
    });
  }

  Future<void> _awardFocus() async {
    try {
      final res = await GamificationService.recordActivity(type: 'focus');
      if (!mounted) return;
      final chips = <String>['+${res.xpGained} XP'];
      if (res.streak > 0) chips.add('سلسلة ${res.streak} 🔥');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Text('أحسنت! خلّصت جلسة تركيز 🍅  •  ${chips.join('  •  ')}',
            style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        ),
        backgroundColor: const Color(0xFF16336B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ));
      if (res.newBadges.isNotEmpty && mounted) {
        _showBadgeUnlocked(res.newBadges.first.emoji, res.newBadges.first.title);
      }
    } catch (_) {}
  }

  void _showBadgeUnlocked(String emoji, String title) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 10),
          const Text('وسام جديد! 🏅', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Color(0xFF16336B), fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800)),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('رائع', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w800)))],
      ),
    ));
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final color = _phaseColor;
    final progress = _phaseTotal == 0 ? 0.0 : _remaining / _phaseTotal;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          title: const Text('مؤقّت التركيز', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              // عنوان الطور
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(_phaseLabel, style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: color)),
              ),
              const SizedBox(height: 36),
              // دائرة العدّ التنازلي
              SizedBox(
                width: 260, height: 260,
                child: Stack(alignment: Alignment.center, children: [
                  SizedBox(
                    width: 260, height: 260,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 14,
                      backgroundColor: color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation(color),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_fmt(_remaining),
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 56, fontWeight: FontWeight.w800, color: textColor)),
                    const SizedBox(height: 4),
                    Text('جلسات اليوم: $_completedFocus',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withValues(alpha: 0.5))),
                  ]),
                ]),
              ),
              const SizedBox(height: 28),
              // اختيار مدة التركيز (قبل البدء فقط، وبطور التركيز)
              if (!_running && _phase == _Phase.focus)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _durChip(15), const SizedBox(width: 8),
                  _durChip(25), const SizedBox(width: 8),
                  _durChip(50),
                ]),
              const Spacer(),
              // أزرار التحكم
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _circleBtn(Icons.refresh, 'إعادة', _reset, color, isDark, filled: false),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: _running ? _pause : _start,
                  child: Container(
                    width: 84, height: 84,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 6))]),
                    child: Icon(_running ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 44),
                  ),
                ),
                const SizedBox(width: 20),
                _circleBtn(Icons.skip_next, 'تخطّي', _skip, color, isDark, filled: false),
              ]),
              const SizedBox(height: 30),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _durChip(int minutes) {
    final selected = _focusMinutes == minutes;
    final color = _phaseColor;
    return GestureDetector(
      onTap: () => setState(() { _focusMinutes = minutes; _remaining = _phaseTotal; }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? LinearGradient(colors: [color, color.withValues(alpha: 0.7)]) : null,
          color: selected ? null : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text('$minutes د', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700,
          color: selected ? Colors.white : color)),
      ),
    );
  }

  Widget _circleBtn(IconData icon, String label, VoidCallback onTap, Color color, bool isDark, {bool filled = true}) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : color).withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: (isDark ? Colors.white : color).withValues(alpha: 0.7))),
    ]);
  }
}
