import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/glass_icon_button.dart';
import '../../../core/widgets/hero_pedestal.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/wallet_illustration.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../cubit/wallet_cubit.dart';
import '../data/wallet.dart';
import 'widgets/balance_card.dart';
import 'widgets/recent_activity_card.dart';
import 'widgets/wallet_state_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      header: AppHeader(
        title: 'My wallet',
        showBack: false,
        trailing: GlassIconButton(
          icon: Icons.logout_rounded,
          tooltip: 'Sign out',
          onPressed: context.read<AuthCubit>().logout,
        ),
      ),
      child: RefreshIndicator(
        edgeOffset: AppBackground.contentTop(context),
        onRefresh: context.read<WalletCubit>().load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppBackground.contentPadding(context),
          children: [
            const HeroPedestal(child: WalletIllustration()),
            const SizedBox(height: AppSpacing.lg),
            WalletStateView(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BalanceCard(wallet: state.wallet),
                  const SizedBox(height: AppSpacing.md),
                  _Actions(wallet: state.wallet),
                  const SizedBox(height: AppSpacing.md),
                  RecentActivityCard(entries: state.recentEntries),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(
            label: 'Deposit',
            onPressed: () => context.push(AppRoutes.deposit, extra: wallet),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: PrimaryButton(
            label: 'Send',
            onPressed: () => context.push(AppRoutes.transfer, extra: wallet),
          ),
        ),
      ],
    );
  }
}
