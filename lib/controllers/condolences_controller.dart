import 'package:flutter/material.dart';

/// Local candle state for the Condolences (Pakikiramay) tab.
class CondolencesController extends ChangeNotifier {
  bool _lit = false;
  bool _loading = false;
  bool _disposed = false;
  int _displayCount = 124;
  List<String>? _recentNames;
  bool _listLoading = false;
  bool _pendingOwnLight = false;
  String? _pendingOwnName;

  bool get lit => _lit;
  bool get loading => _loading;
  int get displayCount => _displayCount;
  List<String>? get recentNames =>
      _recentNames == null ? null : List<String>.unmodifiable(_recentNames!);
  bool get listLoading => _listLoading;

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
    if (!_pendingOwnLight) {
      _displayCount++;
      _pendingOwnLight = true;
    }
    notifyListeners();
  }

  void applyRemote({
    required int? count,
    required List<String>? names,
    bool markSynced = false,
  }) {
    if (_disposed) return;
    _listLoading = false;

    if (count != null) {
      _displayCount = markSynced
          ? count
          : (_pendingOwnLight ? count + (_lit ? 1 : 0) : count);
    }
    if (names != null) {
      _recentNames = List<String>.from(names);
      if (_pendingOwnName != null && !_recentNames!.contains(_pendingOwnName)) {
        _recentNames = <String>[_pendingOwnName!, ..._recentNames!];
      }
    } else if (!_pendingOwnLight) {
      _recentNames = null;
    }
    if (markSynced) {
      _pendingOwnLight = false;
      _pendingOwnName = null;
    }
    notifyListeners();
  }

  void noteOwnLight(String name) {
    if (_disposed) return;
    final clean = name.trim();
    if (clean.isEmpty) return;
    _pendingOwnName = clean;
    _pendingOwnLight = true;
    if (_recentNames != null) {
      if (!_recentNames!.contains(clean)) {
        _recentNames = <String>[clean, ..._recentNames!];
      }
      _displayCount++;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
