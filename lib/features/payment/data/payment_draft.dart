import 'dart:math';

import '../../wallet/data/wallet.dart';
import 'recipient.dart';

enum PaymentType { deposit, transfer }

/// A payment the user is about to confirm.
///
/// The [idempotencyKey] belongs to the draft, so every retry of the same draft
/// is recognised by the server and the money moves only once.
class PaymentDraft {
  PaymentDraft({
    required this.type,
    required this.wallet,
    required this.amount,
    this.recipient,
    this.note,
  }) : idempotencyKey = _newKey();

  final PaymentType type;
  final Wallet wallet;
  final num amount;

  /// Only for transfers.
  final Recipient? recipient;
  final String? note;
  final String idempotencyKey;

  bool hasSameDetails(PaymentDraft other) =>
      type == other.type &&
      amount == other.amount &&
      recipient?.accountNumber == other.recipient?.accountNumber &&
      note == other.note;

  static String _newKey() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }
}
