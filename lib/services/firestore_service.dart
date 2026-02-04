import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== ÉLÈVES ====================
  
  // Créer un élève
  Future<String?> createEleve(EleveModel eleve) async {
    try {
      DocumentReference docRef = await _firestore.collection('eleves').add(eleve.toMap());
      return docRef.id;
    } catch (e) {
      print('Erreur lors de la création de l\'élève: $e');
      return null;
    }
  }

  // Récupérer les élèves d'une famille
  Stream<List<EleveModel>> getElevesByFamille(String familleId) {
    return _firestore
        .collection('eleves')
        .where('familleId', isEqualTo: familleId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EleveModel.fromFirestore(doc))
            .toList());
  }

  // Mettre à jour un élève
  Future<void> updateEleve(String eleveId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('eleves').doc(eleveId).update(updates);
    } catch (e) {
      print('Erreur lors de la mise à jour de l\'élève: $e');
    }
  }

  // ==================== MISSIONS ====================
  
  // Créer une mission
  Future<String?> createMission(MissionModel mission) async {
    try {
      DocumentReference docRef = await _firestore.collection('missions').add(mission.toMap());
      return docRef.id;
    } catch (e) {
      print('Erreur lors de la création de la mission: $e');
      return null;
    }
  }

  // Récupérer les missions d'une famille
  Stream<List<MissionModel>> getMissionsByFamille(String familleId) {
    return _firestore
        .collection('missions')
        .where('familleId', isEqualTo: familleId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MissionModel.fromFirestore(doc))
            .toList());
  }

  // Récupérer les missions d'un professeur
  Stream<List<MissionModel>> getMissionsByProf(String profId) {
    return _firestore
        .collection('missions')
        .where('profId', isEqualTo: profId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MissionModel.fromFirestore(doc))
            .toList());
  }

  // Récupérer une mission par ID
  Future<MissionModel?> getMissionById(String missionId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('missions').doc(missionId).get();
      if (!doc.exists) return null;
      return MissionModel.fromFirestore(doc);
    } catch (e) {
      print('Erreur lors de la récupération de la mission: $e');
      return null;
    }
  }

  // Mettre à jour une mission
  Future<void> updateMission(String missionId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('missions').doc(missionId).update(updates);
    } catch (e) {
      print('Erreur lors de la mise à jour de la mission: $e');
    }
  }

  // ==================== COURS (SÉANCES) ====================
  
  // Créer un cours
  Future<String?> createCours(String missionId, CoursModel cours) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('missions')
          .doc(missionId)
          .collection('cours')
          .add(cours.toMap());
      return docRef.id;
    } catch (e) {
      print('Erreur lors de la création du cours: $e');
      return null;
    }
  }

  // Récupérer les cours d'une mission
  Stream<List<CoursModel>> getCoursByMission(String missionId) {
    return _firestore
        .collection('missions')
        .doc(missionId)
        .collection('cours')
        .orderBy('dateCours', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CoursModel.fromFirestore(doc))
            .toList());
  }

  // Valider un cours
  Future<void> validateCours(String missionId, String coursId) async {
    try {
      await _firestore
          .collection('missions')
          .doc(missionId)
          .collection('cours')
          .doc(coursId)
          .update({
        'valideParParent': true,
        'valideAutoAt': FieldValue.serverTimestamp(),
      });

      // Mettre à jour les heures validées de la mission
      DocumentSnapshot coursDoc = await _firestore
          .collection('missions')
          .doc(missionId)
          .collection('cours')
          .doc(coursId)
          .get();
      
      if (coursDoc.exists) {
        double duree = (coursDoc.data() as Map<String, dynamic>)['duree'] ?? 0;
        
        await _firestore.collection('missions').doc(missionId).update({
          'totalHeuresValidated': FieldValue.increment(duree),
        });
      }
    } catch (e) {
      print('Erreur lors de la validation du cours: $e');
    }
  }

  // ==================== PAIEMENTS ====================
  
  // Créer un paiement
  Future<String?> createPaiement(PaiementModel paiement) async {
    try {
      DocumentReference docRef = await _firestore.collection('paiements').add(paiement.toMap());
      return docRef.id;
    } catch (e) {
      print('Erreur lors de la création du paiement: $e');
      return null;
    }
  }

  // Récupérer les paiements d'une famille
  Stream<List<PaiementModel>> getPaiementsByFamille(String familleId) {
    return _firestore
        .collection('paiements')
        .where('familleId', isEqualTo: familleId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PaiementModel.fromFirestore(doc))
            .toList());
  }

  // Mettre à jour le statut d'un paiement
  Future<void> updatePaiementStatus(String paiementId, String statut) async {
    try {
      await _firestore.collection('paiements').doc(paiementId).update({
        'statut': statut,
      });
    } catch (e) {
      print('Erreur lors de la mise à jour du paiement: $e');
    }
  }

  // ==================== VIREMENTS PROF ====================
  
  // Créer un virement
  Future<String?> createVirement(VirementProfModel virement) async {
    try {
      DocumentReference docRef = await _firestore.collection('virements_profs').add(virement.toMap());
      return docRef.id;
    } catch (e) {
      print('Erreur lors de la création du virement: $e');
      return null;
    }
  }

  // Récupérer les virements d'un professeur
  Stream<List<VirementProfModel>> getVirementsByProf(String profId) {
    return _firestore
        .collection('virements_profs')
        .where('profId', isEqualTo: profId)
        .orderBy('dateVirement', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => VirementProfModel.fromFirestore(doc))
            .toList());
  }

  // ==================== DEMANDES DE COURS ====================
  
  // Créer une demande de cours
  Future<String?> createDemandeCours(Map<String, dynamic> demande) async {
    try {
      DocumentReference docRef = await _firestore.collection('demandes_cours').add(demande);
      return docRef.id;
    } catch (e) {
      print('Erreur lors de la création de la demande: $e');
      return null;
    }
  }

  // Récupérer les demandes en attente
  Stream<List<DocumentSnapshot>> getDemandesEnAttente() {
    return _firestore
        .collection('demandes_cours')
        .where('statut', isEqualTo: 'en_attente')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  // ==================== NOTIFICATIONS ====================
  
  // Créer une notification
  Future<void> createNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    try {
      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'data': data,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la création de la notification: $e');
    }
  }

  // Récupérer les notifications d'un utilisateur
  Stream<List<DocumentSnapshot>> getNotificationsByUser(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  // Marquer une notification comme lue
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      print('Erreur lors du marquage de la notification: $e');
    }
  }

  // ==================== ÉVALUATIONS ====================
  
  // Créer une évaluation
  Future<void> createEvaluation({
    required String profId,
    required String familleId,
    required String missionId,
    required int note,
    required String commentaire,
  }) async {
    try {
      await _firestore
          .collection('professeurs')
          .doc(profId)
          .collection('evaluations')
          .add({
        'familleId': familleId,
        'missionId': missionId,
        'note': note,
        'commentaire': commentaire,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la création de l\'évaluation: $e');
    }
  }

  // Récupérer les évaluations d'un professeur
  Stream<List<DocumentSnapshot>> getEvaluationsByProf(String profId) {
    return _firestore
        .collection('professeurs')
        .doc(profId)
        .collection('evaluations')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }
}