/// Small, dependency-free formatters. Everything the UI shows that is a number
/// goes through here so the race clock, deltas and points always agree.
String formatClock(int seconds) {
  final int safe = seconds < 0 ? 0 : seconds;
  final int h = safe ~/ 3600;
  final int m = (safe % 3600) ~/ 60;
  final int s = safe % 60;
  final String mm = m.toString().padLeft(h > 0 ? 2 : 1, '0');
  final String ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

String formatPoints(double value) {
  final int rounded = value.round();
  final String digits = rounded.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return rounded < 0 ? '-$buffer' : buffer.toString();
}

String formatSignedPoints(double value) {
  if (value == 0) return '0';
  return value > 0 ? '+${formatPoints(value)}' : '-${formatPoints(value.abs())}';
}

String formatShortDate(DateTime date) {
  const List<String> months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatMinutes(int seconds) => '${(seconds / 60).round()} min';
