import 'package:flutter/material.dart';

/// PashuSetu Rural Health Network Design System Colors
/// Directly derived from DESIGN.md and screen specifications.
class AppColors {
  // Surface & Canvas
  static const Color background = Color(0xFFF8F9FF);
  static const Color surface = Color(0xFFF8F9FF);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE6EEFF);
  static const Color surfaceHigh = Color(0xFFDEE9FC);
  static const Color surfaceHighest = Color(0xFFD9E3F6);
  static const Color surfaceDim = Color(0xFFD0DBED);

  // Surface aliases
  static const Color surfaceContainerLowest = surfaceLowest;
  static const Color surfaceContainerLow = surfaceLow;
  static const Color surfaceContainerHigh = surfaceHigh;
  static const Color surfaceContainerHighest = surfaceHighest;
  static const Color surfaceVariant = surfaceContainerHigh;

  // Text & Content Neutrals
  static const Color onSurface = Color(0xFF121C2A);
  static const Color onSurfaceVariant = Color(0xFF3F493F);
  static const Color outline = Color(0xFF6F7A6E);
  static const Color outlineVariant = Color(0xFFBECABC);

  // Primary Scale (Forest Green - Agrarian Authority)
  static const Color primary = Color(0xFF00652C);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF15803D);
  static const Color onPrimaryContainer = Color(0xFFD3FFD5);
  static const Color primaryFixed = Color(0xFF95F8A7);
  static const Color primaryFixedDim = Color(0xFF79DB8D);
  static const Color onPrimaryFixed = Color(0xFF00210A);
  static const Color onPrimaryFixedVariant = Color(0xFF005323);

  // Secondary Scale (Emerald - Confirmed Health / Success)
  static const Color secondary = Color(0xFF006E2D);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF7CF994);
  static const Color onSecondaryContainer = Color(0xFF007230);
  static const Color secondaryFixed = Color(0xFF7FFC97);
  static const Color onSecondaryFixed = Color(0xFF002109);

  // Tertiary Scale (Clinical Blue - Tele-Consults / Lab Orders)
  static const Color tertiary = Color(0xFF004CCA);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF2865ED);
  static const Color onTertiaryContainer = Color(0xFFF2F2FF);
  static const Color tertiaryFixed = Color(0xFFDBE1FF);
  static const Color tertiaryFixedDim = Color(0xFFB4C5FF);
  static const Color onTertiaryFixed = Color(0xFF00174B);

  // Triage & Surveillance Status Matrix
  // 1. Healthy / Safe
  static const Color healthyFill = Color(0xFFDCFCE7);
  static const Color healthyBorder = Color(0xFF86EFAC);
  static const Color healthyContent = Color(0xFF15803D);

  // 2. Watch / Monitor
  static const Color monitorFill = Color(0xFFFEF3C7);
  static const Color monitorBorder = Color(0xFFFDE047);
  static const Color monitorContent = Color(0xFFB45309);

  // 3. Attention / Quarantined
  static const Color attentionFill = Color(0xFFFFEDD5);
  static const Color attentionBorder = Color(0xFFFDBA74);
  static const Color attentionContent = Color(0xFFC2410C);

  // 4. Urgent / Outbreak / Error
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color urgentFill = Color(0xFFFEE2E2);
  static const Color urgentBorder = Color(0xFFFCA5A5);
  static const Color urgentContent = Color(0xFFB91C1C);

  // Emergency SOS Red
  static const Color emergencyRed = Color(0xFFDC2626);
}
