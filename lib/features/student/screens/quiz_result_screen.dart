import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/gamification_service.dart';

class QuizResultScreen extends StatefulWidget {
  final String title;
  final int score;
  final int total;
  final Color color;
  final double weightedPoints;
  final bool alreadyDone;
  final ActivityResult? gami;

  const QuizResultScreen({super.key, required this.title, required this.score, required this.total, required this.color, this.weightedPoints = 0, this.alreadyDone = false, this.gami});

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _progressAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (widget.score / widget.total * 100).round();
    final passed = percentage >= 60;
    final statusColor = percentage >= 90 ? AppColors.success : percentage >= 60 ? AppColors.warning : AppColors.error;
    final statusText = percentage >= 90 ? 'ممتاز! 🌟' : percentage >= 75 ? 'جيد جداً! 👏' : percentage >= 60 ? 'ناجح ✅' : 'راسب ❌';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Result Circle
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 160, height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [statusColor, statusColor.withValues(alpha: 0.7)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    boxShadow: [BoxShadow(color: statusColor.withValues(alpha: 0.35), blurRadius: 30, spreadRadius: 5)],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$percentage%',
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 42, fontWeight: FontWeight.w700, color: AppColors.white)),
                      Text(statusText,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, color: AppColors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              Text(widget.title, style: AppTextStyles.headlineLarge, textAlign: TextAlign.center),
              if (widget.weightedPoints > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
                    borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    widget.alreadyDone
                      ? 'حليت هذا الكويز قبل (النقاط محفوظة)'
                      : '+${widget.weightedPoints.toStringAsFixed(1)} نقطة 🎉',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
              ],

              if (widget.gami != null && (widget.gami!.xpGained > 0 || widget.gami!.newBadges.isNotEmpty)) ...[
                const SizedBox(height: 14),
                _buildGamiRewards(widget.gami!),
              ],

              const SizedBox(height: 24),

              // Stats Cards
              Row(children: [
                _ResultCard(label: 'الإجابات الصحيحة', value: '${widget.score}', color: AppColors.success, icon: Icons.check_circle),
                const SizedBox(width: 12),
                _ResultCard(label: 'الإجابات الخاطئة', value: '${widget.total - widget.score}', color: AppColors.error, icon: Icons.cancel),
                const SizedBox(width: 12),
                _ResultCard(label: 'المجموع', value: '${widget.total}', color: widget.color, icon: Icons.quiz),
              ]),
              const SizedBox(height: 24),

              // Progress Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)]),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('درجتك', style: AppTextStyles.headlineSmall),
                    Text('$percentage / 100', style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: statusColor)),
                  ]),
                  const SizedBox(height: 10),
                  AnimatedBuilder(
                    animation: _progressAnim,
                    builder: (context, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _progressAnim.value * widget.score / widget.total,
                        minHeight: 12,
                        backgroundColor: AppColors.divider,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(passed ? 'لقد اجتزت الاختبار بنجاح!' : 'حاول مرة أخرى للنجاح',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: statusColor, fontWeight: FontWeight.w600)),
                ]),
              ),

              const Spacer(),

              // Buttons
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.color,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('العودة للرئيسية',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: widget.color, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('مراجعة الإجابات',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: widget.color)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGamiRewards(ActivityResult g) {
    final chips = <Widget>[];
    if (g.xpGained > 0) chips.add(_rewardChip('+${g.xpGained} XP', Icons.bolt, const Color(0xFF16336B)));
    if (g.streak > 0) chips.add(_rewardChip('سلسلة ${g.streak} 🔥', Icons.local_fire_department, const Color(0xFFFF5722)));
    if (g.goalJustDone) chips.add(_rewardChip('الهدف اليومي ✓', Icons.flag, const Color(0xFF43A047)));
    if (g.challengeJustDone) chips.add(_rewardChip('تحدّي مُنجز ⚡', Icons.emoji_events, const Color(0xFFFFA000)));

    return Column(children: [
      if (g.leveledUp)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
            borderRadius: BorderRadius.circular(14)),
          child: Text('🎉 ترقّيت للمستوى ${g.level}!', textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
        ),
      if (chips.isNotEmpty)
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: chips),
      if (g.newBadges.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text('وسام جديد! 🏅', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: widget.color)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center,
          children: g.newBadges.map((b) => Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(color: b.color.withValues(alpha: 0.15), shape: BoxShape.circle,
                border: Border.all(color: b.color.withValues(alpha: 0.5), width: 2)),
              child: Center(child: Text(b.emoji, style: const TextStyle(fontSize: 24))),
            ),
            const SizedBox(height: 2),
            SizedBox(width: 64, child: Text(b.title, textAlign: TextAlign.center, maxLines: 2,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 9, fontWeight: FontWeight.w700, color: b.color))),
          ])).toList()),
      ],
    ]);
  }

  Widget _rewardChip(String label, IconData icon, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: color),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: color)),
    ]),
  );
}

class _ResultCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _ResultCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 8)]),
        child: Column(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}
