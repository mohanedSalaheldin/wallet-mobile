import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/money.dart';
import '../../data/ledger_entry.dart';

class LedgerEntryTile extends StatelessWidget {
  const LedgerEntryTile({
    super.key,
    required this.entry,
    this.showBalance = false,
  });

  final LedgerEntry entry;
  final bool showBalance;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            entry.isCredit
                ? Icons.south_west_rounded
                : Icons.north_east_rounded,
            color: AppColors.accent,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: textTheme.bodyMedium),
                Text(entry.referenceCode, style: textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.isCredit ? '+' : '−'} ${formatMoney(entry.amount)}',
                style: textTheme.bodyMedium,
              ),
              if (showBalance)
                Text(
                  'Balance ${formatMoney(entry.balanceAfter)}',
                  style: textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
