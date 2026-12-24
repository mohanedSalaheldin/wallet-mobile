import 'package:flutter/material.dart';

/// Placeholder drawing. Replace with a transparent 3D render when available.
class WalletIllustration extends StatelessWidget {
  const WalletIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return const AspectRatio(
      aspectRatio: 1.35,
      child: CustomPaint(painter: _WalletPainter()),
    );
  }
}

class _WalletPainter extends CustomPainter {
  const _WalletPainter();

  static const _steel = [Colors.white, Color(0xFFA9BFD6)];
  static const _leather = [Color(0xFFC08D63), Color(0xFF7D4C2B)];

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 135 x 100 grid, then scaled to the available size.
    canvas
      ..scale(size.width / 135, size.height / 100)
      ..translate(67, 50)
      ..rotate(-0.14)
      ..translate(-67, -50);

    final body = RRect.fromLTRBR(12, 28, 118, 92, const Radius.circular(13));

    canvas.drawRRect(
      body.shift(const Offset(3, 6)),
      Paint()
        ..color = const Color(0x40334455)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    _fill(
      canvas,
      RRect.fromLTRBR(24, 8, 110, 62, const Radius.circular(8)),
      _steel,
      outlined: true,
    );
    _fill(canvas, body, _leather);
    canvas.drawRRect(
      body.deflate(4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0x99F0D2B5),
    );
    _fill(
      canvas,
      RRect.fromLTRBR(84, 49, 126, 71, const Radius.circular(11)),
      _steel,
      outlined: true,
    );
    canvas.drawCircle(
      const Offset(97, 60),
      4.5,
      Paint()..color = _leather.last,
    );
  }

  void _fill(
    Canvas canvas,
    RRect shape,
    List<Color> colors, {
    bool outlined = false,
  }) {
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(shape.outerRect),
    );
    if (outlined) {
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_WalletPainter oldDelegate) => false;
}
