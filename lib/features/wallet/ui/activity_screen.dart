import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/glass/glass_card.dart';
import '../cubit/wallet_cubit.dart';
import '../data/ledger_entry.dart';
import 'widgets/ledger_entry_tile.dart';
import 'widgets/wallet_state_view.dart';

enum _Filter {
  all('All'),
  moneyIn('In'),
  moneyOut('Out');

  const _Filter(this.label);

  final String label;

  bool matches(LedgerEntry entry) => switch (this) {
    all => true,
    moneyIn => entry.isCredit,
    moneyOut => !entry.isCredit,
  };
}

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      header: const AppHeader(title: 'Activity'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: AppBackground.contentTop(context)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final filter in _Filter.values)
                  ChoiceChip(
                    label: Text(filter.label),
                    selected: filter == _filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: context.read<WalletCubit>().load,
              child: WalletStateView(
                builder: (context, state) => _FadeTop(
                  child: _EntriesByDay(
                    entries: state.entries.where(_filter.matches),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fades items out as they scroll up to the filters, instead of a hard cut.
class _FadeTop extends StatelessWidget {
  const _FadeTop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black],
      ).createShader(Rect.fromLTWH(0, 0, bounds.width, AppSpacing.lg)),
      child: child,
    );
  }
}

class _EntriesByDay extends StatelessWidget {
  const _EntriesByDay({required this.entries});

  final Iterable<LedgerEntry> entries;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final groups = <DateTime, List<LedgerEntry>>{};
    for (final entry in entries) {
      groups.putIfAbsent(dayOf(entry.createdAt), () => []).add(entry);
    }
    final days = groups.keys.toList();

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: days.isEmpty ? 1 : days.length,
      itemBuilder: (context, index) {
        if (days.isEmpty) {
          return Text(
            'No activity to show.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          );
        }
        final day = days[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(formatDay(day), style: textTheme.bodySmall),
            ),
            GlassCard(
              liquid: false,
              child: Column(
                children: [
                  for (final entry in groups[day]!)
                    LedgerEntryTile(entry: entry, showBalance: true),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        );
      },
    );
  }
}
