import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'glass/glass_card.dart';
import 'glass_icon_button.dart';

/// Floating glass bar. Pass it to `AppBackground.header` to keep it in place
/// while the content scrolls underneath.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.showBack = true,
    this.trailing,
  });

  static const height = GlassIconButton.size;

  final String title;
  final bool showBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    const placeholder = SizedBox.square(dimension: height);

    return Row(
      children: [
        if (showBack)
          GlassIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          )
        else
          placeholder,
        Expanded(
          child: Center(
            child: SizedBox(
              height: height,
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                radius: height / 2,
                // Content passes right behind the title, so keep it readable.
                frost: 9,
                tint: 0.5,
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
        ),
        trailing ?? placeholder,
      ],
    );
  }
}
