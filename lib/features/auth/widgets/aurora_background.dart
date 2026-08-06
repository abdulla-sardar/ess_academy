import 'package:flutter/material.dart';

class AuroraBackground extends StatefulWidget {
  final Widget child;
  const AuroraBackground({super.key, required this.child});

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF13111C) : const Color(0xFFF5F0E6),
      ),
      child: Stack(
        children: [
          // Aurora blobs
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return Stack(
                children: [
                  Positioned(
                    top: -60 + (t * 30),
                    right: -40 - (t * 20),
                    child: _blob(const Color(0xFF16336B), 240, isDark ? 0.6 : 0.35),
                  ),
                  Positioned(
                    top: 100 - (t * 20),
                    left: -60 + (t * 30),
                    child: _blob(const Color(0xFF2C5AAB), 200, isDark ? 0.5 : 0.3),
                  ),
                  Positioned(
                    bottom: 0 + (t * 20),
                    right: -30 - (t * 10),
                    child: _blob(const Color(0xFF06B6D4), 220, isDark ? 0.4 : 0.25),
                  ),
                ],
              );
            },
          ),
          widget.child,
        ],
      ),
    );
  }

  Widget _blob(Color color, double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withOpacity(opacity), color.withOpacity(0)]),
      ),
    );
  }
}
