import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/gamification_data.dart';
import '../../../services/gamification_service.dart';

/// شاشة التحفيز الكاملة: المستوى + السلسلة + الهدف + التحدّي + كل الأوسمة
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  late Future<GamiState> _future;

  @override
  void initState() {
    super.initState();
    _future = GamificationService.load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          title: const Text('إنجازاتي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          flexibleSpace: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]))),
          foregroundColor: Colors.white, elevation: 0,
        ),
        body: FutureBuilder<GamiState>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF16336B)));
            }
            final g = snap.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _smartBanner(g.smartMessage),
                const SizedBox(height: 16),
                _levelCard(g, isDark),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _streakCard(g, isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _goalCard(g, isDark)),
                ]),
                const SizedBox(height: 12),
                if (g.challenge != null) _challengeCard(g.challenge!, isDark),
                const SizedBox(height: 20),
                _badgesSection(g.unlockedBadges, isDark),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _smartBanner(String msg) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
      borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(color: const Color(0xFF16336B).withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 6))],
    ),
    child: Row(children: [
      const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
      const SizedBox(width: 12),
      Expanded(child: Text(msg, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white, height: 1.5))),
    ]),
  );

  Widget _levelCard(GamiState g, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final floor = GameLevels.currentFloor(g.level);
    final ceil = GameLevels.nextCeil(g.level);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Column(children: [
        Row(children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [Color(0xFF16336B), Color(0xFF2C5AAB)]),
              boxShadow: [BoxShadow(color: const Color(0xFF16336B).withValues(alpha: 0.4), blurRadius: 12)]),
            child: Center(child: Text('${g.level}',
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('المستوى ${g.level}', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: textColor.withValues(alpha: 0.6))),
            Text(g.levelTitle, style: TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800, color: textColor)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${g.xp}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF16336B))),
            Text('XP', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withValues(alpha: 0.5))),
          ]),
        ]),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: g.levelProgress, minHeight: 10,
            backgroundColor: const Color(0xFF16336B).withValues(alpha: 0.12),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF16336B))),
        ),
        const SizedBox(height: 6),
        Text(g.isMaxLevel ? 'وصلت أعلى مستوى! 👑' : 'باقي ${ceil - g.xp} XP للمستوى ${g.level + 1}',
          style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withValues(alpha: 0.6))),
        if (!g.isMaxLevel) Text('($floor → $ceil)', style: TextStyle(fontFamily: 'Cairo', fontSize: 9, color: textColor.withValues(alpha: 0.35))),
      ]),
    );
  }

  Widget _streakCard(GamiState g, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('🔥', style: TextStyle(fontSize: 28)),
        const SizedBox(height: 6),
        Text('${g.streak}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFFFF5722))),
        Text('يوم متتالي', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withValues(alpha: 0.6))),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.ac_unit, size: 12, color: Color(0xFF06B6D4)),
          const SizedBox(width: 3),
          Text('تجميد: ${g.freezes}', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: textColor.withValues(alpha: 0.5))),
          const Spacer(),
          Text('أفضل: ${g.bestStreak}', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: textColor.withValues(alpha: 0.5))),
        ]),
      ]),
    );
  }

  Widget _goalCard(GamiState g, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final pct = g.dailyTarget == 0 ? 0.0 : (g.dailyProgress / g.dailyTarget).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(width: 36, height: 36, child: Stack(alignment: Alignment.center, children: [
            CircularProgressIndicator(value: pct, strokeWidth: 5,
              backgroundColor: const Color(0xFF43A047).withValues(alpha: 0.15),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF43A047))),
            if (g.dailyDone) const Icon(Icons.check, size: 16, color: Color(0xFF43A047)),
          ])),
          const Spacer(),
          Text('${(pct * 100).round()}%', style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF43A047))),
        ]),
        const SizedBox(height: 10),
        Text('الهدف اليومي', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
        Text('${g.dailyProgress} / ${g.dailyTarget} XP', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: textColor.withValues(alpha: 0.6))),
      ]),
    );
  }

  Widget _challengeCard(Map<String, dynamic> ch, bool isDark) {
    final cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final done = ch['done'] == true;
    final prog = (ch['progress'] ?? 0) as int;
    final target = (ch['target'] ?? 1) as int;
    final pct = target == 0 ? 0.0 : (prog / target).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFA000).withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 46, height: 46,
          decoration: BoxDecoration(color: const Color(0xFFFFA000).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
          child: Icon(done ? Icons.emoji_events : Icons.bolt, color: const Color(0xFFFFA000), size: 24)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('تحدّي اليوم', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFFFA000))),
            if (done) ...[const SizedBox(width: 6), const Text('✓ مُنجز', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF43A047)))],
          ]),
          const SizedBox(height: 2),
          Text((ch['text'] ?? '').toString(), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: pct, minHeight: 6,
              backgroundColor: const Color(0xFFFFA000).withValues(alpha: 0.15),
              valueColor: const AlwaysStoppedAnimation(Color(0xFFFFA000)))),
          const SizedBox(height: 3),
          Text('$prog / $target', style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: textColor.withValues(alpha: 0.5))),
        ])),
      ]),
    );
  }

  Widget _badgesSection(List<String> unlocked, bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.military_tech, color: Color(0xFF2C5AAB), size: 22),
        const SizedBox(width: 8),
        Text('الأوسمة', style: TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800, color: textColor)),
        const SizedBox(width: 6),
        Text('${unlocked.length}/${GameBadges.all.length}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: textColor.withValues(alpha: 0.5))),
      ]),
      const SizedBox(height: 14),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, mainAxisSpacing: 14, crossAxisSpacing: 10, childAspectRatio: 0.72),
        itemCount: GameBadges.all.length,
        itemBuilder: (context, i) {
          final b = GameBadges.all[i];
          final isUnlocked = unlocked.contains(b.id);
          return GestureDetector(
            onTap: () => _showBadge(b, isUnlocked),
            child: Opacity(
              opacity: isUnlocked ? 1 : 0.35,
              child: Column(children: [
                Stack(alignment: Alignment.center, children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: b.color.withValues(alpha: isUnlocked ? 0.15 : 0.08), shape: BoxShape.circle,
                      border: Border.all(color: b.color.withValues(alpha: isUnlocked ? 0.5 : 0.2), width: 2)),
                    child: Center(child: Text(b.emoji, style: const TextStyle(fontSize: 26))),
                  ),
                  if (!isUnlocked)
                    Positioned(bottom: 0, right: 6,
                      child: Container(padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(color: (isDark ? AppColors.darkSurface : Colors.white), shape: BoxShape.circle),
                        child: Icon(Icons.lock, size: 12, color: textColor.withValues(alpha: 0.5)))),
                ]),
                const SizedBox(height: 4),
                Text(b.title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 9, fontWeight: FontWeight.w700, color: textColor.withValues(alpha: 0.8))),
              ]),
            ),
          );
        },
      ),
    ]);
  }

  void _showBadge(BadgeDef b, bool unlocked) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: b.color.withValues(alpha: unlocked ? 0.15 : 0.08), shape: BoxShape.circle,
              border: Border.all(color: b.color.withValues(alpha: unlocked ? 0.5 : 0.2), width: 3)),
            child: Center(child: Opacity(opacity: unlocked ? 1 : 0.4, child: Text(b.emoji, style: const TextStyle(fontSize: 40)))),
          ),
          const SizedBox(height: 14),
          Text(b.title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(b.desc, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: (unlocked ? const Color(0xFF43A047) : Colors.grey).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20)),
            child: Text(unlocked ? 'مفتوح ✓' : 'مقفل 🔒',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700,
                color: unlocked ? const Color(0xFF43A047) : Colors.grey)),
          ),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('تمام', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFF16336B), fontWeight: FontWeight.w700)))],
      ),
    ));
  }
}
