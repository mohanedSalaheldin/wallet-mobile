import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/glass/glass_card.dart';
import '../../data/ledger_entry.dart';
import 'ledger_entry_tile.dart';

class RecentActivityCard extends StatelessWidget {
  const RecentActivityCard({super.key, required this.entries});

  final List<LedgerEntry> entries;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Recent activity', style: textTheme.titleMedium),
              ),
              if (entries.isNotEmpty)
                TextButton(
                  onPressed: () => context.push(AppRoutes.activity),
                  child: const Text('See all'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (entries.isEmpty)
            Text(
              'Your deposits and transfers will appear here.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            )
          else
            for (final entry in entries) LedgerEntryTile(entry: entry),
        ],
      ),
    );
  }
}
