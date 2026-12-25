import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors Extracted Directly from IJAR+ Logo
  static const Color navy = Color(0xFF182840);      // Logo Navy Blue
  static const Color softGold = Color(0xFFC0A058);  // Logo Sand Gold
  static const Color warmBeige = Color(0xFFEFE8DB); // Warm Beige Accent

  // Derived Colors
  static const Color navyDark = Color(0xFF0F1A2B);   // Deep Navy
  static const Color navyLight = Color(0xFF2A3F60);  // Medium Navy
  static const Color beigeLight = Color(0xFFFAF8F5); // Light surface background
  static const Color goldDark = Color(0xFFA58638);   // Darker Gold for text contrast
  static const Color goldLight = Color(0xFFE2CE9C);  // Soft gold tint
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textLight = Color(0xFFF5F5F5);
  
  // Functional Colors
  static const Color successGreen = Color(0xFF2ECC71);
  static const Color warningOrange = Color(0xFFE67E22);
  static const Color errorRed = Color(0xFFE74C3C);
  static const Color infoBlue = Color(0xFF3498DB);

  // Grayscale
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grayLight = Color(0xFFF4F4F4);
  static const Color grayMedium = Color(0xFFCCCCCC);
  static const Color grayDark = Color(0xFF4A4A4A);

  // Background Colors
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color sectionBackground = Color(0xFFF8F5F2);
  
  // Border and divider
  static const Color borderLight = Color(0xFFE6E2D8);
  static const Color dividerLine = Color(0xFFEAE6DC);

  // Gradient definitions
  static const LinearGradient navyToBeigeGradient = LinearGradient(
    colors: [navy, warmBeige],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldAccentGradient = LinearGradient(
    colors: [softGold, goldDark],
    stops: [0.0, 1.0],
  );
}
