# Guide d'intégration des modifications

## Comment intégrer les nouvelles fonctionnalités

### 1. Remplacer l'ancien flux de recherche

Dans votre fichier de navigation principal (par exemple `lib/screens/famille/parent_home_screen_new.dart` ou `lib/main.dart`), remplacez les références à l'ancien écran de recherche:

**Avant:**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const SearchTeacherScreen(),
  ),
);
```

**Après:**
```dart
import 'package:legrandprof/screens/famille/parent_find_teacher_flow_new.dart';

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const SearchTeacherScreenNew(),
  ),
);
```

### 2. Ajouter l'icône d'assistance dans vos AppBars

Dans tous les écrans côté parent où vous voulez l'icône d'assistance:

```dart
import 'package:legrandprof/widgets/assistance_bottom_sheet.dart';

AppBar(
  title: const Text('Mon écran'),
  actions: const [
    AssistanceIconButton(),  // Ajouter cette ligne
    SizedBox(width: 8),
  ],
)
```

### 3. Utiliser le bottom sheet d'assistance manuellement

Si vous voulez déclencher le bottom sheet depuis un bouton personnalisé:

```dart
import 'package:legrandprof/widgets/assistance_bottom_sheet.dart';

ElevatedButton(
  onPressed: () => AssistanceBottomSheet.show(context),
  child: const Text('Besoin d\'aide ?'),
)
```

### 4. Routes à ajouter dans votre fichier de routes

Si vous utilisez des routes nommées, ajoutez ces routes dans votre `MaterialApp`:

```dart
MaterialApp(
  routes: {
    '/search-teacher': (context) => const SearchTeacherScreenNew(),
    '/disponibilites': (context) => const DisponibilitesScreen(
      prenomEleve: 'Élève',
      nombreMatieres: 1,
    ),
    // ... autres routes
  },
)
```

### 5. Mise à jour des imports dans les fichiers existants

Assurez-vous d'ajouter ces imports dans les fichiers qui utilisent les nouvelles fonctionnalités:

```dart
// Pour l'assistance
import 'package:legrandprof/widgets/assistance_bottom_sheet.dart';

// Pour les classes et matières du Cameroun
import 'package:legrandprof/utils/cameroon_education.dart';

// Pour le modèle de sélection de matières
import 'package:legrandprof/models/matiere_selection.dart';

// Pour le nouveau flux de recherche
import 'package:legrandprof/screens/famille/parent_find_teacher_flow_new.dart';

// Pour les disponibilités
import 'package:legrandprof/screens/famille/disponibilites_screen.dart';
```

## Exemples d'utilisation

### Exemple 1: Bouton de recherche sur la page d'accueil

```dart
class ParentHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: const [
          AssistanceIconButton(),  // Icône d'assistance
          SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchTeacherScreenNew(),
              ),
            );
          },
          child: const Text('Trouver un professeur'),
        ),
      ),
    );
  }
}
```

### Exemple 2: Utiliser les données des classes

```dart
import 'package:legrandprof/utils/cameroon_education.dart';

class ClasseSelectionWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      hint: const Text('Sélectionner une classe'),
      items: CameroonEducation.toutesLesClasses.map((classe) {
        return DropdownMenuItem(
          value: classe,
          child: Text(classe),
        );
      }).toList(),
      onChanged: (value) {
        // Récupérer les matières pour cette classe
        final matieres = CameroonEducation.getMatieresPourClasse(value!);
        print('Matières disponibles: $matieres');
      },
    );
  }
}
```

### Exemple 3: Créer une demande avec plusieurs matières

```dart
import 'package:legrandprof/models/matiere_selection.dart';

void creerDemande() {
  final matieres = [
    MatiereSelection(
      nom: 'Mathématiques',
      nombreHeures: 2,
      nombreSeances: 3,
    ),
    MatiereSelection(
      nom: 'Physique-Chimie',
      nombreHeures: 1,
      nombreSeances: 2,
    ),
  ];

  // Calculer le total d'heures
  double totalHeures = 0;
  for (var matiere in matieres) {
    totalHeures += matiere.heuresParSemaine;
  }

  print('Total heures par semaine: $totalHeures');
  // Total: (2h × 3 séances) + (1h × 2 séances) = 8h/semaine
}
```

## Points d'attention

### 1. Navigation
- Le nouveau flux utilise `Navigator.push` pour la navigation entre les écrans
- La page de confirmation utilise `Navigator.popUntil` pour revenir à l'accueil
- Assurez-vous que votre route d'accueil est bien définie

### 2. Validation
- Le nombre minimum de jours de disponibilité = nombre de matières sélectionnées
- Chaque matière doit avoir au moins 1 séance par semaine
- Le prénom de l'élève est obligatoire (le nom a été supprimé)

### 3. Calcul des prix
- Prix de base: 2000 FCFA/heure
- Supplément pour 1ère et Terminale: +500 FCFA/heure
- Calcul mensuel: tarif × heures/semaine × 4 semaines

### 4. Personnalisation
Vous pouvez personnaliser:
- Les couleurs dans `lib/utils/app_colors.dart`
- Le numéro de téléphone dans `lib/widgets/assistance_bottom_sheet.dart`
- Les horaires d'assistance dans le même fichier
- Les tarifs dans `lib/screens/famille/parent_find_teacher_flow_new.dart`

## Tests recommandés

1. ✅ Tester la sélection d'une classe et vérifier les matières disponibles
2. ✅ Tester l'ajout de plusieurs matières avec différentes heures/séances
3. ✅ Tester la validation des disponibilités (minimum = nombre de matières)
4. ✅ Tester le bottom sheet d'assistance sur différents écrans
5. ✅ Tester le bouton "Retour à l'accueil" sur la page de confirmation
6. ✅ Tester le calcul du prix estimé avec différentes configurations

## Support

Pour toute question ou problème d'intégration, référez-vous à:
- `MODIFICATIONS_PARENT_FLOW.md` pour la liste complète des modifications
- Les commentaires dans le code source
- Les exemples dans ce guide
