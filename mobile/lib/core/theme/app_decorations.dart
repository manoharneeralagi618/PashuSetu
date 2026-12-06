import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppDecorations {
  // Border Radii
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusExtraLarge = 24.0;
  static const double radiusPill = 9999.0;

  static BorderRadius get cardRadius => BorderRadius.circular(radiusLarge);
  static BorderRadius get buttonRadius => BorderRadius.circular(radiusMedium);
  static BorderRadius get chipRadius => BorderRadius.circular(radiusSmall);
  static BorderRadius get pillRadius => BorderRadius.circular(radiusPill);

  // Shadows
  // Elevation 1: Base Card with green ambient grounding
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF166534).withValues(alpha: 0.04),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  // Elevation 2: Interactive / Active Card
  static List<BoxShadow> get cardActiveShadow => [
        BoxShadow(
          color: const Color(0xFF15803D).withValues(alpha: 0.08),
          blurRadius: 6,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  // Elevation 3: Modals, Floatings & Triage SOS
  static List<BoxShadow> get floatingShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          blurRadius: 25,
          offset: const Offset(0, 20),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 8),
        ),
      ];

  // Shutter / Emerald Glow
  static List<BoxShadow> get emeraldGlow => [
        BoxShadow(
          color: const Color(0xFF16A34A).withValues(alpha: 0.40),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  // Standard Card Decoration
  static BoxDecoration get baseCardDecoration => BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: cardRadius,
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.0),
        boxShadow: cardShadow,
      );

  // Tactile Card Decoration with custom background/radius
  static BoxDecoration tactileCard({
    Color? color,
    BorderRadius? borderRadius,
    Border? border,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.surfaceLowest,
      borderRadius: borderRadius ?? cardRadius,
      border: border ?? Border.all(color: const Color(0xFFE5E7EB), width: 1.0),
      boxShadow: cardShadow,
    );
  }

  // Recessed Card Decoration
  static BoxDecoration get recessedCardDecoration => BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: cardRadius,
        border: Border.all(color: AppColors.surfaceHighest, width: 1.0),
      );
}
