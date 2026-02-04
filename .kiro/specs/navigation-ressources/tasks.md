# Implementation Plan

- [ ] 1. Configurer la route de navigation dans main.dart
  - Importer RessourcesScreen dans lib/main.dart
  - Ajouter la route '/prof/ressources' dans la méthode _buildRoutes()
  - Placer la route dans la section des routes professeur (après '/prof/date-premier-cours')
  - _Requirements: 2.1, 2.2_

- [ ] 2. Vérifier la navigation et le comportement
  - Tester la navigation depuis la carte Ressources vers RessourcesScreen
  - Vérifier que le bouton retour dans RessourcesScreen fonctionne correctement
  - Vérifier que l'onglet Profil reste actif après le retour
  - _Requirements: 1.1, 1.2, 1.3, 1.4_

- [ ]* 3. Tests de validation
  - Tester le cycle complet de navigation (Profil → Ressources → Retour)
  - Vérifier que la route gère correctement les cas d'erreur
  - Tester sur différents états de l'application
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 2.3_
