# Modifications du flux parent - Recherche de professeur

## Résumé des modifications

### 1. ✅ Suppression du champ "Nom de l'élève"
- **Fichier modifié**: `lib/recherche&demandes/recherche_prof_screen.dart`
- Le champ "Nom de l'élève" a été retiré du formulaire de recherche
- Seul le prénom de l'élève est maintenant demandé

### 2. ✅ Message de disponibilité dynamique
- **Fichiers modifiés**: 
  - `lib/recherche&demandes/demande_cours_screen.dart`
  - `lib/screens/famille/disponibilites_screen.dart`
- Le message affiche maintenant: "Vous devez définir au moins n jours de disponibilité pour les n matières choisies"
- Le nombre minimum de jours requis correspond au nombre de matières sélectionnées

### 3. ✅ Bottom sheet d'assistance
- **Nouveau fichier**: `lib/widgets/assistance_bottom_sheet.dart`
- Widget réutilisable `AssistanceBottomSheet` qui affiche:
  - Titre "Besoin d'assistance ?"
  - Horaires de disponibilité des conseillers
  - Bouton d'appel téléphonique (6 77 66 55 44)
  - Bouton "Laisser un message"
- Widget `AssistanceIconButton` avec icône de casque (headset)
- Le bottom sheet s'affiche au centre avec des marges à gauche et à droite
- Intégré dans tous les écrans de recherche parent

### 4. ✅ Sélection multiple de matières avec heures et séances
- **Nouveau fichier**: `lib/models/matiere_selection.dart`
- **Nouveau fichier**: `lib/screens/famille/parent_find_teacher_flow_new.dart`
- Permet de sélectionner plusieurs matières
- Pour chaque matière:
  - Nombre d'heures par séance (1 à 5 heures)
  - Nombre de séances par semaine (1 à 7 séances)
  - Minimum obligatoire: 1 séance par matière
- Calcul automatique du total d'heures par semaine
- Calcul du prix estimé basé sur toutes les matières

### 5. ✅ Menu déroulant des classes du Cameroun
- **Nouveau fichier**: `lib/utils/cameroon_education.dart`
- Contient toutes les classes de l'enseignement camerounais:
  - **Premier cycle**: 6ème, 5ème, 4ème, 3ème
  - **Second cycle - Série A**: 2nde A, 1ère A, Terminale A
  - **Second cycle - Série C**: 2nde C, 1ère C, Terminale C
  - **Second cycle - Série D**: 1ère D, Terminale D
- Matières adaptées selon la classe et la série sélectionnée
- Menu déroulant remplace le champ texte libre

### 6. ✅ Page de confirmation avec bouton retour
- **Fichiers modifiés**:
  - `lib/screens/famille/disponibilites_screen.dart` (nouvelle page de confirmation)
  - `lib/recherche&demandes/demande_cours_screen.dart` (page de confirmation simple)
- Affiche un message de succès
- Bouton "Retour à l'accueil" pour revenir à la page principale
- Bouton secondaire "Voir mes demandes" (à implémenter)

## Nouveaux fichiers créés

1. `lib/widgets/assistance_bottom_sheet.dart` - Widget d'assistance réutilisable
2. `lib/utils/cameroon_education.dart` - Données des classes et matières du Cameroun
3. `lib/models/matiere_selection.dart` - Modèle pour gérer les matières avec heures/séances
4. `lib/screens/famille/parent_find_teacher_flow_new.dart` - Nouveau flux de recherche complet
5. `lib/screens/famille/disponibilites_screen.dart` - Page de disponibilités et confirmation

## Fichiers modifiés

1. `lib/recherche&demandes/recherche_prof_screen.dart`
   - Ajout de l'icône d'assistance
   - Suppression du champ "Nom de l'élève"
   - Menu déroulant pour les classes

2. `lib/recherche&demandes/demande_cours_screen.dart`
   - Ajout de l'icône d'assistance
   - Message de disponibilité dynamique
   - Page de confirmation avec bouton retour

## Utilisation

### Pour utiliser le nouveau flux complet:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const SearchTeacherScreenNew(),
  ),
);
```

### Pour afficher le bottom sheet d'assistance n'importe où:
```dart
// Option 1: Utiliser le widget bouton
const AssistanceIconButton()

// Option 2: Afficher directement
AssistanceBottomSheet.show(context);
```

### Pour obtenir les classes et matières:
```dart
// Toutes les classes
final classes = CameroonEducation.toutesLesClasses;

// Matières pour une classe spécifique
final matieres = CameroonEducation.getMatieresPourClasse('Terminale C');
```

## Notes importantes

- Le calcul du prix estimé prend en compte:
  - Le tarif horaire de base (2000 FCFA)
  - Un supplément pour les classes de 1ère et Terminale (+500 FCFA)
  - Le nombre total d'heures par semaine (toutes matières confondues)
  - Calcul sur 4 semaines pour le prix mensuel

- La validation des disponibilités exige maintenant un nombre de jours égal au nombre de matières sélectionnées

- L'icône d'assistance (casque) est disponible dans tous les écrans du flux parent

## Dépendances requises

Assurez-vous que ces packages sont dans votre `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  intl: ^0.18.0
  url_launcher: ^6.1.0  # Pour l'appel téléphonique
```
