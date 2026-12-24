/// Formats an amount for display, e.g. 1358 -> "1,358.00".
String formatMoney(num amount) {
  final parts = amount.abs().toStringAsFixed(2).split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '${amount < 0 ? '-' : ''}$whole.${parts.last}';
}
