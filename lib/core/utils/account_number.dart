import 'package:flutter/services.dart';

/// Wallet account numbers look like WAL-1234567890. The prefix never changes,
/// so people type only the digits and the app adds it back.
abstract final class AccountNumber {
  static const prefix = 'WAL-';
  static const digitCount = 10;

  static String fromDigits(String digits) => '$prefix$digits';

  /// "WAL-1234567890" -> "1234567890", which is all people need to share.
  static String digitsOf(String accountNumber) =>
      accountNumber.toUpperCase().startsWith(prefix)
      ? accountNumber.substring(prefix.length)
      : accountNumber;

  /// Keeps only the digits, so pasting a full "WAL-…" number works too.
  static final inputFormatter = TextInputFormatter.withFunction((_, value) {
    var text = value.text.trim();
    if (text.toUpperCase().startsWith(prefix)) {
      text = text.substring(prefix.length);
    }
    final digits = text.replaceAll(RegExp(r'\D'), '');
    final kept = digits.length > digitCount
        ? digits.substring(0, digitCount)
        : digits;
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  });
}
