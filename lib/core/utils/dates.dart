const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// "Today", "Yesterday" or a date such as "21 Dec 2026".
String formatDay(DateTime date, {DateTime? now}) {
  final today = dayOf(now ?? DateTime.now());
  final day = dayOf(date);
  if (day == today) return 'Today';
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return 'Yesterday';
  }
  return '${day.day} ${_months[day.month - 1]} ${day.year}';
}
