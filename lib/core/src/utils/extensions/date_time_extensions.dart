import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  DateTime get startOfDay => DateTime(year, month, day);

  DateTime get startOfWeek => DateTime(year, month, day - (weekday - 1));

  DateTime get startOfMonth => DateTime(year, month);

  String formatted([String pattern = 'yyyy-MM-dd']) {
    return DateFormat(pattern).format(this);
  }

  String get timeAgo {
    final difference = DateTime.now().difference(this);
    if (difference.inSeconds < 60) {
      return 'now';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours}h';
    }
    if (difference.inDays < 30) {
      return '${difference.inDays}d';
    }
    return DateFormat('yyyy-MM-dd').format(this);
  }
}
