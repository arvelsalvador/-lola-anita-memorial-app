import 'package:flutter/material.dart';
import 'package:nita/core/constants/app_constants.dart';

/// Section heading used across the Story page ("HER WORDS", "HER
/// JOURNEY", etc.) — spaced caps label with a trailing flourish line,
/// matching the ornamental design direction.
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
              color: AppColors.warmDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.warmBorder.withValues(alpha: 0.55),
          ),
        ),
        const SizedBox(width: 10),
        Transform.rotate(
          angle: 0.785398, // 45deg — reads as a small diamond
          child: Container(
            width: 5.5,
            height: 5.5,
            color: AppColors.warmBorder,
          ),
        ),
      ],
    );
  }
}
