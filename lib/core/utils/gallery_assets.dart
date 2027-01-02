import 'dart:async';

import 'package:flutter/services.dart';

import 'package:nanay_anita/core/constants/app_timeouts.dart';
import 'package:nanay_anita/core/utils/isolate_runner.dart';

/// Support assets that happen to live in the gallery folder but are not
/// gallery photos: hero header background, memorial frame, profile photo,
/// and strays. Excluding them keeps them out of the grid, the chips, and
/// the photo counts.
const Set<String> gallerySupportAssets = {
  'Frame.jpg',
  'Frame.png',
  'memorial_header_background_raw.jpg',
  'Nanay_dp.png',
};

/// Pure filter + sort over raw manifest keys so it can run inside
/// `Isolate.run` without touching `rootBundle`.
List<String> filterAndSortGalleryPhotoPaths(List<String> allAssets) {
  final paths = allAssets
      .where((key) {
        if (!key.startsWith('assets/images/gallery/')) return false;
        // Case-insensitive so Bday/bday and .JPG/.PNG/.jpeg all load
        // on Windows (case-insensitive FS) and Linux/web (sensitive).
        final lower = key.toLowerCase();
        return lower.endsWith('.jpg') ||
            lower.endsWith('.jpeg') ||
            lower.endsWith('.png');
      })
      .where((key) => !gallerySupportAssets.contains(key.split('/').last))
      .toList();
  paths.sort();
  return paths;
}

/// All gallery photo asset paths (sorted), excluding the support assets
/// above. Shared by the gallery page (the grid) and the home story
/// memories section (the "N larawan sa Galeri" counts).
Future<List<String>> loadGalleryPhotoPaths() async {
  final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle)
      .timeout(
        AppTimeouts.manifest,
        onTimeout: () => throw TimeoutException('gallery manifest timed out'),
      );
  final allAssets = assetManifest.listAssets();
  return runInIsolate(() => filterAndSortGalleryPhotoPaths(allAssets));
}
