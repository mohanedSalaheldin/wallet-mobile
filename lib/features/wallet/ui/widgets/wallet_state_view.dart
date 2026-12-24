import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_message.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../cubit/wallet_cubit.dart';

/// Handles the loading and error states, so screens only build loaded content.
class WalletStateView extends StatelessWidget {
  const WalletStateView({super.key, required this.builder});

  final Widget Function(BuildContext context, WalletLoaded state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) => switch (state) {
        WalletLoading() => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading wallet'),
        ),
        WalletFailure(:final message) => Column(
          children: [
            const SizedBox(height: AppSpacing.md),
            ErrorMessage(message),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Try again',
              onPressed: context.read<WalletCubit>().load,
            ),
          ],
        ),
        WalletLoaded() => builder(context, state),
      },
    );
  }
}
