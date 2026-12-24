import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_header.dart';

/// Screen shell: coloured backdrop, centered content and an optional [header]
/// that stays in place while the content scrolls behind it.
///
/// With a header, the scrollable content must use [contentPadding].
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.header});

  final Widget child;
  final AppHeader? header;

  /// Where content starts so the header doesn't cover it.
  static double contentTop(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).top +
      AppHeader.height +
      AppSpacing.md * 2;

  static EdgeInsets contentPadding(BuildContext context) => EdgeInsets.fromLTRB(
    AppSpacing.md,
    contentTop(context),
    AppSpacing.md,
    AppSpacing.lg,
  );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _BackdropPainter()),
            ),
          ),
          Scaffold(
            body: SafeArea(
              top: header == null,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: switch (header) {
                    null => child,
                    final header => Stack(
                      children: [
                        Positioned.fill(child: child),
                        Positioned(
                          top:
                              MediaQuery.viewPaddingOf(context).top +
                              AppSpacing.sm,
                          left: AppSpacing.md,
                          right: AppSpacing.md,
                          child: header,
                        ),
                      ],
                    ),
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass is only visible when it has something to bend, hence the orbs.
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.6, 1],
          colors: [
            AppColors.backgroundTop,
            AppColors.backgroundMiddle,
            Colors.white,
          ],
        ).createShader(rect),
    );

    final unit = size.width;
    _orb(canvas, Offset(unit * 0.98, size.height * 0.1), unit * 0.3, const [
      Color(0xFFD9E6FF),
      Color(0xFFB0CBF3),
    ]);
    _orb(canvas, Offset(unit * 0.04, size.height * 0.5), unit * 0.3, const [
      Color(0xFFEDE5FF),
      Color(0xFFC4B5F0),
    ]);
    _orb(canvas, Offset(unit * 0.9, size.height * 0.67), unit * 0.34, const [
      Color(0xFFCDEBFF),
      Color(0xFF95C3F0),
    ]);
    _orb(canvas, Offset(unit * 0.22, size.height * 0.92), unit * 0.24, const [
      Color(0xFFFFEDE0),
      Color(0xFFF3C6A8),
    ]);
  }

  void _orb(Canvas canvas, Offset center, double radius, List<Color> colors) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 1,
          colors: colors,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) => false;
}
