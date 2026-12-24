import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/error_message.dart';
import '../../../../core/widgets/hero_pedestal.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/wallet_illustration.dart';
import '../../cubit/auth_cubit.dart';

/// Shared by the login and register screens: hero, fields, error and actions.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.formKey,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.switchLabel,
    required this.onSwitch,
    this.heroHeight = 200,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String submitLabel;
  final VoidCallback onSubmit;
  final String switchLabel;
  final VoidCallback onSwitch;
  final double heroHeight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AutofillGroup(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeroPedestal(
                  height: heroHeight,
                  child: const WalletIllustration(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(title, style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final field in fields) ...[
                  field,
                  const SizedBox(height: AppSpacing.md),
                ],
                BlocBuilder<AuthCubit, AuthState>(builder: _buildActions),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, AuthState state) {
    final isLoading = state is AuthLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state case Unauthenticated(:final errorMessage?)) ...[
          ErrorMessage(errorMessage),
          const SizedBox(height: AppSpacing.md),
        ],
        PrimaryButton(
          label: submitLabel,
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: isLoading ? null : onSwitch,
          child: Text(switchLabel),
        ),
      ],
    );
  }
}
