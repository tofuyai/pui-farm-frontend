import 'package:flutter/cupertino.dart';

class AppColors {
  AppColors._();

  // Premium iOS Orange Palette
  static const Color primary = Color(0xFFFF9500); // iOS System Orange
  static const Color primaryLight = Color(0xFFFFB340);
  static const Color primaryDark = Color(0xFFCC7700);

  // iOS System Colors
  static const Color secondary = Color(0xFF34C759); // iOS System Green
  static const Color destructive = Color(0xFFFF3B30); // iOS System Red
  
  // Refined Background Colors
  static const Color systemBackground = Color(0xFFFFFFFF);
  static const Color secondarySystemBackground = Color(0xFFF2F2F7);
  static const Color tertiarySystemBackground = Color(0xFFE5E5EA);

  // Text Colors
  static const Color label = Color(0xFF000000);
  static const Color secondaryLabel = Color(0xFF3C3C43); // 60% opacity black
  static const Color tertiaryLabel = Color(0x4D3C3C43);  // 30% opacity black
  static const Color quaternaryLabel = Color(0x2E3C3C43); // 18% opacity black

  // Aliases for backward compatibility
  static const Color textPrimary = label;
  static const Color textSecondary = secondaryLabel;
  static const Color textTertiary = tertiaryLabel;
  static const Color textLight = CupertinoColors.white;

  // Status Colors
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFCC00);
  static const Color error = Color(0xFFFF3B30);
  static const Color info = Color(0xFF007AFF);

  // Task Status Colors
  static const Color statusPending = Color(0xFF8E8E93); // iOS Gray
  static const Color statusAccepted = Color(0xFF007AFF); // iOS Blue
  static const Color statusCompleted = Color(0xFF34C759); // iOS Green
  static const Color statusCancelled = Color(0xFFFF3B30); // iOS Red

  // Background Colors
  static const Color background = Color(0xFFF2F2F7);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color groupedBackground = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);

  // Misc
  static const Color separator = Color(0x4A3C3C43);
  static const Color white = CupertinoColors.white;
  static const Color black = CupertinoColors.black;
}