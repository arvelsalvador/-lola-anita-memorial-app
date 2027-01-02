import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nanay_anita/core/constants/app_timeouts.dart';
import 'package:nanay_anita/core/utils/gallery_assets.dart';
import 'package:nanay_anita/core/utils/isolate_runner.dart';
import 'package:nanay_anita/models/gallery_model.dart';

/// Data-layer mapping for gallery assets.
///
/// Owns filename → [GalleryGroup] / location / date rules plus asset
/// manifest scanning, so [GalleryController] stays a thin
/// `ChangeNotifier` (unlock state + loaded items only).
class GalleryRepository {
  static const Set<String> pinnedGatherings = {'Jabi4.jpg', 'Jabi5.jpg'};
  static const Set<String> pinnedRemembrances = {'Solo12.jpg'};

  static final RegExp _groupPrefix = RegExp(r'^[A-Za-z]+(?:_[A-Za-z]+)*');

  /// Classify a single asset path (e.g. `assets/images/gallery/Bday/Bday1.jpg`).
  static GalleryGroup classifyGroup(String path) {
    final fileName = path.split('/').last;
    if (pinnedRemembrances.contains(fileName)) {
      return GalleryGroup.remembrances;
    }
    if (pinnedGatherings.contains(fileName)) {
      return GalleryGroup.gatherings;
    }

    final rawGroup = _groupPrefix.firstMatch(fileName)?.group(0) ?? 'Other';
    return switch (rawGroup.toLowerCase()) {
      'bday' => GalleryGroup.celebrations,
      'bahay' => GalleryGroup.bahay,
      'fam' => GalleryGroup.family,
      'hosp' => GalleryGroup.care,
      'jabi' => GalleryGroup.gatherings,
      'after' || 'final_day' => GalleryGroup.remembrances,
      'solo' || 'nanay' || 'nanay_halfbody' => GalleryGroup.portraits,
      _ => GalleryGroup.other,
    };
  }

  /// Privacy: every group intentionally resolves to the same generic
  /// public location ("Mercedes, Camarines Norte") instead of precise
  /// photo metadata. Keep it generic until the family explicitly labels
  /// each photo/event.
  static String locationFor(GalleryGroup group) => switch (group) {
    GalleryGroup.bahay => 'loc_bahay',
    GalleryGroup.celebrations => 'loc_family_residence',
    GalleryGroup.family => 'loc_batangas_province',
    _ => 'loc_lipa',
  };

  /// Map raw asset paths to display items.
  static List<GalleryImageItem> toItems(List<String> imagePaths) {
    return imagePaths.map((path) {
      final group = classifyGroup(path);
      return GalleryImageItem(
        path: path,
        group: group,
        location: locationFor(group),
      );
    }).toList();
  }

  static Future<List<String>> loadImagePaths() => loadGalleryPhotoPaths();

  static List<GalleryImageItem>? _cachedItems;
  static Future<List<GalleryImageItem>>? _itemsFuture;

  /// Synchronously available gallery items once [loadItems] has finished,
  /// allowing [GalleryController] to render the grid on frame 0 with no
  /// loading spinner when preloaded during the splash screen.
  static List<GalleryImageItem>? get cachedItems => _cachedItems;

  /// Loads gallery photo paths from the asset manifest and filters, sorts,
  /// and classifies them into [GalleryImageItem]s inside a background isolate
  /// (`Isolate.run` on native) in a single hop. Cached in memory for the
  /// session unless [forceRefresh] is true.
  static Future<List<GalleryImageItem>> loadItems({bool forceRefresh = false}) {
    if (!forceRefresh && _itemsFuture != null) {
      return _itemsFuture!;
    }
    final future = () async {
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle)
          .timeout(AppTimeouts.manifest);
      final allAssets = assetManifest.listAssets();
      final items = await runInIsolate(() => _buildGalleryItems(allAssets));
      _cachedItems = items;
      return items;
    }();
    _itemsFuture = future;
    future.catchError((_) {
      if (identical(_itemsFuture, future)) {
        _itemsFuture = null;
      }
      return <GalleryImageItem>[];
    });
    return future;
  }

  static List<GalleryImageItem> _buildGalleryItems(List<String> allAssets) {
    final imagePaths = filterAndSortGalleryPhotoPaths(allAssets);
    return toItems(imagePaths);
  }

  static List<String> _extractAudioAssets(List<String> allAssets) {
    final audioFiles =
        allAssets
            .where(
              (key) =>
                  key.startsWith('assets/audio/') &&
                  (key.endsWith('.mp3') ||
                      key.endsWith('.wav') ||
                      key.endsWith('.m4a')),
            )
            .toList()
          ..sort();
    return audioFiles;
  }

  static Future<List<String>>? _audioAssetsFuture;

  static Future<List<String>> _listAudioAssets() {
    final cached = _audioAssetsFuture;
    if (cached != null) return cached;

    final future = () async {
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final allAssets = assetManifest.listAssets();
      return runInIsolate(() => _extractAudioAssets(allAssets));
    }();
    _audioAssetsFuture = future;
    future.catchError((_) {
      if (identical(_audioAssetsFuture, future)) {
        _audioAssetsFuture = null;
      }
      return <String>[];
    });
    return future;
  }

  /// Default slideshow track: "Kiss the Rain — Yiruma", the canonical
  /// background music per PRODUCT.md. Falls back to the sorted-first
  /// bundled track when it is absent, or null when no audio is bundled.
  /// Returns paths with the `assets/` prefix stripped (legacy caller
  /// contract preserved).
  static const String defaultTrackHint = 'kiss the rain';

  static Future<String?> findFirstAudioAsset() async {
    try {
      final audioFiles = await _listAudioAssets().timeout(
        AppTimeouts.remote,
      );
      if (audioFiles.isEmpty) return null;
      for (final file in audioFiles) {
        if (file.toLowerCase().contains(defaultTrackHint)) {
          return file.replaceFirst('assets/', '');
        }
      }
      return audioFiles.first.replaceFirst('assets/', '');
    } catch (e) {
      debugPrint('[GalleryRepo] no audio (fallback to null): $e');
      return null;
    }
  }

  static Future<List<String>> findAllAudioAssets() async {
    try {
      final audioFiles = await _listAudioAssets().timeout(
        AppTimeouts.remote,
      );
      return audioFiles.map((key) => key.replaceFirst('assets/', '')).toList();
    } catch (e) {
      debugPrint('[GalleryRepo] audio list failed: $e');
      return [];
    }
  }
}
