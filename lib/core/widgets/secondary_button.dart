import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'glass/glass_card.dart';
import 'press_scale.dart';
import 'primary_button.dart';

/// Glass pill that sits next to a [PrimaryButton] without competing with it.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: GlassCard(
        padding: EdgeInsets.zero,
        radius: PrimaryButton.height / 2,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.ink,
            minimumSize: const Size.fromHeight(PrimaryButton.height),
            shape: const StadiumBorder(),
            textStyle: Theme.of(context).textTheme.titleMedium,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
