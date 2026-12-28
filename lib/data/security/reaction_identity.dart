import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class ReactionIdentity {
  static String? _cached;

  static Future<String> deviceId() async {
    if (_cached != null && _cached!.isNotEmpty) return _cached!;
    final prefs = await SharedPreferences.getInstance();
    const key = 'reaction_device_id';
    final saved = prefs.getString(key);
    if (saved != null && saved.isNotEmpty) {
      _cached = saved;
      return saved;
    }
    final random = Random.secure();
    final suffix = random.nextInt(0x100000).toRadixString(36);
    final id =
        'dev-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}-$suffix';
    await prefs.setString(key, id);
    _cached = id;
    return id;
  }

  static void debugResetCache() {
    _cached = null;
  }
}
