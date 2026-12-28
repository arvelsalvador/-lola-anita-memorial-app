import 'package:shared_preferences/shared_preferences.dart';

class OwnIds {
  static const _postsKey = 'own_post_ids';
  static const _repliesKey = 'own_reply_ids';

  static Future<Set<String>> loadPosts() async => _load(_postsKey);

  static Future<Set<String>> loadReplies() async => _load(_repliesKey);

  static Future<void> addPost(String id) async => _add(_postsKey, id);

  static Future<void> addReply(String id) async => _add(_repliesKey, id);

  static Future<void> removePost(String id) async => _remove(_postsKey, id);

  static Future<void> removeReply(String id) async => _remove(_repliesKey, id);

  static Future<void> migratePost(String oldId, String newId) async =>
      _migrate(_postsKey, oldId, newId);

  static Future<void> migrateReply(String oldId, String newId) async =>
      _migrate(_repliesKey, oldId, newId);

  static Future<Set<String>> _load(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key)?.where((id) => id.isNotEmpty).toSet() ??
        <String>{};
  }

  static Future<void> _add(String key, String id) async {
    if (id.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final values = await _load(key);
    values.add(id);
    await prefs.setStringList(key, values.toList());
  }

  static Future<void> _remove(String key, String id) async {
    final prefs = await SharedPreferences.getInstance();
    final values = await _load(key);
    values.remove(id);
    await prefs.setStringList(key, values.toList());
  }

  static Future<void> _migrate(String key, String oldId, String newId) async {
    if (oldId.isEmpty || newId.isEmpty || oldId == newId) return;
    final prefs = await SharedPreferences.getInstance();
    final values = await _load(key);
    if (values.remove(oldId)) {
      values.add(newId);
      await prefs.setStringList(key, values.toList());
    }
  }
}
