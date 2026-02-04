import 'package:flutter/material.dart';

class AppColors {
  // Couleurs principales
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF4834DF);
  
  // --- Alias/variantes ajoutées pour compatibilité ---
  // Ces alias correspondent aux noms utilisés ailleurs dans le projet.
  // Ils pointent vers les couleurs déjà définies pour ne pas casser le design.
  static const Color primaryPurple = primary; // alias pour primary
  static const Color primaryBlue = Color(0xFF1565C0); // bleu par défaut
  // --- fin alias ---

  // Couleurs de fond
  static const Color background = Color(0xFFF5F7FA);
  static const Color cardBackground = Colors.white;
  
  // Couleurs de statut
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFA726);
  static const Color error = Color(0xFFE53935);
  static const Color pending = Color(0xFFFF9800);
  static const Color accepted = Color(0xFF4CAF50);
  static const Color rejected = Color(0xFFE53935);
  
  // Couleurs de texte
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFBDC3C7);

  // Alias ajouté : textDark (utilisé partout)
  static const Color textDark = textPrimary;

  // Couleurs d'accent
  static const Color accent1 = Color(0xFFFF6B6B);
  static const Color accent2 = Color(0xFF4ECDC4);
  static const Color accent3 = Color(0xFFFFE66D);
  
  // Couleurs de bordure
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);

  // greyLight existait déjà (on conserve), on ajoute greyMedium alias:
  static const Color greyLight = Color(0xFFF5F5F5);
  static const Color greyMedium = Color(0xFF9E9E9E);

  // Les champs error et success existent déjà (gardés tels quels).
}
 
class GradientColors {
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primary, AppColors.secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient warning = LinearGradient(
    colors: [Color(0xFFFFB74D), Color(0xFFFFA726)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
