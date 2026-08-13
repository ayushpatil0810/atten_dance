import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? color;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // We keep the name "GlassCard" for compatibility, but the design is now a
    // clean, minimalist, solid card with soft, large rounded corners.
    return Container(
      padding: padding ?? const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color ?? theme.cardTheme.color,
        borderRadius: theme.cardTheme.shape is RoundedRectangleBorder
            ? (theme.cardTheme.shape as RoundedRectangleBorder).borderRadius
            : BorderRadius.circular(24),
        border: Border.all(
          color: theme.brightness == Brightness.light 
              ? const Color(0xFFE9ECEF) 
              : const Color(0xFF2C2C2C),
          width: 1,
        ),
        // Extremely subtle shadow just for slight elevation, not a glowing effect
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
