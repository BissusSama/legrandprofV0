import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Modèle Élève
class Eleve {
  final String eleveId;
  final String familleId;
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final int age;
  final String classeId;
  final String classeName;
  final String cycleId;
  final Map<String, dynamic> profil;
  final Map<String, dynamic> disponibilites;
  final DateTime createdAt;
  final DateTime updatedAt;

  Eleve({
    required this.eleveId,
    required this.familleId,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.age,
    required this.classeId,
    required this.classeName,
    required this.cycleId,
    required this.profil,
    required this.disponibilites,
    required this.createdAt,
    required this.updatedAt,
  });

  // Créer depuis Firestore
  factory Eleve.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return Eleve(
      eleveId: doc.id,
      familleId: data['familleId'] ?? '',
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      dateNaissance: (data['dateNaissance'] as Timestamp).toDate(),
      age: data['age'] ?? 0,
      classeId: data['classeId'] ?? '',
      classeName: data['classeName'] ?? '',
      cycleId: data['cycleId'] ?? '',
      profil: data['profil'] ?? {},
      disponibilites: data['disponibilites'] ?? {},
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convertir en Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'familleId': familleId,
      'nom': nom,
      'prenom': prenom,
      'dateNaissance': Timestamp.fromDate(dateNaissance),
      'age': age,
      'classeId': classeId,
      'classeName': classeName,
      'cycleId': cycleId,
      'profil': profil,
      'disponibilites': disponibilites,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Nom complet
  String get nomComplet => '$prenom $nom';
}

/// Service de gestion des élèves
class EleveService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Référence collection élèves
  CollectionReference get _elevesCollection => _firestore.collection('eleves');

  /// Créer un nouvel élève
  Future<String> createEleve({
    required String nom,
    required String prenom,
    required DateTime dateNaissance,
    required String classeId,
    required String classeName,
    required String cycleId,
    Map<String, dynamic>? profil,
    Map<String, dynamic>? disponibilites,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Utilisateur non connecté');

      // Calculer l'âge
      final age = DateTime.now().year - dateNaissance.year;

      // Créer le document
      final docRef = await _elevesCollection.add({
        'familleId': userId,
        'nom': nom,
        'prenom': prenom,
        'dateNaissance': Timestamp.fromDate(dateNaissance),
        'age': age,
        'classeId': classeId,
        'classeName': classeName,
        'cycleId': cycleId,
        'profil': profil ?? {
          'motivation': 'moyenne',
          'autonomie': 'moyenne',
          'comportement': 'moyen',
          'dernieresNotes': {},
        },
        'disponibilites': disponibilites ?? {},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return docRef.id;
    } catch (e) {
      print('Erreur création élève: $e');
      rethrow;
    }
  }

  /// Récupérer tous les élèves d'une famille
  Stream<List<Eleve>> getElevesByFamille() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _elevesCollection
        .where('familleId', isEqualTo: userId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Eleve.fromFirestore(doc)).toList();
    });
  }

  /// Récupérer un élève par ID
  Future<Eleve?> getEleveById(String eleveId) async {
    try {
      final doc = await _elevesCollection.doc(eleveId).get();
      if (doc.exists) {
        return Eleve.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erreur récupération élève: $e');
      return null;
    }
  }

  /// Mettre à jour un élève
  Future<void> updateEleve(String eleveId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _elevesCollection.doc(eleveId).update(updates);
    } catch (e) {
      print('Erreur mise à jour élève: $e');
      rethrow;
    }
  }

  /// Mettre à jour le profil d'un élève
  Future<void> updateProfilEleve({
    required String eleveId,
    String? motivation,
    String? autonomie,
    String? comportement,
    Map<String, dynamic>? dernieresNotes,
  }) async {
    try {
      Map<String, dynamic> updates = {};

      if (motivation != null) updates['profil.motivation'] = motivation;
      if (autonomie != null) updates['profil.autonomie'] = autonomie;
      if (comportement != null) updates['profil.comportement'] = comportement;
      if (dernieresNotes != null) updates['profil.dernieresNotes'] = dernieresNotes;

      if (updates.isNotEmpty) {
        await updateEleve(eleveId, updates);
      }
    } catch (e) {
      print('Erreur mise à jour profil: $e');
      rethrow;
    }
  }

  /// Mettre à jour les disponibilités
  Future<void> updateDisponibilites({
    required String eleveId,
    required Map<String, dynamic> disponibilites,
  }) async {
    try {
      await updateEleve(eleveId, {'disponibilites': disponibilites});
    } catch (e) {
      print('Erreur mise à jour disponibilités: $e');
      rethrow;
    }
  }

  /// Mettre à jour la classe d'un élève
  Future<void> updateClasse({
    required String eleveId,
    required String classeId,
    required String classeName,
    required String cycleId,
  }) async {
    try {
      await updateEleve(eleveId, {
        'classeId': classeId,
        'classeName': classeName,
        'cycleId': cycleId,
      });
    } catch (e) {
      print('Erreur mise à jour classe: $e');
      rethrow;
    }
  }

  /// Supprimer un élève
  Future<void> deleteEleve(String eleveId) async {
    try {
      // Vérifier qu'il n'y a pas de missions actives
      final missions = await _firestore
          .collection('missions')
          .where('eleveId', isEqualTo: eleveId)
          .where('statut', whereIn: ['active', 'en_attente_paiement'])
          .get();

      if (missions.docs.isNotEmpty) {
        throw Exception('Impossible de supprimer: l\'élève a des missions actives');
      }

      await _elevesCollection.doc(eleveId).delete();
    } catch (e) {
      print('Erreur suppression élève: $e');
      rethrow;
    }
  }

  /// Obtenir un snapshot de l'élève (pour demandes/missions)
  Future<Map<String, dynamic>> getEleveSnapshot(String eleveId) async {
    final eleve = await getEleveById(eleveId);
    if (eleve == null) throw Exception('Élève non trouvé');

    return {
      'nom': eleve.nom,
      'prenom': eleve.prenom,
      'age': eleve.age,
      'classeId': eleve.classeId,
      'classeName': eleve.classeName,
    };
  }

  /// Obtenir le snapshot du profil
  Future<Map<String, dynamic>> getProfilSnapshot(String eleveId) async {
    final eleve = await getEleveById(eleveId);
    if (eleve == null) throw Exception('Élève non trouvé');

    return eleve.profil;
  }

  /// Obtenir le snapshot des disponibilités
  Future<Map<String, dynamic>> getDisponibilitesSnapshot(String eleveId) async {
    final eleve = await getEleveById(eleveId);
    if (eleve == null) throw Exception('Élève non trouvé');

    return eleve.disponibilites;
  }
}