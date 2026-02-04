# Migration des Snackbars - Documentation

## Résumé des modifications

Toutes les snackbars du projet ont été migrées vers un système centralisé avec un design moderne et cohérent.

## Nouveau design des snackbars

### Caractéristiques visuelles
- **Border radius**: 25px (angles arrondis)
- **Marges**: 12px (left, right, bottom)
- **Hauteur minimale**: 60px
- **Icône**: Positionnée à gauche avec 12px d'espacement
- **Comportement**: Floating (flottant au-dessus du contenu)

### Types de snackbars

#### 1. Information (Info)
- **Couleur de fond**: `#D6E9FF` (bleu clair)
- **Couleur de l'icône**: `#2196F3` (bleu)
- **Couleur du texte**: `#1565C0` (bleu foncé)
- **Icône**: `Icons.info`

#### 2. Succès (Success)
- **Couleur de fond**: `#D4F4DD` (vert clair)
- **Couleur de l'icône**: `#4CAF50` (vert)
- **Couleur du texte**: `#2E7D32` (vert foncé)
- **Icône**: `Icons.check_circle`

#### 3. Erreur (Error)
- **Couleur de fond**: `#FFDAD6` (rouge clair)
- **Couleur de l'icône**: `#F44336` (rouge)
- **Couleur du texte**: `#C62828` (rouge foncé)
- **Icône**: `Icons.cancel`

#### 4. Avertissement (Warning)
- **Couleur de fond**: `#FFF4D6` (jaune clair)
- **Couleur de l'icône**: `#FFC107` (jaune/orange)
- **Couleur du texte**: `#F57C00` (orange foncé)
- **Icône**: `Icons.warning`

## Utilisation

### Import
```dart
import '../../utils/snackbar_helper.dart';
```

### Exemples d'utilisation

#### Snackbar d'information
```dart
SnackBarHelper.showInfo(
  context,
  message: 'Ceci est un message d\'information',
);
```

#### Snackbar de succès
```dart
SnackBarHelper.showSuccess(
  context,
  message: 'Opération réussie !',
);
```

#### Snackbar d'erreur
```dart
SnackBarHelper.showError(
  context,
  message: 'Une erreur s\'est produite',
);
```

#### Snackbar d'avertissement
```dart
SnackBarHelper.showWarning(
  context,
  message: 'Attention, vérifiez vos données',
);
```

#### Avec action personnalisée
```dart
SnackBarHelper.showInfo(
  context,
  message: 'Téléchargement en cours...',
  actionLabel: 'Annuler',
  onActionPressed: () {
    // Action à effectuer
  },
);
```

#### Avec durée personnalisée
```dart
SnackBarHelper.showSuccess(
  context,
  message: 'Sauvegardé !',
  duration: const Duration(seconds: 2),
);
```

## Fichiers modifiés

### Fichier helper créé
- `lib/utils/snackbar_helper.dart`

### Fichiers d'authentification
- `lib/screens/auth/login_screen.dart`

### Fichiers administrateur
- `lib/screens/admin/admin_panel_screen.dart`
- `lib/screens/admin/attribution_prof_screen.dart`
- `lib/screens/admin/gestion_demandes_screen.dart`
- `lib/screens/admin/gestion_finance_screen.dart`
- `lib/screens/admin/gestion_missions_screen.dart`
- `lib/screens/admin/gestion_utilisateurs_screen.dart`

### Fichiers professeur (30+ fichiers)
- `lib/screens/professeur/prof_home_screen.dart`
- `lib/screens/professeur/accepted_demands_screen.dart`
- `lib/screens/professeur/date_premier_cours_screen.dart`
- `lib/screens/professeur/declarer_cours_screen.dart`
- `lib/screens/professeur/declarer_seance_screen.dart`
- `lib/screens/professeur/evaluation_screen.dart`
- `lib/screens/professeur/ma_paie_screen.dart`
- `lib/screens/professeur/mission_detail_screen.dart`
- `lib/screens/professeur/modifier_adresse_screen.dart`
- `lib/screens/professeur/modifier_diplome_screen.dart`
- `lib/screens/professeur/modifier_piece_identite_screen.dart`
- `lib/screens/professeur/modifier_profil_screen.dart`
- `lib/screens/professeur/modifier_telephone_screen.dart`
- `lib/screens/professeur/programme_cours_form_screen.dart`
- `lib/screens/professeur/programme_cours_screen.dart`
- `lib/screens/professeur/proposition_detail_screen.dart`
- `lib/screens/professeur/rapport_seance_screen.dart`
- `lib/screens/professeur/remuneration_screen.dart`
- `lib/screens/professeur/ressources_screen.dart`
- `lib/screens/professeur/teacher_demands_list_screen.dart`

### Fichiers famille
- `lib/screens/famille/about_us_screen.dart`
- `lib/screens/famille/course_reports_screen.dart`
- `lib/screens/famille/parent_enfants_messages_system.dart`
- `lib/screens/famille/parent_find_teacher_flow.dart`
- `lib/screens/famille/parent_teacher_profile_screen.dart`
- `lib/screens/famille/teacher_search_screen.dart`

### Fichiers recherche & demandes
- `lib/recherche&demandes/demande_cours_screen.dart`

## Total
- **1 fichier helper créé**
- **33+ fichiers modifiés**
- **Tous les snackbars du projet ont été migrés**

## Avantages de cette migration

1. **Cohérence visuelle**: Toutes les snackbars ont le même design
2. **Maintenabilité**: Un seul endroit pour modifier le design
3. **Facilité d'utilisation**: API simple et intuitive
4. **Accessibilité**: Icônes et couleurs distinctes pour chaque type
5. **Flexibilité**: Support des actions et durées personnalisées
