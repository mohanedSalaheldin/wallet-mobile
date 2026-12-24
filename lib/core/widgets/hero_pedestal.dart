import 'package:flutter/material.dart';

/// Glass rings that make the 3D object of a screen look like it is standing.
class HeroPedestal extends StatelessWidget {
  const HeroPedestal({super.key, required this.child, this.height = 200});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: CustomPaint(
          painter: const _RingsPainter(),
          child: Padding(
            padding: EdgeInsets.only(bottom: height * 0.16),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.8);
    _ring(canvas, center, size.width * 0.9, size.height * 0.34);
    _ring(canvas, center, size.width * 0.66, size.height * 0.22);
  }

  void _ring(Canvas canvas, Offset center, double width, double height) {
    final rect = Rect.fromCenter(center: center, width: width, height: height);
    canvas
      ..drawOval(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x22FFFFFF), Color(0x99FFFFFF)],
          ).createShader(rect),
      )
      ..drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white,
      );
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) => false;
}
