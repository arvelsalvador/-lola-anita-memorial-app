import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// On web this picks the JavaScript implementation. On Android, iOS, desktop,
// and tests it picks the do-nothing stub.
import 'install_prompt_stub.dart'
    if (dart.library.js_interop) 'install_prompt_web.dart';

/// Decides whether the "Download the App" pop-up may appear on web visits.
class InstallPromptController extends ChangeNotifier {
  InstallPromptController({InstallPromptPlatform? platform})
    : _platform = platform ?? InstallPromptPlatform();

  /// One shared controller for the whole app session.
  ///
  /// Keeping it alive means the browser event listener is attached only once
  /// and the "shown" decision survives page transitions and rebuilds.
  static final InstallPromptController shared = InstallPromptController();

  /// SharedPreferences key holding the permanent "Don't show this again" flag.
  static const String _dontShowAgainKey = 'install_prompt_dont_show_again';

  final InstallPromptPlatform _platform;

  bool _prefLoaded = false;
  bool _dontShowAgain = false;
  bool _shownThisSession = false;
  bool _disposed = false;

  /// True when the page is already running as an installed standalone PWA.
  bool get isStandalone => _platform.isStandalone;

  /// True only when running on a mobile phone web browser (excludes PCs,
  /// desktops, tablets, and native builds).
  bool get isMobilePhone => kIsWeb && _platform.isMobilePhone;

  /// True when the visitor is on a mobile phone browser.
  bool get isMobileBrowser => isMobilePhone;

  /// Single source of truth: true only on a mobile phone web browser that is
  /// not already running as an installed standalone PWA.
  bool get isEligibleDevice => isMobilePhone && !isStandalone;

  /// True when a native browser install prompt is currently ready to trigger.
  bool get hasDeferredPrompt => _platform.hasDeferredPrompt;

  /// True when iPhone/iPad Safari needs the Share-sheet instructions.
  bool get needsIosInstructions => _platform.isIosSafari;

  /// Starts listening for the browser's install event on eligible phones.
  void start() {
    if (!isMobilePhone || _disposed) return;
    try {
      _platform.listen(_notifyInstallAvailable);
    } catch (error) {
      debugPrint('InstallPrompt: could not start listener ($error)');
    }
  }

  /// Returns true when the download pop-up should auto-appear for this visit.
  ///
  /// Only shows on non-standalone mobile phone browsers unless the visitor
  /// already saw it this session or chose "Don't show this again".
  Future<bool> canShowPrompt() async {
    if (!isEligibleDevice || _disposed || _shownThisSession) return false;

    try {
      await _loadDontShowState();
      if (_disposed || _dontShowAgain || _shownThisSession) return false;

      return true;
    } catch (error) {
      debugPrint('InstallPrompt: eligibility check failed ($error)');
      return false;
    }
  }

  /// Marks the invitation as used for the rest of this app session.
  void markShown() {
    if (_shownThisSession) return;
    _shownThisSession = true;
    notifyListeners();
  }

  /// Opens the browser's own install prompt.
  Future<bool> triggerInstall() async {
    if (!isMobilePhone || _disposed) return false;
    final started = await _platform.triggerInstall();
    if (started) markShown();
    return started;
  }

  /// Permanently suppresses the automatic download pop-up on this device.
  /// Visitors can still open it manually from Settings.
  Future<void> dismissForever() async {
    _shownThisSession = true;
    _dontShowAgain = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_dontShowAgainKey, true);
    } catch (error) {
      debugPrint('InstallPrompt: could not save dont-show-again ($error)');
    }
  }

  /// Reads the saved "Don't show this again" flag once.
  Future<void> _loadDontShowState() async {
    if (_prefLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _dontShowAgain = prefs.getBool(_dontShowAgainKey) ?? false;
    } catch (error) {
      debugPrint('InstallPrompt: could not read dont-show-again ($error)');
      _dontShowAgain = false;
    } finally {
      _prefLoaded = true;
    }
  }

  /// Tells the waiting dialog that the browser event just arrived.
  void _notifyInstallAvailable() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _platform.dispose();
    super.dispose();
  }
}
