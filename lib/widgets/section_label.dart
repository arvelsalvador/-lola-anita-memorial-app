import 'package:flutter/material.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';

/// Section heading used across the Story page ("HER WORDS", "HER
/// JOURNEY", etc.) — clean spaced-caps label.
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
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
    );
  }
}
