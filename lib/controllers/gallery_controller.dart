import 'package:flutter/foundation.dart';
import 'package:nanay_anita/core/constants/app_timeouts.dart';
import 'package:nanay_anita/data/gallery/gallery_repository.dart';
import 'package:nanay_anita/models/gallery_model.dart';

/// Thin state holder for the gallery tab.
///
/// Classification/parsing lives in [GalleryRepository]; this class only
/// owns loaded items + unlock consent state.
class GalleryController extends ChangeNotifier {
  List<GalleryImageItem>? _images = GalleryRepository.cachedItems;
  bool _loading = false;

  /// Null until the asset manifest has been read.
  List<GalleryImageItem>? get images => _images;

  /// True while the gallery manifest is being read and classified.
  bool get loading => _loading;

  /// Photo paths the visitor has consented to see (the "Last Day"
  /// remembrances stay blurred until tapped). Single source of truth for
  /// unlock state, shared by the grid and the lightbox.
  final Set<String> _unlocked = {};

  Set<String> get unlockedPaths => Set.unmodifiable(_unlocked);

  bool isUnlocked(String path) => _unlocked.contains(path);

  void unlock(String path) {
    if (_unlocked.add(path)) notifyListeners();
  }

  void resetUnlocked() {
    if (_unlocked.isEmpty) return;
    _unlocked.clear();
    notifyListeners();
  }

  Future<void> load({bool forceRefresh = false}) async {
    if (_loading) return;
    if (!forceRefresh && _images != null && _images!.isNotEmpty) return;
    _loading = true;
    notifyListeners();
    try {
      _images = await GalleryRepository.loadItems(
        forceRefresh: forceRefresh,
      ).timeout(AppTimeouts.manifest);
    } catch (e) {
      debugPrint('[Gallery] load failed, showing empty: $e');
      _images = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// First bundled audio file (sorted by name) for slideshow background
  /// music, or null when the app bundles no audio.
  Future<String?> findFirstAudioAsset() =>
      GalleryRepository.findFirstAudioAsset();

  /// All bundled audio files (sorted by name), for the Highlights music
  /// picker.
  Future<List<String>> findAllAudioAssets() =>
      GalleryRepository.findAllAudioAssets();
}
