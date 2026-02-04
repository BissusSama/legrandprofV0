# Guide de test des modifications

## Comment tester les nouvelles fonctionnalités

### Option 1: Utiliser l'écran de test dédié

Un écran de test a été créé pour faciliter la vérification de toutes les fonctionnalités.

**Pour y accéder:**

1. Ajoutez cette route temporaire dans votre `main.dart` ou fichier de navigation:

```dart
import 'package:legrandprof/screens/famille/test_new_flow_screen.dart';

// Dans votre MaterialApp
MaterialApp(
  routes: {
    '/test-flow': (context) => const TestNewFlowScreen(),
    // ... autres routes
  },
)
```

2. Naviguez vers cet écran:

```dart
Navigator.pushNamed(context, '/test-flow');
```

3. L'écran de test contient 4 boutons pour tester:
   - Le nouveau flux de recherche complet
   - Le bottom sheet d'assistance
   - La liste des classes du Cameroun
   - Les matières par classe

### Option 2: Tests manuels étape par étape

#### Test 1: Suppression du champ "Nom de l'élève" ✅

1. Ouvrir `RechercheProfScreen`
2. Vérifier que seul le champ "Prénom de l'élève" est présent
3. Le champ "Nom de l'élève" ne doit plus apparaître

**Fichier à vérifier:** `lib/recherche&demandes/recherche_prof_screen.dart`

#### Test 2: Menu déroulant des classes ✅

1. Ouvrir l'écran de recherche
2. Cliquer sur le champ "Classe"
3. Vérifier que le menu déroulant affiche:
   - Premier cycle: 6ème, 5ème, 4ème, 3ème
   - Second cycle: 2nde A/C, 1ère A/C/D, Terminale A/C/D

**Fichiers à vérifier:**
- `lib/recherche&demandes/recherche_prof_screen.dart`
- `lib/utils/cameroon_education.dart`

#### Test 3: Sélection multiple de matières ✅

1. Ouvrir `SearchTeacherScreenNew`
2. Sélectionner une classe
3. Cliquer sur "Ajouter" dans la section Matières
4. Sélectionner plusieurs matières
5. Pour chaque matière, vérifier:
   - Possibilité de choisir le nombre d'heures (1-5)
   - Possibilité de choisir le nombre de séances (1-7)
   - Affichage du total heures/semaine
   - Possibilité de supprimer la matière

**Fichiers à vérifier:**
- `lib/screens/famille/parent_find_teacher_flow_new.dart`
- `lib/models/matiere_selection.dart`

#### Test 4: Message de disponibilité dynamique ✅

1. Sélectionner N matières (par exemple 3)
2. Continuer vers la page de disponibilités
3. Vérifier que le message affiche:
   - "Vous devez définir au moins 3 jours de disponibilité pour les 3 matières choisies"
4. Essayer de continuer avec moins de 3 jours sélectionnés
5. Vérifier que l'erreur s'affiche

**Fichiers à vérifier:**
- `lib/screens/famille/disponibilites_screen.dart`
- `lib/recherche&demandes/demande_cours_screen.dart`

#### Test 5: Bottom sheet d'assistance ✅

1. Sur n'importe quel écran avec l'icône casque
2. Cliquer sur l'icône (en haut à droite)
3. Vérifier que le bottom sheet s'affiche:
   - Au centre de l'écran
   - Avec des marges à gauche et à droite
   - Avec le titre "Besoin d'assistance ?"
   - Avec les horaires corrects
   - Avec le bouton d'appel (6 77 66 55 44)
   - Avec le bouton "Laisser un message"

**Fichier à vérifier:** `lib/widgets/assistance_bottom_sheet.dart`

#### Test 6: Page de confirmation avec retour ✅

1. Compléter tout le flux de recherche
2. Arriver à la page de confirmation
3. Vérifier la présence de:
   - Icône de succès (cercle vert avec check)
   - Message "Demande prise en compte !"
   - Bouton "Retour à l'accueil"
   - Bouton "Voir mes demandes"
4. Cliquer sur "Retour à l'accueil"
5. Vérifier que l'utilisateur revient bien à la page d'accueil

**Fichiers à vérifier:**
- `lib/screens/famille/disponibilites_screen.dart` (DemandeConfirmationScreen)
- `lib/recherche&demandes/demande_cours_screen.dart` (DemandeConfirmationScreenSimple)

### Option 3: Tests automatisés (à implémenter)

Créez des tests unitaires et d'intégration:

```dart
// test/models/matiere_selection_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:legrandprof/models/matiere_selection.dart';

void main() {
  group('MatiereSelection', () {
    test('calcule correctement les heures par semaine', () {
      final matiere = MatiereSelection(
        nom: 'Mathématiques',
        nombreHeures: 2,
        nombreSeances: 3,
      );
      
      expect(matiere.heuresParSemaine, 6.0);
    });

    test('validation correcte', () {
      final matiereValide = MatiereSelection(
        nom: 'Français',
        nombreHeures: 1,
        nombreSeances: 1,
      );
      
      expect(matiereValide.isValid, true);
    });
  });
}
```

```dart
// test/utils/cameroon_education_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:legrandprof/utils/cameroon_education.dart';

void main() {
  group('CameroonEducation', () {
    test('contient toutes les classes', () {
      expect(CameroonEducation.toutesLesClasses.length, 12);
    });

    test('retourne les bonnes matières pour Terminale C', () {
      final matieres = CameroonEducation.getMatieresPourClasse('Terminale C');
      
      expect(matieres.contains('Mathématiques'), true);
      expect(matieres.contains('Physique-Chimie'), true);
    });
  });
}
```

## Checklist de validation

Avant de considérer les modifications comme complètes, vérifiez:

- [ ] Le champ "Nom de l'élève" a été supprimé
- [ ] Le menu déroulant des classes fonctionne
- [ ] Toutes les classes du Cameroun sont présentes
- [ ] La sélection multiple de matières fonctionne
- [ ] Les heures et séances par matière sont configurables
- [ ] Le minimum d'1 séance par matière est respecté
- [ ] Le calcul du prix estimé est correct
- [ ] Le message de disponibilité est dynamique
- [ ] Le nombre minimum de jours = nombre de matières
- [ ] Le bottom sheet d'assistance s'affiche correctement
- [ ] L'icône casque est présente sur tous les écrans parent
- [ ] Le bouton d'appel fonctionne
- [ ] La page de confirmation s'affiche
- [ ] Le bouton "Retour à l'accueil" fonctionne
- [ ] Aucune erreur de compilation
- [ ] Aucun warning dans la console

## Scénarios de test complets

### Scénario 1: Recherche simple (1 matière)

1. Ouvrir l'écran de recherche
2. Entrer le prénom: "Jean"
3. Sélectionner classe: "6ème"
4. Ajouter matière: "Mathématiques"
5. Configurer: 2h, 2 séances/semaine
6. Entrer téléphone: "677123456"
7. Entrer adresse: "Yaoundé"
8. Vérifier prix estimé: 2000 × 4h × 4 semaines = 32,000 FCFA
9. Continuer vers disponibilités
10. Sélectionner au moins 1 jour
11. Confirmer
12. Vérifier page de confirmation
13. Retour à l'accueil

### Scénario 2: Recherche multiple (3 matières)

1. Ouvrir l'écran de recherche
2. Entrer le prénom: "Marie"
3. Sélectionner classe: "Terminale C"
4. Ajouter matière 1: "Mathématiques" (2h, 3 séances)
5. Ajouter matière 2: "Physique-Chimie" (1h, 2 séances)
6. Ajouter matière 3: "SVT" (1h, 1 séance)
7. Total: (2×3) + (1×2) + (1×1) = 9h/semaine
8. Vérifier prix: 2500 × 9 × 4 = 90,000 FCFA (avec supplément Terminale)
9. Continuer vers disponibilités
10. Essayer avec 2 jours → Erreur attendue
11. Sélectionner 3 jours → OK
12. Confirmer et vérifier

### Scénario 3: Test du bottom sheet

1. Sur n'importe quel écran
2. Cliquer sur l'icône casque
3. Vérifier l'affichage
4. Cliquer sur "Appeler" → Doit ouvrir le dialer
5. Fermer et rouvrir
6. Cliquer sur "Laisser un message"
7. Vérifier le comportement

## Problèmes connus et solutions

### Problème: Le bottom sheet ne s'affiche pas au centre

**Solution:** Vérifier que le widget utilise bien `margin: EdgeInsets.symmetric(horizontal: 20, vertical: 100)`

### Problème: Les matières ne se chargent pas

**Solution:** Vérifier que la classe est bien sélectionnée avant d'ajouter des matières

### Problème: Le calcul du prix est incorrect

**Solution:** Vérifier la formule: `tarifHoraire × heuresParSemaine × 4`

### Problème: La validation des disponibilités ne fonctionne pas

**Solution:** Vérifier que `widget.nombreMatieres` est bien passé au constructeur

## Commandes utiles

```bash
# Vérifier les erreurs de compilation
flutter analyze

# Lancer l'application
flutter run

# Nettoyer et reconstruire
flutter clean
flutter pub get
flutter run

# Lancer les tests
flutter test

# Vérifier le formatage
flutter format lib/
```

## Support

Si vous rencontrez des problèmes:

1. Vérifiez les fichiers de documentation:
   - `MODIFICATIONS_PARENT_FLOW.md`
   - `INTEGRATION_GUIDE.md`
   - Ce fichier (`TESTING_GUIDE.md`)

2. Vérifiez les diagnostics:
   ```bash
   flutter analyze
   ```

3. Vérifiez les imports dans vos fichiers

4. Assurez-vous que toutes les dépendances sont installées:
   ```bash
   flutter pub get
   ```
