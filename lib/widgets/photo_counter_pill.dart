import 'package:flutter/material.dart';
import 'package:nita/core/constants/app_constants.dart';

/// Small dark pill showing "N / M", the photo counter in full-screen
/// viewers and slideshows.
class PhotoCounterPill extends StatelessWidget {
  /// Zero-based index of the current photo.
  final int current;

  final int total;

  const PhotoCounterPill({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.viewerBackground.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '${current + 1} / $total',
        style: TextStyle(
          color: AppColors.linen.withValues(alpha: 0.78),
          fontSize: 12,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
