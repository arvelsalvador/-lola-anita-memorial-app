import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_timeouts.dart';
import 'package:nanay_anita/core/localization/translations_en.dart';
import 'package:nanay_anita/core/localization/translations_tl.dart';
import 'package:nanay_anita/core/localization/translations_bi.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, tagalog, bicol }

/// Drives which language `t()` looks strings up in. The actual translation
/// data lives in translations_en.dart / translations_tl.dart /
/// translations_bi.dart, this class is state + lookup logic only.
class LanguageProvider extends ChangeNotifier {
  /// Direct access to the translation maps (handy for tests and the
  /// debug key-sync check).
  static Map<String, String> get en => translationsEn;
  static Map<String, String> get tl => translationsTl;
  static Map<String, String> get bi => translationsBi;

  /// SharedPreferences key the chosen language code ('en' | 'tl' | 'bi')
  /// is stored under. Written by the visitor gate (visitor_gate_form)
  /// and by [setLanguage]; read back on startup so a returning visitor
  /// no longer resets to Tagalog.
  static const String savedLanguageKey = 'visitor_lang';

  AppLanguage _language;

  LanguageProvider({
    AppLanguage initialLanguage = AppLanguage.tagalog,
    bool restoreSaved = true,
  }) : _language = initialLanguage {
    if (restoreSaved) {
      // Fire-and-forget restore when constructed directly (e.g. in tests):
      // missing key keeps the default.
      _restoreSavedLanguage();
    }
  }

  /// Factory that loads the persisted language from SharedPreferences before
  /// [runApp] so the first frame renders in the visitor's saved language with
  /// no post-boot rebuild flash.
  static Future<LanguageProvider> create() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        AppTimeouts.local,
      );
      final restored = _parseLanguage(prefs.getString(savedLanguageKey));
      return LanguageProvider(
        initialLanguage: restored ?? AppLanguage.tagalog,
        restoreSaved: false,
      );
    } catch (e) {
      debugPrint('LanguageProvider.create() failed: $e');
      return LanguageProvider(restoreSaved: false);
    }
  }

  static AppLanguage? _parseLanguage(String? code) => switch (code) {
        'en' => AppLanguage.english,
        'tl' => AppLanguage.tagalog,
        'bi' => AppLanguage.bicol,
        _ => null,
      };

  /// Reads [savedLanguageKey] and applies it. Missing or unrecognized
  /// value = keep the current default; a read failure never throws.
  Future<void> _restoreSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        AppTimeouts.local,
      );
      final restored = _parseLanguage(prefs.getString(savedLanguageKey));
      if (restored == null || restored == _language) return;
      _language = restored;
      notifyListeners();
    } catch (e) {
      debugPrint('LanguageProvider: could not restore saved language ($e)');
    }
  }

  AppLanguage get language => _language;

  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    // Persist the choice (fire-and-forget; failures never break the UI).
    saveLanguageCode(codeOf(lang));
  }

  /// Persists [code] ('en' | 'tl' | 'bi') under [savedLanguageKey].
  /// Never throws — a failed write only debugPrints and the app keeps
  /// running with the in-memory language.
  static Future<void> saveLanguageCode(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(savedLanguageKey, code);
    } catch (e) {
      debugPrint('LanguageProvider: could not persist language ($e)');
    }
  }

  static String codeOf(AppLanguage lang) => switch (lang) {
        AppLanguage.english => 'en',
        AppLanguage.tagalog => 'tl',
        AppLanguage.bicol => 'bi',
      };

  bool get isEnglish => _language == AppLanguage.english;
  bool get isTagalog => _language == AppLanguage.tagalog;
  bool get isBicol => _language == AppLanguage.bicol;

  /// Looks up [key] in the active language map. Placeholders like
  /// `{count}` are substituted from [params] (e.g. `t('memories_count',
  /// {'count': '6'})`). Falls back to English, then to the key itself
  /// so a missing translation never blanks the UI.
  String t(String key, [Map<String, String>? params]) {
    final map = switch (_language) {
      AppLanguage.english => translationsEn,
      AppLanguage.tagalog => translationsTl,
      AppLanguage.bicol => translationsBi,
    };
    var text = map[key] ?? translationsEn[key] ?? key;
    if (params != null) {
      for (final entry in params.entries) {
        text = text.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return text;
  }

  /// Debug-only check: confirms en/tl/bi all define the exact same set of
  /// translation keys. Call this once (e.g. in main() before runApp, guarded
  /// by `if (kDebugMode)`) to catch missing translations before they ship
  /// as a raw key like 'gallery_search_hint' showing up on screen.
  static void debugCheckTranslationKeysMatch() {
    final enKeys = translationsEn.keys.toSet();
    final tlKeys = translationsTl.keys.toSet();
    final biKeys = translationsBi.keys.toSet();
    final allKeys = {...enKeys, ...tlKeys, ...biKeys};

    final missingFromEn = allKeys.difference(enKeys);
    final missingFromTl = allKeys.difference(tlKeys);
    final missingFromBi = allKeys.difference(biKeys);

    if (missingFromEn.isEmpty &&
        missingFromTl.isEmpty &&
        missingFromBi.isEmpty) {
      debugPrint('✓ LanguageProvider: all translation maps are in sync.');
      return;
    }
    if (missingFromEn.isNotEmpty) {
      debugPrint('⚠ Missing from en: $missingFromEn');
    }
    if (missingFromTl.isNotEmpty) {
      debugPrint('⚠ Missing from tl: $missingFromTl');
    }
    if (missingFromBi.isNotEmpty) {
      debugPrint('⚠ Missing from bi: $missingFromBi');
    }
  }
}
