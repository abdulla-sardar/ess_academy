import 'dart:math' as math;
import 'package:flutter/material.dart';

/// خلفية سماء حية حسب وقت اليوم الحقيقي
/// نهار: شمس تتحرك بقوس + غيوم كثيرة بأشكال وأحجام مختلفة تطفو يمين/يسار
/// ليل: قمر + نجوم كثيرة تتلألأ (+ غيوم خفيفة)
class SkyBackground extends StatefulWidget {
  const SkyBackground({super.key});

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground> with TickerProviderStateMixin {
  late AnimationController _twinkle; // تلألؤ النجوم
  late AnimationController _drift;   // حركة الغيوم المستمرة

  @override
  void initState() {
    super.initState();
    _twinkle = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    // دورة طويلة ومستمرة (بدون رجوع) حتى الغيوم تعبر السماء بسلاسة وتلتفّ
    _drift = AnimationController(vsync: this, duration: const Duration(seconds: 90))..repeat();
  }

  @override
  void dispose() {
    _twinkle.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour + now.minute / 60.0;
    return AnimatedBuilder(
      animation: Listenable.merge([_twinkle, _drift]),
      builder: (context, _) => CustomPaint(
        painter: _SkyPainter(hour: hour, twinkle: _twinkle.value, drift: _drift.value),
        size: Size.infinite,
      ),
    );
  }
}

/// مواصفات غيمة واحدة (موقع/حجم/شفافية/سرعة/اتجاه/شكل).
class _CloudSpec {
  final double yFactor; // 0-1 موقع عمودي
  final double scale;   // الحجم
  final double opacity; // الشفافية
  final int speed;      // عدد العبورات بكل دورة (عدد صحيح = حركة سلسة بلا قفزات)
  final int dir;        // 1 = يسار→يمين ، -1 = يمين→يسار
  final double phase;   // إزاحة البداية
  final int seed;       // بذرة الشكل
  const _CloudSpec(this.yFactor, this.scale, this.opacity, this.speed, this.dir, this.phase, this.seed);
}

class _SkyPainter extends CustomPainter {
  final double hour; // 0-24
  final double twinkle; // 0-1
  final double drift; // 0-1 (يلتفّ)
  _SkyPainter({required this.hour, required this.twinkle, required this.drift});

  bool get isDay => hour >= 6 && hour < 18;

  /// قائمة غيوم ثابتة (تُبنى بنفس البذرة كل إطار → مستقرة).
  List<_CloudSpec> _buildClouds() {
    final r = math.Random(7);
    final list = <_CloudSpec>[];
    for (int i = 0; i < 11; i++) {
      list.add(_CloudSpec(
        0.08 + r.nextDouble() * 0.60,        // y
        0.45 + r.nextDouble() * 0.85,        // scale
        0.40 + r.nextDouble() * 0.50,        // opacity
        1 + r.nextInt(3),                    // speed 1..3
        r.nextBool() ? 1 : -1,               // direction
        r.nextDouble(),                      // phase
        i * 17 + 3,                          // seed
      ));
    }
    return list;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // ===== تدرّج السماء حسب الوقت =====
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: _skyColors(),
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    final clouds = _buildClouds();

    if (isDay) {
      // كل الغيوم بالنهار
      for (final c in clouds) {
        _drawCloud(canvas, size, c, c.opacity);
      }
      _drawSun(canvas, size);
    } else {
      // ليل: نجوم كثيرة + غيوم خفيفة قليلة للأجواء
      _drawStars(canvas, size);
      for (int i = 0; i < 4; i++) {
        _drawCloud(canvas, size, clouds[i], clouds[i].opacity * 0.22);
      }
      _drawMoon(canvas, size);
    }
  }

  List<Color> _skyColors() {
    if (hour >= 5 && hour < 7) {
      return [const Color(0xFF6B4FA0), const Color(0xFFEC8B5E), const Color(0xFFFFC371)]; // فجر
    } else if (hour >= 7 && hour < 16) {
      return [const Color(0xFF4A90D9), const Color(0xFF7EC0EE), const Color(0xFFB3E0FF)]; // نهار
    } else if (hour >= 16 && hour < 18) {
      return [const Color(0xFF16336B), const Color(0xFF2C5AAB), const Color(0xFFFF8C42)]; // غروب
    } else if (hour >= 18 && hour < 20) {
      return [const Color(0xFF1A1A3E), const Color(0xFF4A2C6E), const Color(0xFFB05B8E)]; // شفق
    } else {
      return [const Color(0xFF0B1026), const Color(0xFF1A1D3E), const Color(0xFF2D2B55)]; // ليل
    }
  }

  /// موقع الشمس/القمر بقوس (يسار→أعلى→يمين).
  Offset _bodyPosition(Size size) {
    double t;
    if (isDay) {
      t = (hour - 6) / 12.0;
    } else {
      final h = hour < 6 ? hour + 24 : hour;
      t = (h - 18) / 12.0;
    }
    t = t.clamp(0.0, 1.0);
    final x = size.width * (0.12 + 0.76 * t);
    final arc = math.sin(t * math.pi);
    final y = size.height * (0.78 - 0.55 * arc);
    return Offset(x, y);
  }

  void _drawSun(Canvas canvas, Size size) {
    final pos = _bodyPosition(size);
    canvas.drawCircle(pos, 38, Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
    canvas.drawCircle(pos, 20, Paint()
      ..shader = const RadialGradient(colors: [Color(0xFFFFF59D), Color(0xFFFFB300)])
        .createShader(Rect.fromCircle(center: pos, radius: 20)));
  }

  void _drawMoon(Canvas canvas, Size size) {
    final pos = _bodyPosition(size);
    canvas.drawCircle(pos, 30, Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    canvas.drawCircle(pos, 18, Paint()
      ..shader = const RadialGradient(colors: [Color(0xFFF5F3CE), Color(0xFFCFCFA0)])
        .createShader(Rect.fromCircle(center: pos, radius: 18)));
    final crater = Paint()..color = const Color(0xFFBDBD9A).withValues(alpha: 0.5);
    canvas.drawCircle(pos.translate(-5, -4), 3.5, crater);
    canvas.drawCircle(pos.translate(6, 3), 2.5, crater);
    canvas.drawCircle(pos.translate(-2, 6), 2, crater);
  }

  /// الموقع الأفقي للغيمة (تلتفّ بسلاسة عبر السماء حسب الاتجاه).
  double _cloudX(Size size, _CloudSpec c) {
    const margin = 150.0;
    final travel = size.width + margin * 2;
    double p = (c.phase + c.dir * drift * c.speed) % 1.0;
    if (p < 0) p += 1.0;
    return -margin + p * travel;
  }

  /// غيمة ناعمة حقيقية: تُرسم كطبقة واحدة مدمجة + تمويه (بلا حواف دوائر).
  void _drawCloud(Canvas canvas, Size size, _CloudSpec c, double opacity) {
    final center = Offset(_cloudX(size, c), size.height * c.yFactor);
    final s = c.scale;
    final rnd = math.Random(c.seed);

    // طبقة مستقلة: كل الانتفاخات تندمج بشكل واحد، ثم نطبّق الشفافية + التمويه على الكل
    final bounds = Rect.fromCenter(center: center, width: 240 * s, height: 150 * s);
    final layer = Paint()
      ..color = Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * s);
    canvas.saveLayer(bounds, layer);

    final white = Paint()..color = Colors.white..isAntiAlias = true;
    // قاعدة عريضة مسطّحة (أسفل الغيمة)
    canvas.drawOval(Rect.fromCenter(center: center.translate(0, 7 * s), width: 108 * s, height: 36 * s), white);
    // انتفاخات بيضاوية متداخلة بقوّة → تذوب ببعض
    final n = 5 + rnd.nextInt(3); // 5..7
    double x = -42 * s;
    for (int i = 0; i < n; i++) {
      final w = (38 + rnd.nextDouble() * 24) * s;
      final h = (28 + rnd.nextDouble() * 18) * s;
      final dy = (-rnd.nextDouble() * 11) * s;
      canvas.drawOval(Rect.fromCenter(center: center.translate(x, dy), width: w, height: h), white);
      x += (15 + rnd.nextDouble() * 8) * s;
    }
    canvas.restore();
  }

  void _drawStars(Canvas canvas, Size size) {
    final rnd = math.Random(42); // ثابت حتى ما يتغيّر مكانهم
    for (int i = 0; i < 95; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height * 0.82;
      final baseR = rnd.nextDouble() * 1.5 + 0.5;
      final phase = rnd.nextDouble();
      final tw = (math.sin((twinkle + phase) * math.pi * 2) + 1) / 2;
      final r = baseR * (0.55 + 0.45 * tw);
      canvas.drawCircle(Offset(x, y), r, Paint()
        ..color = Colors.white.withValues(alpha: 0.45 + 0.55 * tw));
      // بعض النجوم الكبيرة تلمع بأشعّة خفيفة
      if (baseR > 1.6) {
        canvas.drawCircle(Offset(x, y), r * 2.2, Paint()
          ..color = Colors.white.withValues(alpha: 0.10 * tw)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) =>
    old.hour != hour || old.twinkle != twinkle || old.drift != drift;
}
