import 'package:cloud_firestore/cloud_firestore.dart';

/// Script pour initialiser les données de base dans Firestore
/// À exécuter UNE SEULE FOIS après la configuration initiale
class FirestoreInitializer {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialiser toutes les données de base
  Future<void> initializeAll() async {
    print('🚀 Début de l\'initialisation Firestore...');
    
    try {
      await initializeMatieres();
      await initializeClasses();
      await initializeMatiereClasses();
      
      print('✅ Initialisation terminée avec succès!');
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation: $e');
      rethrow;
    }
  }

  /// Créer les matières de base
  Future<void> initializeMatieres() async {
    print('📚 Création des matières...');
    
    final matieres = [
      {
        'matiereId': 'maths',
        'nom': 'Mathématiques',
        'code': 'MATH',
        'description': 'Algèbre, géométrie, analyse',
        'icone': '🔢',
        'couleur': '#3B82F6',
        'cycles': [
          {
            'id': 'primaire',
            'nom': 'Primaire',
            'classes': ['CE1', 'CE2', 'CM1', 'CM2']
          },
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['6e', '5e', '4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleC', 'TleD', 'TleA']
          }
        ],
        'actif': true,
        'ordre': 1,
      },
      {
        'matiereId': 'physique',
        'nom': 'Physique',
        'code': 'PHYS',
        'description': 'Mécanique, électricité, optique',
        'icone': '⚡',
        'couleur': '#10B981',
        'cycles': [
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleC', 'TleD']
          }
        ],
        'actif': true,
        'ordre': 2,
      },
      {
        'matiereId': 'chimie',
        'nom': 'Chimie',
        'code': 'CHIM',
        'description': 'Chimie organique, minérale',
        'icone': '🧪',
        'couleur': '#8B5CF6',
        'cycles': [
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleC', 'TleD']
          }
        ],
        'actif': true,
        'ordre': 3,
      },
      {
        'matiereId': 'svt',
        'nom': 'SVT',
        'code': 'SVT',
        'description': 'Sciences de la vie et de la terre',
        'icone': '🌿',
        'couleur': '#059669',
        'cycles': [
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['6e', '5e', '4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleD']
          }
        ],
        'actif': true,
        'ordre': 4,
      },
      {
        'matiereId': 'francais',
        'nom': 'Français',
        'code': 'FR',
        'description': 'Grammaire, littérature, expression écrite',
        'icone': '📖',
        'couleur': '#EF4444',
        'cycles': [
          {
            'id': 'primaire',
            'nom': 'Primaire',
            'classes': ['CE1', 'CE2', 'CM1', 'CM2']
          },
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['6e', '5e', '4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleA', 'TleC', 'TleD']
          }
        ],
        'actif': true,
        'ordre': 5,
      },
      {
        'matiereId': 'anglais',
        'nom': 'Anglais',
        'code': 'ANG',
        'description': 'Langue anglaise, expression orale et écrite',
        'icone': '🇬🇧',
        'couleur': '#F59E0B',
        'cycles': [
          {
            'id': 'primaire',
            'nom': 'Primaire',
            'classes': ['CE1', 'CE2', 'CM1', 'CM2']
          },
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['6e', '5e', '4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleA', 'TleC', 'TleD']
          }
        ],
        'actif': true,
        'ordre': 6,
      },
      {
        'matiereId': 'philo',
        'nom': 'Philosophie',
        'code': 'PHILO',
        'description': 'Méthodologie, dissertation philosophique',
        'icone': '🤔',
        'couleur': '#6366F1',
        'cycles': [
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['TleA', 'TleC', 'TleD']
          }
        ],
        'actif': true,
        'ordre': 7,
      },
      {
        'matiereId': 'histgeo',
        'nom': 'Histoire-Géographie',
        'code': 'HG',
        'description': 'Histoire et géographie',
        'icone': '🌍',
        'couleur': '#14B8A6',
        'cycles': [
          {
            'id': 'college',
            'nom': 'Collège',
            'classes': ['6e', '5e', '4e', '3e']
          },
          {
            'id': 'lycee',
            'nom': 'Lycée',
            'classes': ['2nde', '1ere', 'TleA']
          }
        ],
        'actif': true,
        'ordre': 8,
      },
    ];

    for (var matiere in matieres) {
      await _firestore
          .collection('matieres')
          .doc(matiere['matiereId'] as String)
          .set(matiere);
      print('  ✓ ${matiere['nom']} créée');
    }
  }

  /// Créer les classes
  Future<void> initializeClasses() async {
    print('🎓 Création des classes...');
    
    final classes = [
      // Primaire
      {'classeId': 'CE1', 'nom': 'CE1', 'cycleId': 'primaire', 'cycleName': 'Primaire', 'niveau': 1, 'ordre': 1},
      {'classeId': 'CE2', 'nom': 'CE2', 'cycleId': 'primaire', 'cycleName': 'Primaire', 'niveau': 2, 'ordre': 2},
      {'classeId': 'CM1', 'nom': 'CM1', 'cycleId': 'primaire', 'cycleName': 'Primaire', 'niveau': 3, 'ordre': 3},
      {'classeId': 'CM2', 'nom': 'CM2', 'cycleId': 'primaire', 'cycleName': 'Primaire', 'niveau': 4, 'ordre': 4},
      
      // Collège
      {'classeId': '6e', 'nom': 'Sixième', 'cycleId': 'college', 'cycleName': 'Collège', 'niveau': 5, 'ordre': 5},
      {'classeId': '5e', 'nom': 'Cinquième', 'cycleId': 'college', 'cycleName': 'Collège', 'niveau': 6, 'ordre': 6},
      {'classeId': '4e', 'nom': 'Quatrième', 'cycleId': 'college', 'cycleName': 'Collège', 'niveau': 7, 'ordre': 7},
      {'classeId': '3e', 'nom': 'Troisième', 'cycleId': 'college', 'cycleName': 'Collège', 'niveau': 8, 'ordre': 8},
      
      // Lycée
      {'classeId': '2nde', 'nom': 'Seconde', 'cycleId': 'lycee', 'cycleName': 'Lycée', 'niveau': 9, 'ordre': 9},
      {'classeId': '1ere', 'nom': 'Première', 'cycleId': 'lycee', 'cycleName': 'Lycée', 'niveau': 10, 'ordre': 10},
      {'classeId': 'TleA', 'nom': 'Terminale A', 'cycleId': 'lycee', 'cycleName': 'Lycée', 'niveau': 11, 'ordre': 11},
      {'classeId': 'TleC', 'nom': 'Terminale C', 'cycleId': 'lycee', 'cycleName': 'Lycée', 'niveau': 12, 'ordre': 12},
      {'classeId': 'TleD', 'nom': 'Terminale D', 'cycleId': 'lycee', 'cycleName': 'Lycée', 'niveau': 13, 'ordre': 13},
    ];

    for (var classe in classes) {
      await _firestore
          .collection('classes')
          .doc(classe['classeId'] as String)
          .set(classe);
      print('  ✓ ${classe['nom']} créée');
    }
  }

  /// Créer les associations matière-classe avec tarifs
  Future<void> initializeMatiereClasses() async {
    print('💰 Création des tarifs matière-classe...');
    
    // Tarifs en FCFA par heure
    final tarifsBase = {
      'primaire': 1500,
      'college': 2000,
      'lycee_normal': 2500,
      'lycee_terminale': 3000,
    };

    final matiereClasses = [
      // Mathématiques
      {'matiereId': 'maths', 'classeId': 'CE1', 'tarif': tarifsBase['primaire']},
      {'matiereId': 'maths', 'classeId': 'CE2', 'tarif': tarifsBase['primaire']},
      {'matiereId': 'maths', 'classeId': 'CM1', 'tarif': tarifsBase['primaire']},
      {'matiereId': 'maths', 'classeId': 'CM2', 'tarif': tarifsBase['primaire']},
      {'matiereId': 'maths', 'classeId': '6e', 'tarif': tarifsBase['college']},
      {'matiereId': 'maths', 'classeId': '5e', 'tarif': tarifsBase['college']},
      {'matiereId': 'maths', 'classeId': '4e', 'tarif': tarifsBase['college']},
      {'matiereId': 'maths', 'classeId': '3e', 'tarif': tarifsBase['college']},
      {'matiereId': 'maths', 'classeId': '2nde', 'tarif': tarifsBase['lycee_normal']},
      {'matiereId': 'maths', 'classeId': '1ere', 'tarif': tarifsBase['lycee_normal']},
      {'matiereId': 'maths', 'classeId': 'TleC', 'tarif': tarifsBase['lycee_terminale']},
      {'matiereId': 'maths', 'classeId': 'TleD', 'tarif': tarifsBase['lycee_terminale']},
      {'matiereId': 'maths', 'classeId': 'TleA', 'tarif': tarifsBase['lycee_terminale']},
      
      // Physique
      {'matiereId': 'physique', 'classeId': '4e', 'tarif': tarifsBase['college']},
      {'matiereId': 'physique', 'classeId': '3e', 'tarif': tarifsBase['college']},
      {'matiereId': 'physique', 'classeId': '2nde', 'tarif': tarifsBase['lycee_normal']},
      {'matiereId': 'physique', 'classeId': '1ere', 'tarif': tarifsBase['lycee_normal']},
      {'matiereId': 'physique', 'classeId': 'TleC', 'tarif': tarifsBase['lycee_terminale']},
      {'matiereId': 'physique', 'classeId': 'TleD', 'tarif': tarifsBase['lycee_terminale']},
      
      // ... Ajouter les autres matières de la même manière
    ];

    for (var mc in matiereClasses) {
      final matiereId = mc['matiereId'] as String;
      final classeId = mc['classeId'] as String;
      final docId = '$matiereId-$classeId';
      
      // Récupérer les infos depuis Firestore
      final matiereDoc = await _firestore.collection('matieres').doc(matiereId).get();
      final classeDoc = await _firestore.collection('classes').doc(classeId).get();
      
      if (matiereDoc.exists && classeDoc.exists) {
        await _firestore.collection('matiereClasses').doc(docId).set({
          'matiereClasseId': docId,
          'matiereId': matiereId,
          'matiereName': matiereDoc.data()!['nom'],
          'classeId': classeId,
          'classeName': classeDoc.data()!['nom'],
          'cycleId': classeDoc.data()!['cycleId'],
          'tauxHoraire': mc['tarif'],
          'dureeStandard': 10, // 10 heures par défaut
          'actif': true,
        });
        print('  ✓ $docId créé (${mc['tarif']} FCFA/h)');
      }
    }
  }
}

/// Fonction helper pour exécuter l'initialisation
Future<void> runFirestoreInit() async {
  final initializer = FirestoreInitializer();
  await initializer.initializeAll();
}