import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/coin_illustration.dart';
import '../../../core/widgets/error_message.dart';
import '../../../core/widgets/hero_pedestal.dart';
import '../../../core/widgets/primary_button.dart';
import '../../wallet/cubit/wallet_cubit.dart';
import '../cubit/payment_cubit.dart';
import '../data/payment_draft.dart';
import 'widgets/payment_summary_card.dart';

/// Second step: confirm the payment, then show its result in place.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentCubit, PaymentState>(
      listenWhen: (_, state) => state is PaymentCompleted,
      listener: (context, _) => context.read<WalletCubit>().load(),
      builder: (context, state) => PopScope(
        // Stay while submitting; once completed, back leads home, not to the form.
        canPop: state is PaymentReady,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && state is PaymentCompleted) context.go(AppRoutes.home);
        },
        child: _ReviewContent(state: state),
      ),
    );
  }
}

class _ReviewContent extends StatelessWidget {
  const _ReviewContent({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PaymentCubit>();
    final isTransfer = cubit.draft.type == PaymentType.transfer;
    final receipt = switch (state) {
      PaymentCompleted(:final receipt) => receipt,
      _ => null,
    };
    final isCompleted = receipt != null;

    return AppBackground(
      header: AppHeader(
        title: switch ((isCompleted, isTransfer)) {
          (true, true) => 'Money sent',
          (true, false) => 'Deposit completed',
          (false, true) => 'Review transfer',
          (false, false) => 'Review deposit',
        },
        showBack: state is PaymentReady,
      ),
      child: ListView(
        padding: AppBackground.contentPadding(context),
        children: [
          HeroPedestal(
            child: CoinIllustration(
              icon: switch ((isCompleted, isTransfer)) {
                (true, _) => Icons.check_rounded,
                (false, true) => Icons.arrow_forward_rounded,
                (false, false) => Icons.arrow_downward_rounded,
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PaymentSummaryCard(draft: cubit.draft, receipt: receipt),
          const SizedBox(height: AppSpacing.lg),
          if (state case PaymentReady(:final errorMessage?)) ...[
            ErrorMessage(errorMessage),
            const SizedBox(height: AppSpacing.md),
          ],
          if (isCompleted)
            PrimaryButton(
              label: 'Done',
              onPressed: () => context.go(AppRoutes.home),
            )
          else
            PrimaryButton(
              label: 'Confirm',
              isLoading: state is PaymentSubmitting,
              onPressed: cubit.confirm,
            ),
        ],
      ),
    );
  }
}
