import 'package:flutter/material.dart';

/// Decode-sizing helpers for [Image.asset] so small render sites never
/// decode full camera-resolution bitmaps.
///
/// Rule: `cacheWidth`/`cacheHeight` must be the logical render size
/// multiplied by the device pixel ratio (rounded) — a raw logical value
/// under-decodes on 2×/3× screens (blurry), while no bound at all wastes
/// memory on the bundled full-resolution photographs.
class ImageDecode {
  ImageDecode._();

  /// Bounded decode width for an image rendered [logicalWidth] wide.
  /// Caps DPR at 3.0 and floors at 1px so extreme pixel densities or
  /// degenerate layouts never over-allocate or fail to decode.
  static int width(double logicalWidth, BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final px = (logicalWidth * dpr).round();
    return px < 1 ? 1 : px;
  }

  /// Bounded decode height for an image rendered [logicalHeight] tall.
  static int height(double logicalHeight, BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final px = (logicalHeight * dpr).round();
    return px < 1 ? 1 : px;
  }
}
