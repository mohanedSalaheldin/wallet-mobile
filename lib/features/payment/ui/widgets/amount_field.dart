import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/glass/glass_card.dart';

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.currency,
    this.available,
  });

  final TextEditingController controller;
  final String currency;

  /// When set, shown below the amount and used as the upper limit.
  final num? available;

  /// Up to nine digits and two decimals.
  static final _pattern = RegExp(r'^\d{0,9}(\.\d{0,2})?$');

  String? _validate(String? value) {
    final amount = num.tryParse(value ?? '') ?? 0;
    if (amount <= 0) return 'Enter an amount';
    final limit = available;
    return limit != null && amount > limit
        ? 'This is more than your balance'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Amount', style: textTheme.bodySmall),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$currency ', style: textTheme.displaySmall),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  autofocus: true,
                  validator: _validate,
                  style: textTheme.displaySmall,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    TextInputFormatter.withFunction(
                      (oldValue, newValue) => _pattern.hasMatch(newValue.text)
                          ? newValue
                          : oldValue,
                    ),
                  ],
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '0.00',
                    hintStyle: textTheme.displaySmall?.copyWith(
                      color: AppColors.placeholder,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (available case final available?)
            Text(
              'Available $currency ${formatMoney(available)}',
              style: textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
