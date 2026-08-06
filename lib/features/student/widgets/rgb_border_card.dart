import 'dart:math' as math;
import 'package:flutter/material.dart';

/// كارت بإطار RGB متحرك ملون يدور حول الكارت
class RgbBorderCard extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final double borderWidth;
  const RgbBorderCard({
    super.key,
    required this.child,
    this.borderRadius = 18,
    this.borderWidth = 3,
  });

  @override
  State<RgbBorderCard> createState() => _RgbBorderCardState();
}

class _RgbBorderCardState extends State<RgbBorderCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _RgbBorderPainter(_controller.value, widget.borderRadius, widget.borderWidth),
          child: Padding(
            padding: EdgeInsets.all(widget.borderWidth),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _RgbBorderPainter extends CustomPainter {
  final double progress;
  final double radius;
  final double width;

  _RgbBorderPainter(this.progress, this.radius, this.width);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final sweep = SweepGradient(
      startAngle: 0,
      endAngle: 2 * math.pi,
      transform: GradientRotation(2 * math.pi * progress),
      colors: const [
        Color(0xFFFF0000), // أحمر
        Color(0xFFFF00FF), // وردي
        Color(0xFF16336B), // بنفسجي
        Color(0xFF0000FF), // أزرق
        Color(0xFF00FFFF), // سماوي
        Color(0xFF00FF00), // أخضر
        Color(0xFFFFFF00), // أصفر
        Color(0xFFFF0000), // أحمر
      ],
    );

    final paint = Paint()
      ..shader = sweep.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawRRect(rrect, paint);

    // خط حاد فوق التوهج
    final solidPaint = Paint()
      ..shader = sweep.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawRRect(rrect, solidPaint);
  }

  @override
  bool shouldRepaint(_RgbBorderPainter old) => old.progress != progress;
}
