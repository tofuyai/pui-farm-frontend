import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  // Font Family - Inter
  static String get fontFamily => GoogleFonts.inter().fontFamily!;
  static String get fontFamilyOutfit => GoogleFonts.outfit().fontFamily!;

  // Large Title (iOS Style)
  static TextStyle largeTitle({Color? color}) => GoogleFonts.outfit(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: color ?? CupertinoColors.label,
        letterSpacing: -0.5,
      );

  // Title 1
  static TextStyle title1({Color? color}) => GoogleFonts.outfit(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color ?? CupertinoColors.label,
        letterSpacing: -0.5,
      );

  // Title 2
  static TextStyle title2({Color? color}) => GoogleFonts.outfit(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color ?? CupertinoColors.label,
        letterSpacing: -0.3,
      );

  // Title 3
  static TextStyle title3({Color? color}) => GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color ?? CupertinoColors.label,
        letterSpacing: -0.2,
      );

  // Headline
  static TextStyle headline({Color? color}) => GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: color ?? CupertinoColors.label,
      );

  // Body
  static TextStyle body({Color? color}) => GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: color ?? CupertinoColors.label,
      );

  // Callout
  static TextStyle callout({Color? color}) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color ?? CupertinoColors.label,
      );

  // Subheadline
  static TextStyle subheadline({Color? color}) => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: color ?? CupertinoColors.secondaryLabel,
      );

  // Footnote
  static TextStyle footnote({Color? color}) => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: color ?? CupertinoColors.secondaryLabel,
      );

  // Caption 1
  static TextStyle caption1({Color? color}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? CupertinoColors.tertiaryLabel,
      );

  // Caption 2
  static TextStyle caption2({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: color ?? CupertinoColors.tertiaryLabel,
      );

  // Button Text
  static TextStyle button({Color? color}) => GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: color ?? CupertinoColors.white,
      );

  // Number Display (for stats)
  static TextStyle numberDisplay({Color? color}) => GoogleFonts.outfit(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        color: color ?? CupertinoColors.label,
        letterSpacing: -1,
      );

  // Number Large
  static TextStyle numberLarge({Color? color}) => GoogleFonts.outfit(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: color ?? CupertinoColors.label,
      );

  // Number Medium
  static TextStyle numberMedium({Color? color}) => GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: color ?? CupertinoColors.label,
      );
}