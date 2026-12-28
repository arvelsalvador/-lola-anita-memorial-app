import 'package:shared_preferences/shared_preferences.dart';

class SpamGuard {
  static const _postKey = 'spam_last_post';
  static const _replyKey = 'spam_last_reply';
  static const _hiddenKey = 'spam_hidden_ids';

  static bool containsBlockedWords(String text) {
    final lower = text.toLowerCase();
    const blocked = [
      'tangina',
      'casino',
      'gcash',
      'https://',
      'http://',
      'www.',
    ];
    return blocked.any((word) => lower.contains(word));
  }

  static Future<int> secondsUntilNextPost([DateTime? now]) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_postKey);
    if (value == null) return 0;
    final elapsed = (now ?? DateTime.now()).difference(DateTime.parse(value));
    return (60 - elapsed.inSeconds).clamp(0, 60);
  }

  static Future<int> secondsUntilNextReply([DateTime? now]) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_replyKey);
    if (value == null) return 0;
    final elapsed = (now ?? DateTime.now()).difference(DateTime.parse(value));
    return (20 - elapsed.inSeconds).clamp(0, 20);
  }

  static Future<void> recordPost(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_postKey, time.toIso8601String());
  }

  static Future<void> recordReply(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_replyKey, time.toIso8601String());
  }

  static Future<Set<String>> loadHiddenIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_hiddenKey)?.toSet() ?? <String>{};
  }

  static Future<void> saveHiddenIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_hiddenKey, ids.toList());
  }
}
