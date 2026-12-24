import 'package:flutter/material.dart';

import 'glass/glass_card.dart';
import 'press_scale.dart';

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  static const size = 48.0;

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: SizedBox.square(
        dimension: size,
        child: GlassCard(
          padding: EdgeInsets.zero,
          radius: size / 2,
          child: IconButton(
            tooltip: tooltip,
            onPressed: onPressed,
            icon: Icon(icon, size: 20),
          ),
        ),
      ),
    );
  }
}
