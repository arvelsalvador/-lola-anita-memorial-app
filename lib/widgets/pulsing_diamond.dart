import 'package:flutter/material.dart';
import 'package:nita/core/constants/app_constants.dart';

/// Small static gold diamond ornament — a 45°-rotated square with a faint
/// gold glow.
class PulsingDiamond extends StatelessWidget {
  const PulsingDiamond({super.key, this.size = 7});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785398, // 45deg — reads as a small gold diamond
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.7),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.35),
              blurRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}
