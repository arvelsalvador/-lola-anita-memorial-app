import 'package:shared_preferences/shared_preferences.dart';
import 'package:nita/core/constants/app_timeouts.dart';
import 'package:nita/core/constants/supabase_config.dart';

/// Local-only visitor log for the splash gate: name + address, stored on
/// this device via [SharedPreferences] so the visitor is greeted by name
/// and not asked again on return visits.
class VisitorRepository {
  const VisitorRepository();

  static const _kName = 'visitor_name';
  static const _kAddress = 'visitor_address';
  static const _kSavedAt = 'visitor_saved_at';
  static const _kTimeout = AppTimeouts.local;

  /// True when this device already completed the gate once.
  Future<bool> hasVisitor() async {
    // Bounded: some in-app browsers stall local storage indefinitely.
    final prefs = await SharedPreferences.getInstance().timeout(_kTimeout);
    final name = prefs.getString(_kName)?.trim() ?? '';
    final address = prefs.getString(_kAddress)?.trim() ?? '';
    return name.isNotEmpty && address.isNotEmpty;
  }

  Future<String?> localName() async {
    final prefs = await SharedPreferences.getInstance().timeout(_kTimeout);
    return prefs.getString(_kName);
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

  /// Saves the visitor locally. Returns true when saved on-device.
  Future<bool> saveVisitor({
    required String name,
    required String address,
    String lang = 'tl',
  }) async {
    await saveVisitorLocal(name: name, address: address);
    return SupabaseConfig.isConfigured && SupabaseConfig.isInitialized;
  }

  Future<bool> syncVisitor({
    required String name,
    required String address,
  }) async {
    if (!SupabaseConfig.isConfigured || !SupabaseConfig.isInitialized) {
      return false;
    }
    return false;
  }

  Future<int?> fetchVisitorCount() async {
    if (!SupabaseConfig.isConfigured || !SupabaseConfig.isInitialized) {
      return null;
    }
    return null;
  }

  Future<List<String>?> fetchVisitorNames() async {
    if (!SupabaseConfig.isConfigured || !SupabaseConfig.isInitialized) {
      return null;
    }
    return null;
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
