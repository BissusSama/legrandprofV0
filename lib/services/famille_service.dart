import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Modèle Famille
class Famille {
  final String familleId;
  final String nomFamille;
  final String nomParent;
  final String prenomParent;
  final String email;
  final String telephone;
  final String quartier;
  final String ville;
  final String photoUrl;
  final double solde;
  final DateTime createdAt;
  final DateTime updatedAt;

  Famille({
    required this.familleId,
    required this.nomFamille,
    required this.nomParent,
    required this.prenomParent,
    required this.email,
    required this.telephone,
    required this.quartier,
    required this.ville,
    required this.photoUrl,
    required this.solde,
    required this.createdAt,
    required this.updatedAt,
  });

  // Créer depuis Firestore
  factory Famille.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return Famille(
      familleId: doc.id,
      nomFamille: data['nomFamille'] ?? '',
      nomParent: data['nomParent'] ?? '',
      prenomParent: data['prenomParent'] ?? '',
      email: data['email'] ?? '',
      telephone: data['telephone'] ?? '',
      quartier: data['quartier'] ?? '',
      ville: data['ville'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      solde: (data['solde'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convertir en Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'nomFamille': nomFamille,
      'nomParent': nomParent,
      'prenomParent': prenomParent,
      'email': email,
      'telephone': telephone,
      'quartier': quartier,
      'ville': ville,
      'photoUrl': photoUrl,
      'solde': solde,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Nom complet du parent
  String get nomCompletParent => '$prenomParent $nomParent';
}

/// Service de gestion des Familles
class FamilleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Référence collection familles
  CollectionReference get _famillesCollection => _firestore.collection('familles');

  /// Créer une nouvelle famille lors de l'inscription
  Future<String> createFamille({
    required String nomFamille,
    required String nomParent,
    required String prenomParent,
    required String email,
    required String telephone,
    required String quartier,
    required String ville,
    String? photoUrl,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Utilisateur non connecté');

      // Créer le document avec l'ID de l'utilisateur Auth
      await _famillesCollection.doc(userId).set({
        'nomFamille': nomFamille,
        'nomParent': nomParent,
        'prenomParent': prenomParent,
        'email': email,
        'telephone': telephone,
        'quartier': quartier,
        'ville': ville,
        'photoUrl': photoUrl ?? '',
        'solde': 0.0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return userId;
    } catch (e) {
      print('Erreur création famille: $e');
      rethrow;
    }
  }

  /// Récupérer la famille de l'utilisateur connecté
  Stream<Famille?> getCurrentFamille() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value(null);

    return _famillesCollection
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return Famille.fromFirestore(snapshot);
      }
      return null;
    });
  }

  /// Récupérer la famille par ID (une seule fois)
  Future<Famille?> getFamilleById(String familleId) async {
    try {
      final doc = await _famillesCollection.doc(familleId).get();
      if (doc.exists) {
        return Famille.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erreur récupération famille: $e');
      return null;
    }
  }

  /// Mettre à jour les informations de la famille
  Future<void> updateFamille(Map<String, dynamic> updates) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Utilisateur non connecté');

      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _famillesCollection.doc(userId).update(updates);
    } catch (e) {
      print('Erreur mise à jour famille: $e');
      rethrow;
    }
  }

  /// Mettre à jour la photo de profil
  Future<void> updatePhotoUrl(String photoUrl) async {
    try {
      await updateFamille({'photoUrl': photoUrl});
    } catch (e) {
      print('Erreur mise à jour photo: $e');
      rethrow;
    }
  }

  /// Mettre à jour le nom de famille
  Future<void> updateNomFamille(String nomFamille) async {
    try {
      await updateFamille({'nomFamille': nomFamille});
    } catch (e) {
      print('Erreur mise à jour nom famille: $e');
      rethrow;
    }
  }

  /// Mettre à jour les informations personnelles
  Future<void> updateInfosPersonnelles({
    String? nomParent,
    String? prenomParent,
    String? telephone,
  }) async {
    try {
      Map<String, dynamic> updates = {};
      if (nomParent != null) updates['nomParent'] = nomParent;
      if (prenomParent != null) updates['prenomParent'] = prenomParent;
      if (telephone != null) updates['telephone'] = telephone;

      if (updates.isNotEmpty) {
        await updateFamille(updates);
      }
    } catch (e) {
      print('Erreur mise à jour infos personnelles: $e');
      rethrow;
    }
  }

  /// Mettre à jour l'adresse
  Future<void> updateAdresse({
    required String quartier,
    required String ville,
  }) async {
    try {
      await updateFamille({
        'quartier': quartier,
        'ville': ville,
      });
    } catch (e) {
      print('Erreur mise à jour adresse: $e');
      rethrow;
    }
  }

  /// Ajouter du solde (recharge)
  Future<void> ajouterSolde(double montant) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Utilisateur non connecté');

      await _famillesCollection.doc(userId).update({
        'solde': FieldValue.increment(montant),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur ajout solde: $e');
      rethrow;
    }
  }

  /// Déduire du solde (paiement cours)
  Future<void> deduireSolde(double montant) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Utilisateur non connecté');

      // Vérifier le solde d'abord
      final famille = await getFamilleById(userId);
      if (famille == null) throw Exception('Famille non trouvée');
      if (famille.solde < montant) throw Exception('Solde insuffisant');

      await _famillesCollection.doc(userId).update({
        'solde': FieldValue.increment(-montant),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur déduction solde: $e');
      rethrow;
    }
  }

  /// Obtenir le snapshot de la famille (pour demandes/missions)
  Future<Map<String, dynamic>> getFamilleSnapshot() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('Utilisateur non connecté');

    final famille = await getFamilleById(userId);
    if (famille == null) throw Exception('Famille non trouvée');

    return {
      'nomFamille': famille.nomFamille,
      'nomParent': famille.nomParent,
      'prenomParent': famille.prenomParent,
      'telephone': famille.telephone,
      'quartier': famille.quartier,
      'ville': famille.ville,
    };
  }
}