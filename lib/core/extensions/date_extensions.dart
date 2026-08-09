import 'package:intl/intl.dart';

extension DateTimeX on DateTime {
  String toDisplayDate() {
    return DateFormat('d MMM yyyy', 'ar').format(this);
  }

  String toRelativeDate() {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.inDays == 0) return 'اليوم';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    return toDisplayDate();
  }
}

extension StringX on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  double? toPrice() {
    final cleaned = replaceAll(',', '.').trim();
    return double.tryParse(cleaned);
  }
}

extension DoubleX on double {
  String toCurrency({String symbol = ''}) {
    return toStringAsFixed(2);
  }
}
