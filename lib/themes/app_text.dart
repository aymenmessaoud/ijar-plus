import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppText {
  // Base font - using system fonts or Google Fonts if added
  static const String fontFamily = 'Roboto'; // Can be replaced with 'Arabic' or imported font
  
  // Heading styles
  static TextStyle headingLarge = const TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  static TextStyle headingMedium = const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
    height: 1.3,
  );

  static TextStyle headingSmall = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
    height: 1.3,
  );

  // Body text styles
  static TextStyle bodyLarge = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static TextStyle bodySmall = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  // Caption and small text
  static TextStyle caption = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // Button styles
  static TextStyle buttonLarge = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static TextStyle buttonText = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  // Special styles
  static TextStyle priceStyle = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.softGold,
  );

  static TextStyle locationStyle = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.navy,
  );
}
