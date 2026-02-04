import 'package:flutter/material.dart';

// ============================================================================
// COULEURS DE L'APPLICATION
// ============================================================================
class AppColors {
  // Couleurs principales
  static const primaryPurple = Color(0xFF6B46C1);
  static const primaryBlue = Color(0xFF3B82F6);
  static const lightPurple = Color(0xFFE9D8FD);
  static const lightBlue = Color(0xFFDBEAFE);

  // Couleurs de statut
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);

  // Couleurs de base
  static const white = Colors.white;
  static const background = Color(0xFFF5F5F7);
  
  // Couleurs de texte
  static const textDark = Color(0xFF1F2937);
  static const textLight = Color(0xFF6B7280);
  
  // Couleurs grises
  static const greyLight = Color(0xFFF3F4F6);
  static const greyMedium = Color(0xFF9CA3AF);
  static const greyDark = Color(0xFF4B5563);

  // Gradients
  static const purpleGradient = LinearGradient(
    colors: [primaryPurple, lightPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const blueGradient = LinearGradient(
    colors: [primaryBlue, lightBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ============================================================================
// TAILLES
// ============================================================================
class AppSizes {
  // Espacements
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Rayons de bordure
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;

  // Tailles d'icônes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;

  // Rayons supplémentaires
  static const double radiusFull = 50.0;
  static const double radiusLg = 20.0;
}

// ============================================================================
// STYLES DE TEXTE
// ============================================================================
class AppTextStyles {
  static const TextStyle h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: AppColors.textDark,
  );

  static const TextStyle bodyLight = TextStyle(
    fontSize: 14,
    color: AppColors.textLight,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textLight,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.textDark,
  );

  // Font family
  static const String fontFamily = 'SF Pro Display';
}

// ============================================================================
// OMBRES
// ============================================================================
class AppShadows {
  static const BoxShadow sm = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  static const BoxShadow md = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 8,
    offset: Offset(0, 4),
  );

  static const BoxShadow lg = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 16,
    offset: Offset(0, 8),
  );

  static const BoxShadow xl = BoxShadow(
    color: Color(0x1F000000),
    blurRadius: 24,
    offset: Offset(0, 12),
  );
}