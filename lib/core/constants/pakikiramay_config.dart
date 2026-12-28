/// Configuration for the Google Apps Script Web App that collects
/// Pakikiramay messages into a private Google Sheet (write-only).
///
/// Supply the deployed Apps Script URL either by passing:
///   flutter run --dart-define=PAKIKIRAMAY_WEBHOOK_URL=https://script.google.com/macros/s/.../exec
/// or by pasting it into [defaultValue] below.
class PakikiramayConfig {
  PakikiramayConfig._();

  static const String webhookUrl = String.fromEnvironment(
    'PAKIKIRAMAY_WEBHOOK_URL',
    defaultValue: '',
  );

  /// True when a valid HTTPS Apps Script webhook URL has been configured.
  static bool get isConfigured {
    final trimmed = webhookUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }
}
