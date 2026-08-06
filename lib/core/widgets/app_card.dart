import 'package:flutter/material.dart';
import '../constants/app_design.dart';

/// كارت نظيف بسطح أبيض دافئ وظل ناعم محايد — أساس التصميم الجديد.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? accent; // إن وُجد: حافة خفيفة بلونه
  final Color? color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDesign.s16),
    this.radius = AppDesign.rLg,
    this.onTap,
    this.accent,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(radius),
        border: accent != null
            ? Border.all(color: accent!.withValues(alpha: 0.22), width: 1)
            : (isDark
                ? Border.all(color: Colors.white.withValues(alpha: 0.05))
                : null),
        boxShadow: AppDesign.softShadow(dark: isDark),
      ),
      child: child,
    );
    return card;
  }
}
