/// DateFormatter — date / time formatting helpers.
///
/// Implemented manually on purpose: the `intl` package is not in
/// pubspec.yaml, so no DateFormat is used here.
class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  /// "just now", "5m ago", "2h ago", "3d ago", then "05/12/2026".
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.isNegative || diff.inSeconds < 60) {
      return 'just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year}';
  }

  /// e.g. "5 Dec 2026"
  static String formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  /// e.g. "3:04 PM" (h:mm a)
  static String formatTime(DateTime date) {
    final period = date.hour >= 12 ? 'PM' : 'AM';
    var hour = date.hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:${_twoDigits(date.minute)} $period';
  }

  /// e.g. "5 Dec 2026, 3:04 PM"
  static String formatDateTime(DateTime date) {
    return '${formatDate(date)}, ${formatTime(date)}';
  }

  /// Human due-date label: "Today", "Tomorrow", "Overdue by 2d", "In 3d".
  /// Returns "No due date" when [dueDate] is null.
  static String dueLabel(DateTime? dueDate) {
    if (dueDate == null) return 'No due date';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final days = dueDay.difference(today).inDays;

    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days < 0) {
      final overdueBy = -days;
      return overdueBy == 1 ? 'Overdue by 1d' : 'Overdue by ${overdueBy}d';
    }
    return 'In ${days}d';
  }

  /// True when [dueDate] is before today and the task is not done.
  static bool isOverdue(DateTime? dueDate, {bool isDone = false}) {
    if (dueDate == null || isDone) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDay.isBefore(today);
  }
}
