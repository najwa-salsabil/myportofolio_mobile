String formatDisplayDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatPeriod(DateTime start, DateTime? end) {
  final endText = end == null ? 'Sekarang' : formatDisplayDate(end);
  return '${formatDisplayDate(start)} - $endText';
}
