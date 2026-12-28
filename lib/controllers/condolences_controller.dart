import 'package:flutter/material.dart';

/// Local candle state for the Condolences (Pakikiramay) tab.
class CondolencesController extends ChangeNotifier {
  bool _lit = false;
  bool _loading = false;
  bool _disposed = false;

  bool get lit => _lit;
  bool get loading => _loading;

  /// Lights the candle for this session.
  Future<void> lightCandle() async {
    if (_lit || _loading || _disposed) return;
    _loading = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    } catch (_) {
      if (_disposed) return;
    }
    if (_disposed) return;
    _lit = true;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
