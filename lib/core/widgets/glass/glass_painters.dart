import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Paints the shadow around the card only; under the glass it would show through.
class GlassShadowPainter extends CustomPainter {
  const GlassShadowPainter(this.radius);

  static const _blurSigma = 14.0;
  static const _offset = Offset(0, 8);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final card = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(card.outerRect.inflate(_blurSigma * 4))
      ..addRRect(card);

    canvas
      ..save()
      ..clipPath(outside)
      ..drawRRect(
        card.shift(_offset),
        Paint()
          ..color = AppColors.glassShadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _blurSigma),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(GlassShadowPainter oldDelegate) =>
      oldDelegate.radius != radius;
}

/// Light catching the rim: bright on two opposite corners, faint in between.
class GlassRimPainter extends CustomPainter {
  const GlassRimPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rim = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final light = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: [0, 0.35, 0.65, 1],
      colors: [
        Colors.white,
        Color(0x59FFFFFF),
        Color(0x59FFFFFF),
        Color(0xF2FFFFFF),
      ],
    ).createShader(rect);

    canvas.drawRRect(
      rim.deflate(0.7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = light,
    );
  }

  @override
  bool shouldRepaint(GlassRimPainter oldDelegate) =>
      oldDelegate.radius != radius;
}
