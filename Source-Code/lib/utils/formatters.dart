abstract final class Formatters {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];

  static String relativeDate(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return '$diff days ago';

    return shortDate(date);
  }

  static String shortDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}';

  static String weekdayMonthDay(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

  static String timeUntilTomorrow({DateTime? now}) {
    final reference = now ?? DateTime.now();
    final tomorrow = DateTime(reference.year, reference.month, reference.day + 1);
    final remaining = tomorrow.difference(reference);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    if (hours <= 0) return '${minutes.clamp(1, 59)}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  static String timeUntilNextWeek({DateTime? now}) {
    final reference = now ?? DateTime.now();
    final daysUntilMonday = 8 - reference.weekday;
    final nextMonday = DateTime(
      reference.year,
      reference.month,
      reference.day + daysUntilMonday,
    );
    final remaining = nextMonday.difference(reference);
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    if (days <= 0) return '${hours.clamp(1, 23)}h';
    if (hours == 0) return '${days}d';
    return '${days}d ${hours}h';
  }

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String scoreLabel(int score) {
    if (score >= 90) return 'Outstanding';
    if (score >= 78) return 'Strong';
    if (score >= 62) return 'Solid start';
    return 'Keep practicing';
  }

  static String levelTitle(int level) {
    if (level <= 1) return 'Curious Speaker';
    if (level == 2) return 'Active Listener';
    if (level == 3) return 'Clear Communicator';
    if (level == 4) return 'Warm Connector';
    if (level == 5) return 'Confident Conversationalist';
    return 'Master Communicator';
  }

  static String minutesLabel(int minutes) => '$minutes min';
}
