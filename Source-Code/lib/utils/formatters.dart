abstract final class Formatters {
  static String relativeDate(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return '$diff days ago';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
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
