/// Single source for network / async timeouts.
///
/// Use:
/// - [remote] (8s): remote HTTP calls and audio manifest lookup.
/// - [manifest] (10s): asset-manifest reads (gallery, startup).
/// - [local] (3s): local-only reads (SharedPreferences).
///
/// UI durations (slideshow 5s, splash 3s, lockouts, cooldowns) are
/// NOT here on purpose — those are UX timing, not network timeouts.
class AppTimeouts {
  AppTimeouts._();

  static const Duration remote = Duration(seconds: 8);
  static const Duration manifest = Duration(seconds: 10);
  static const Duration local = Duration(seconds: 3);
}
