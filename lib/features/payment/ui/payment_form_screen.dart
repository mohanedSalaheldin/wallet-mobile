import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/account_number.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/error_message.dart';
import '../../../core/widgets/glass_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../wallet/data/wallet.dart';
import '../cubit/recipient_cubit.dart';
import '../data/payment_draft.dart';
import '../data/recipient.dart';
import 'widgets/amount_field.dart';

/// First step of a deposit or a transfer: collects the details to review.
class PaymentFormScreen extends StatefulWidget {
  const PaymentFormScreen({
    super.key,
    required this.type,
    required this.wallet,
  });

  final PaymentType type;
  final Wallet wallet;

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _account = TextEditingController();
  final _note = TextEditingController();

  PaymentDraft? _lastDraft;

  bool get _isTransfer => widget.type == PaymentType.transfer;

  String get _accountNumber => AccountNumber.fromDigits(_account.text);

  @override
  void dispose() {
    _amount.dispose();
    _account.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _validateAccount(String? _) {
    if (_account.text.isEmpty) return "Enter the recipient's account number";
    if (_account.text.length != AccountNumber.digitCount) {
      return 'Account numbers have ${AccountNumber.digitCount} digits';
    }
    return _accountNumber == widget.wallet.accountNumber
        ? 'This is your own account'
        : null;
  }

  Future<void> _review() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    // Read before the lookup, so later edits can't change what is reviewed.
    final amount = num.parse(_amount.text);
    final note = _note.text.trim();

    Recipient? recipient;
    if (_isTransfer) {
      recipient = await context.read<RecipientCubit>().find(_accountNumber);
      if (recipient == null || !mounted) return;
    }

    var draft = PaymentDraft(
      type: widget.type,
      wallet: widget.wallet,
      amount: amount,
      recipient: recipient,
      note: note.isEmpty ? null : note,
    );

    // Going back and reviewing the same details again is still a retry, so it
    // must keep the same idempotency key.
    final lastDraft = _lastDraft;
    if (lastDraft != null && lastDraft.hasSameDetails(draft)) draft = lastDraft;
    _lastDraft = draft;

    context.push(AppRoutes.review, extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      header: AppHeader(title: _isTransfer ? 'Send money' : 'Deposit'),
      child: Form(
        key: _formKey,
        child: ListView(
          padding: AppBackground.contentPadding(context),
          children: [
            AmountField(
              controller: _amount,
              currency: widget.wallet.currency,
              available: _isTransfer ? widget.wallet.balance : null,
            ),
            const SizedBox(height: AppSpacing.md),
            if (_isTransfer) ...[
              GlassTextField(
                controller: _account,
                label: 'Recipient account number',
                icon: Icons.account_balance_wallet_outlined,
                prefixText: AccountNumber.prefix,
                keyboardType: TextInputType.number,
                inputFormatters: [AccountNumber.inputFormatter],
                validator: _validateAccount,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            GlassTextField(
              controller: _note,
              label: 'Note (optional)',
              icon: Icons.notes_rounded,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              validator: Validators.note,
              onSubmitted: _review,
            ),
            const SizedBox(height: AppSpacing.lg),
            BlocBuilder<RecipientCubit, RecipientState>(
              builder: (context, state) => Column(
                children: [
                  if (state case RecipientIdle(:final errorMessage?)) ...[
                    ErrorMessage(errorMessage),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  PrimaryButton(
                    label: 'Review',
                    isLoading: state is RecipientLoading,
                    onPressed: _review,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
