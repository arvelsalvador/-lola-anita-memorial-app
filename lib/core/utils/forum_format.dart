class ForumFormat {
  static String relative(
    DateTime time, {
    required String fallback,
    required String justNow,
    required String Function(int) hoursAgo,
    required String Function(int) daysAgo,
  }) {
    final elapsed = DateTime.now().difference(time);
    if (elapsed.inMinutes < 1) return justNow;
    if (elapsed.inHours < 24) return hoursAgo(elapsed.inHours);
    if (elapsed.inDays < 30) return daysAgo(elapsed.inDays);
    return fallback;
  }

  static String exact(
    DateTime time, {
    required bool english,
    required String justNow,
    required String Function(int) hoursAgo,
    required String Function(int) daysAgo,
  }) {
    const en = [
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
    const tl = [
      'Ene',
      'Peb',
      'Mar',
      'Abr',
      'May',
      'Hun',
      'Hul',
      'Ago',
      'Set',
      'Okt',
      'Nob',
      'Dis',
    ];
    final months = english ? en : tl;
    return '${months[time.month - 1]} ${time.day}, ${time.year}';
  }

  static String short(
    DateTime time, {
    required bool english,
    required String justNow,
    required String Function(int) hoursAgo,
    required String Function(int) daysAgo,
  }) => exact(
    time,
    english: english,
    justNow: justNow,
    hoursAgo: hoursAgo,
    daysAgo: daysAgo,
  ).replaceFirst(', ${time.year}', '');

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    if (parts.isEmpty) return 'A';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}
