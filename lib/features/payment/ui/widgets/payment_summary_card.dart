import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../data/payment_draft.dart';
import '../../data/payment_receipt.dart';

class PaymentSummaryCard extends StatelessWidget {
  const PaymentSummaryCard({super.key, required this.draft, this.receipt});

  final PaymentDraft draft;
  final PaymentReceipt? receipt;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ownAccount = draft.wallet.accountNumber;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (draft.recipient case final recipient?) ...[
            _Detail('From', ownAccount),
            _Detail('To', recipient.fullName, caption: recipient.accountNumber),
          ] else
            _Detail('To', ownAccount),
          if (draft.note case final note?) _Detail('Note', note),
          if (receipt case final receipt?)
            _Detail('Reference', receipt.referenceCode),
          const Divider(color: AppColors.divider, height: AppSpacing.lg),
          Row(
            children: [
              Text('Total', style: textTheme.titleMedium),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  '${draft.wallet.currency} ${formatMoney(draft.amount)}',
                  textAlign: TextAlign.end,
                  style: textTheme.headlineSmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value, {this.caption});

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.bodySmall),
          Text(value, style: textTheme.bodyLarge),
          if (caption case final caption?)
            Text(caption, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
