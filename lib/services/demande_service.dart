import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/matiere_selection.dart';

/// Modèle Demande de Cours Complet
class DemandeCoursComplete {
  final String demandeId;
  final String familleId;
  final String familleNom;
  final String eleveId;
  final Map<String, dynamic> eleveSnapshot;
  
  // Matières sélectionnées avec détails
  final List<Map<String, dynamic>> matieresSelectionnees;
  
  // Disponibilités
  final Map<String, dynamic> disponibilites;
  
  // Profil comportemental
  final Map<String, dynamic>? profilComportemental;
  
  // Notes académiques
  final Map<String, dynamic>? notes;
  final double? moyenneGenerale;
  final String? difficultesParticulieres;
  
  // Prix et statut
  final double? prixEstime;
  final String statut; // en_attente, en_traitement, acceptee, refusee, annulee
  
  // Dates
  final DateTime createdAt;
  final DateTime updatedAt;

  DemandeCoursComplete({
    required this.demandeId,
    required this.familleId,
    required this.familleNom,
    required this.eleveId,
    required this.eleveSnapshot,
    required this.matieresSelectionnees,
    required this.disponibilites,
    this.profilComportemental,
    this.notes,
    this.moyenneGenerale,
    this.difficultesParticulieres,
    this.prixEstime,
    required this.statut,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DemandeCoursComplete.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return DemandeCoursComplete(
      demandeId: doc.id,
      familleId: data['familleId'] ?? '',
      familleNom: data['familleNom'] ?? '',
      eleveId: data['eleveId'] ?? '',
      eleveSnapshot: Map<String, dynamic>.from(data['eleveSnapshot'] ?? {}),
      matieresSelectionnees: List<Map<String, dynamic>>.from(
        data['matieresSelectionnees'] ?? []
      ),
      disponibilites: Map<String, dynamic>.from(data['disponibilites'] ?? {}),
      profilComportemental: data['profilComportemental'] != null
          ? Map<String, dynamic>.from(data['profilComportemental'])
          : null,
      notes: data['notes'] != null
          ? Map<String, dynamic>.from(data['notes'])
          : null,
      moyenneGenerale: data['moyenneGenerale']?.toDouble(),
      difficultesParticulieres: data['difficultesParticulieres'],
      prixEstime: data['prixEstime']?.toDouble(),
      statut: data['statut'] ?? 'en_attente',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'familleId': familleId,
      'familleNom': familleNom,
      'eleveId': eleveId,
      'eleveSnapshot': eleveSnapshot,
      'matieresSelectionnees': matieresSelectionnees,
      'disponibilites': disponibilites,
      'profilComportemental': profilComportemental,
      'notes': notes,
      'moyenneGenerale': moyenneGenerale,
      'difficultesParticulieres': difficultesParticulieres,
      'prixEstime': prixEstime,
      'statut': statut,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Getters utiles
  String get nomCompletEleve => '${eleveSnapshot['prenom']} ${eleveSnapshot['nom']}';
  String get classeEleve => eleveSnapshot['classeName'] ?? '';
  int get nombreMatieres => matieresSelectionnees.length;
  double get heuresParSemaine {
    double total = 0;
    for (var matiere in matieresSelectionnees) {
      total += (matiere['heuresParSemaine'] ?? 0).toDouble();
    }
    return total;
  }
}

/// Service de gestion des demandes de cours
class DemandeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _demandesCollection => 
      _firestore.collection('demandesCours');

  /// Créer une nouvelle demande de cours complète
  Future<String> createDemandeComplete({
    required String eleveId,
    required String eleveNom,
    required String elevePrenom,
    required int eleveAge,
    required String classeId,
    required String classeName,
    required String cycleId,
    required List<MatiereSelection> matieresSelectionnees,
    required Map<String, Map<String, String>> disponibilites, // {jour: {start, end}}
    Map<String, String>? profilComportemental, // {motivation, autonomie, confiance, attention}
    Map<String, double>? notes, // {matiere: note}
    double? moyenneGenerale,
    String? difficultesParticulieres,
    double? prixEstime,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Utilisateur non connecté');

      // Récupérer les infos de la famille
      final familleDoc = await _firestore.collection('familles').doc(userId).get();
      final familleData = familleDoc.data();
      final familleNom = familleData != null
          ? '${familleData['prenomParent']} ${familleData['nomParent']}'
          : 'Famille';

      // Préparer le snapshot de l'élève
      final eleveSnapshot = {
        'nom': eleveNom,
        'prenom': elevePrenom,
        'age': eleveAge,
        'classeId': classeId,
        'classeName': classeName,
        'cycleId': cycleId,
      };

      // Préparer les matières avec détails
      final matieresData = matieresSelectionnees.map((m) => {
        'nom': m.nom,
        'nombreHeures': m.nombreHeures,
        'nombreSeances': m.nombreSeances,
        'heuresParSemaine': m.heuresParSemaine,
      }).toList();

      // Convertir disponibilités
      final dispoData = disponibilites.map((jour, horaires) {
        return MapEntry(jour, {
          'start': horaires['start'],
          'end': horaires['end'],
        });
      });

      // Créer la demande
      final demandeRef = await _demandesCollection.add({
        'familleId': userId,
        'familleNom': familleNom,
        'eleveId': eleveId,
        'eleveSnapshot': eleveSnapshot,
        'matieresSelectionnees': matieresData,
        'disponibilites': dispoData,
        'profilComportemental': profilComportemental,
        'notes': notes,
        'moyenneGenerale': moyenneGenerale,
        'difficultesParticulieres': difficultesParticulieres,
        'prixEstime': prixEstime,
        'statut': 'en_attente',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'createdBy': userId,
      });

      return demandeRef.id;
    } catch (e) {
      print('❌ Erreur création demande: $e');
      rethrow;
    }
  }

  /// Récupérer toutes les demandes d'une famille
  Stream<List<DemandeCoursComplete>> getDemandesByFamille() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _demandesCollection
        .where('familleId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => DemandeCoursComplete.fromFirestore(doc))
          .toList();
    });
  }

  /// Récupérer une demande par ID
  Future<DemandeCoursComplete?> getDemandeById(String demandeId) async {
    try {
      final doc = await _demandesCollection.doc(demandeId).get();
      if (doc.exists) {
        return DemandeCoursComplete.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('❌ Erreur récupération demande: $e');
      return null;
    }
  }

  /// Stream d'une demande spécifique
  Stream<DemandeCoursComplete?> streamDemandeById(String demandeId) {
    return _demandesCollection
        .doc(demandeId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return DemandeCoursComplete.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Mettre à jour le statut d'une demande
  Future<void> updateStatut(String demandeId, String nouveauStatut) async {
    try {
      await _demandesCollection.doc(demandeId).update({
        'statut': nouveauStatut,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Erreur mise à jour statut: $e');
      rethrow;
    }
  }

  /// Annuler une demande
  Future<void> annulerDemande(String demandeId) async {
    try {
      await updateStatut(demandeId, 'annulee');
    } catch (e) {
      print('❌ Erreur annulation demande: $e');
      rethrow;
    }
  }

  /// Supprimer une demande (seulement si statut = en_attente)
  Future<void> supprimerDemande(String demandeId) async {
    try {
      // Vérifier le statut
      final demande = await getDemandeById(demandeId);
      if (demande == null) {
        throw Exception('Demande non trouvée');
      }
      
      if (demande.statut != 'en_attente') {
        throw Exception(
          'Impossible de supprimer une demande déjà en traitement'
        );
      }

      await _demandesCollection.doc(demandeId).delete();
    } catch (e) {
      print('❌ Erreur suppression demande: $e');
      rethrow;
    }
  }

  /// Récupérer les statistiques des demandes
  Future<Map<String, int>> getStatistiquesDemandes() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return {};

      final snapshot = await _demandesCollection
          .where('familleId', isEqualTo: userId)
          .get();

      Map<String, int> stats = {
        'total': snapshot.docs.length,
        'en_attente': 0,
        'en_traitement': 0,
        'acceptee': 0,
        'refusee': 0,
        'annulee': 0,
      };

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final statut = data['statut'] as String;
        stats[statut] = (stats[statut] ?? 0) + 1;
      }

      return stats;
    } catch (e) {
      print('❌ Erreur statistiques: $e');
      return {};
    }
  }

  /// Obtenir la dernière demande créée
  Future<DemandeCoursComplete?> getDerniereDemande() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return null;

      final snapshot = await _demandesCollection
          .where('familleId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return DemandeCoursComplete.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('❌ Erreur dernière demande: $e');
      return null;
    }
  }

  /// Compter les demandes en attente
  Future<int> countDemandesEnAttente() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return 0;

      final snapshot = await _demandesCollection
          .where('familleId', isEqualTo: userId)
          .where('statut', isEqualTo: 'en_attente')
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('❌ Erreur comptage demandes: $e');
      return 0;
    }
  }
}