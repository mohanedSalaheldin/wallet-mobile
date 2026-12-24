import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/account_number.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../data/wallet.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.wallet});

  final Wallet wallet;

  Future<void> _copyAccountNumber(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: AccountNumber.digitsOf(wallet.accountNumber)),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Account number copied')));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            wallet.isActive ? 'Available balance' : 'Balance (wallet frozen)',
            style: textTheme.bodySmall,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${wallet.currency} ${formatMoney(wallet.balance)}',
              style: textTheme.displaySmall,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(wallet.accountNumber, style: textTheme.bodySmall),
              ),
              IconButton(
                tooltip: 'Copy account number',
                onPressed: () => _copyAccountNumber(context),
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
