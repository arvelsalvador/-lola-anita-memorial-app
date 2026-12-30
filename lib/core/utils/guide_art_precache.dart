import 'package:flutter/material.dart';

import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/views/guide/guide_content.dart';

/// Decodes every bundled guide pose into Flutter's image cache.
///
/// `Image.asset` only starts reading and decoding after it is built, so the
/// first frame of the guide-choice dialog can paint with an empty mascot slot.
/// Warming the same `AssetImage` keys here lets the widgets paint the artwork
/// synchronously on their first frame.
Future<void> precacheGuideArt(BuildContext context) async {
  try {
    await Future.wait([
      for (final art in GuideArt.values)
        precacheImage(AssetImage(art.asset), context),
    ]);
  } catch (e) {
    // Missing artwork must never block the visitor from entering the guide.
    debugPrint('Guide art precache skipped: $e');
  }
}

/// Pre-decodes the homepage hero portrait at the exact [ResizeImage] key used
/// by `NanayAnitaHeroHeader`, so the portrait renders synchronously on frame 0 of
/// the splash → homepage transition with zero decode hitch or late pop-in.
Future<void> precacheHomeHeroArt(BuildContext context) async {
  try {
    final targetWidth = ImageDecode.width(206, context);
    await precacheImage(
      ResizeImage(
        const AssetImage(AppAssets.nanayHeroCutout),
        width: targetWidth,
      ),
      context,
    );
  } catch (e) {
    debugPrint('Hero art precache skipped: $e');
  }
}

/// Fades artwork in only when it actually had to wait for a decode.
///
/// When the asset is already cached (the normal path after
/// [precacheGuideArt]), the image paints immediately with no fade at all.
Widget guideArtFrameBuilder(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) {
  if (wasSynchronouslyLoaded) return child;
  return Opacity(
    opacity: frame == null ? 0 : 1,
    child: child,
  );
}
