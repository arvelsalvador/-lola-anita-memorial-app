import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:nanay_anita/core/constants/app_timeouts.dart';
import 'package:nanay_anita/core/constants/pakikiramay_config.dart';

/// Write-only saver for Pakikiramay messages: sends `name` (from the local
/// splash gate) + `message` to a Google Apps Script Web App, which appends
/// a row into a private Google Sheet for the family.
///
/// Local-first: the candle always lights immediately on-device, and the
/// POST runs in the background with a short timeout and never throws to
/// the UI — a mourning visitor is never blocked by network.
class CondolenceRepository {
  const CondolenceRepository();

  static const int maxMessageLength = 500;

  /// Message rule: required, 1–500 chars after trim.
  /// Returns a translation key, or null when valid.
  static String? validateMessage(String input) {
    final value = input.trim();
    if (value.isEmpty) return 'candle_message_required';
    if (value.length > maxMessageLength) return 'candle_message_too_long';
    return null;
  }

  /// Sends name + message to the Google Apps Script webhook.
  /// Returns true when the submission succeeded, false when skipped or failed.
  /// Never throws.
  Future<bool> saveMessage({
    required String name,
    required String message,
  }) async {
    final cleanName = name.trim().isEmpty ? 'Anonymous' : name.trim();
    final cleanMessage = message.trim();
    if (validateMessage(cleanMessage) != null) return false;

    if (!PakikiramayConfig.isConfigured) {
      debugPrint(
        'CondolenceRepository: PAKIKIRAMAY_WEBHOOK_URL not configured — '
        'message kept local only.',
      );
      return false;
    }

    try {
      final uri = Uri.parse(PakikiramayConfig.webhookUrl.trim());
      // Use `text/plain` so Flutter Web skips the CORS preflight OPTIONS
      // request (Google Apps Script Web Apps do not serve OPTIONS).
      // Apps Script still parses `JSON.parse(e.postData.contents)` cleanly.
      final response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'text/plain; charset=utf-8'},
            body: jsonEncode({
              'name': cleanName,
              'message': cleanMessage,
              'submittedAt': DateTime.now().toUtc().toIso8601String(),
            }),
          )
          .timeout(AppTimeouts.remote);

      // Google Apps Script runs `doPost` and then responds with 302 redirect
      // to script.googleusercontent.com; both 2xx and 302/303 indicate the
      // row was accepted.
      return response.statusCode >= 200 && response.statusCode < 400;
    } catch (e) {
      debugPrint('CondolenceRepository: remote save skipped ($e)');
      return false;
    }
  }
}
