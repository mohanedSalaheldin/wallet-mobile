import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import 'glass_painters.dart';
import 'liquid_backdrop.dart';

/// Liquid glass surface.
///
/// Set [liquid] to false for items in long lists: the look stays close, without
/// the cost of a backdrop effect per item.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = AppSpacing.cardRadius,
    this.frost = 5,
    this.tint = 0.34,
    this.liquid = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// How much the background is blurred.
  final double frost;

  /// How white the glass is, from 0 to 1.
  final double tint;
  final bool liquid;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    return CustomPaint(
      painter: GlassShadowPainter(radius),
      foregroundPainter: GlassRimPainter(radius),
      child: liquid
          ? LiquidBackdrop(
              radius: radius,
              frost: frost,
              tint: tint,
              child: content,
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(radius),
              ),
              child: content,
            ),
    );
  }
}
