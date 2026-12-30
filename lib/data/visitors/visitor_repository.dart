import 'package:shared_preferences/shared_preferences.dart';
import 'package:nanay_anita/core/constants/app_timeouts.dart';

/// Local-only visitor log for the splash gate: name + address, stored on
/// this device via [SharedPreferences] so the visitor is greeted by name
/// and not asked again on return visits.
class VisitorRepository {
  const VisitorRepository();

  static const _kName = 'visitor_name';
  static const _kAddress = 'visitor_address';
  static const _kSavedAt = 'visitor_saved_at';
  static const _kTimeout = AppTimeouts.local;

  /// In-memory mirror of the last checked/saved visitor name so the homepage
  /// top bar can paint the greeting on frame 0 instead of jumping mid-entrance
  /// while awaiting SharedPreferences a second time.
  static String? _cachedName;

  /// Synchronously available first name from the most recent check or save.
  static String get cachedFirstName => firstName(_cachedName);

  /// True when this device already completed the gate once.
  Future<bool> hasVisitor() async {
    // Bounded: some in-app browsers stall local storage indefinitely.
    final prefs = await SharedPreferences.getInstance().timeout(_kTimeout);
    final name = prefs.getString(_kName)?.trim() ?? '';
    final address = prefs.getString(_kAddress)?.trim() ?? '';
    final valid = name.isNotEmpty && address.isNotEmpty;
    _cachedName = valid ? name : null;
    return valid;
  }

  Future<String?> localName() async {
    final prefs = await SharedPreferences.getInstance().timeout(_kTimeout);
    final name = prefs.getString(_kName);
    _cachedName = name;
    return name;
  }

  /// First token of a full name for compact greetings ("Arvel Salvador"
  /// -> "Arvel"). Returns '' for null/empty/blank input so callers can
  /// fall back to brand-only UI.
  static String firstName(String? fullName) {
    final clean = (fullName ?? '').trim();
    if (clean.isEmpty) return '';
    return clean.split(RegExp(r'\s+')).first;
  }

  /// Testing/debug helper: wipes the remembered visitor so the splash
  /// gate shows again from a clean state.
  Future<void> clearVisitor() async {
    _cachedName = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kName);
    await prefs.remove(_kAddress);
    await prefs.remove(_kSavedAt);
  }

  /// Saves the visitor on-device only. Fast and always succeeds, so the
  /// gate can let the visitor in immediately.
  Future<void> saveVisitorLocal({
    required String name,
    required String address,
  }) async {
    final cleanName = name.trim();
    final cleanAddress = address.trim();
    _cachedName = cleanName.isNotEmpty ? cleanName : null;

    // Never block the gate on storage: if it is unavailable the visitor is
    // still let in for this session (just not remembered next time).
    try {
      final prefs = await SharedPreferences.getInstance().timeout(_kTimeout);
      await prefs.setString(_kName, cleanName).timeout(_kTimeout);
      await prefs.setString(_kAddress, cleanAddress).timeout(_kTimeout);
      await prefs
          .setString(_kSavedAt, DateTime.now().toIso8601String())
          .timeout(_kTimeout);
    } catch (_) {}
  }

  /// Saves the visitor locally. Returns true once saved on-device.
  Future<bool> saveVisitor({
    required String name,
    required String address,
    String lang = 'tl',
  }) async {
    await saveVisitorLocal(name: name, address: address);
    return true;
  }

  /// Address rule for the gate: full address, required, 3–200 chars.
  /// Min 3 so short real place names pass (`Daet`, `Labo`, `Naga`).
  /// Returns a translation key, or null when valid.
  static String? validateAddress(String input) {
    final value = input.trim();
    if (value.isEmpty) return 'visitor_address_required';
    if (value.length < 3 || value.length > 200) {
      return 'visitor_address_invalid';
    }
    return null;
  }
}
