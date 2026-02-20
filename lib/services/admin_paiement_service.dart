// 📍 Emplacement : lib/services/admin_paiement_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class AdminPaiementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ═══════════════════════════════════════════════════════════════════════════
  // RECHARGES (Demandes de recharge de wallet)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Stream de toutes les recharges (temps réel)
  Stream<List<RechargeModel>> streamAllRecharges() {
    return _firestore
        .collection('recharges')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RechargeModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Stream des recharges en attente (pending)
  Stream<List<RechargeModel>> streamPendingRecharges() {
    return _firestore
        .collection('recharges')
        .where('statut', isEqualTo: 'pending')
        .orderBy('createdAt', descending: false) // Plus anciennes d'abord
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RechargeModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Stream des recharges approuvées
  Stream<List<RechargeModel>> streamApprovedRecharges() {
    return _firestore
        .collection('recharges')
        .where('statut', isEqualTo: 'approved')
        .orderBy('dateValidation', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RechargeModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Stream des recharges rejetées
  Stream<List<RechargeModel>> streamRejectedRecharges() {
    return _firestore
        .collection('recharges')
        .where('statut', isEqualTo: 'rejected')
        .orderBy('dateValidation', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RechargeModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Récupérer une recharge par ID
  Future<RechargeModel?> getRechargeById(String rechargeId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('recharges').doc(rechargeId).get();
      if (doc.exists) {
        return RechargeModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération de la recharge: $e');
      return null;
    }
  }

  /// Approuver une recharge
  Future<bool> approuverRecharge({
    required String rechargeId,
    required String adminId,
  }) async {
    try {
      // 1. Récupérer la recharge
      RechargeModel? recharge = await getRechargeById(rechargeId);
      if (recharge == null) {
        print('Recharge introuvable');
        return false;
      }

      // 2. Vérifier si déjà traitée
      if (recharge.statut != 'pending') {
        print('Recharge déjà traitée');
        return false;
      }

      // 3. Batch write pour atomicité
      WriteBatch batch = _firestore.batch();

      // 3a. Mettre à jour la recharge
      DocumentReference rechargeRef =
          _firestore.collection('recharges').doc(rechargeId);
      batch.update(rechargeRef, {
        'statut': 'approved',
        'dateValidation': FieldValue.serverTimestamp(),
        'validePar': adminId,
      });

      // 3b. Mettre à jour le wallet (ajouter le montant)
      DocumentReference walletRef =
          _firestore.collection('wallets').doc(recharge.familleId);
      batch.update(walletRef, {
        'solde': FieldValue.increment(recharge.montant),
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      // 3c. Créer une transaction dans l'historique
      DocumentReference transactionRef =
          _firestore.collection('transactions').doc();
      batch.set(transactionRef, {
        'familleId': recharge.familleId,
        'type': 'recharge',
        'montant': recharge.montant,
        'moyenPaiement': recharge.moyenPaiement,
        'statut': 'success',
        'rechargeId': rechargeId,
        'validePar': adminId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. Exécuter le batch
      await batch.commit();

      print('Recharge $rechargeId approuvée avec succès');
      return true;
    } catch (e) {
      print('Erreur lors de l\'approbation de la recharge: $e');
      return false;
    }
  }

  /// Rejeter une recharge
  Future<bool> rejeterRecharge({
    required String rechargeId,
    required String adminId,
    String? commentaire,
  }) async {
    try {
      // 1. Vérifier que la recharge existe
      RechargeModel? recharge = await getRechargeById(rechargeId);
      if (recharge == null) {
        print('Recharge introuvable');
        return false;
      }

      // 2. Vérifier si déjà traitée
      if (recharge.statut != 'pending') {
        print('Recharge déjà traitée');
        return false;
      }

      // 3. Mettre à jour la recharge
      await _firestore.collection('recharges').doc(rechargeId).update({
        'statut': 'rejected',
        'dateValidation': FieldValue.serverTimestamp(),
        'validePar': adminId,
        'commentaire': commentaire ?? 'Recharge rejetée par l\'admin',
      });

      print('Recharge $rechargeId rejetée');
      return true;
    } catch (e) {
      print('Erreur lors du rejet de la recharge: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // WALLETS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Récupérer le wallet d'une famille
  Future<WalletModel?> getWalletByFamilleId(String familleId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('wallets').doc(familleId).get();
      if (doc.exists) {
        return WalletModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération du wallet: $e');
      return null;
    }
  }

  /// Stream du wallet d'une famille
  Stream<WalletModel?> streamWalletByFamilleId(String familleId) {
    return _firestore
        .collection('wallets')
        .doc(familleId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return WalletModel.fromFirestore(snapshot);
      }
      return null;
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TRANSACTIONS (Historique)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Stream de toutes les transactions
  Stream<List<Map<String, dynamic>>> streamAllTransactions() {
    return _firestore
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    });
  }

  /// Récupérer les transactions d'une famille
  Future<List<Map<String, dynamic>>> getTransactionsByFamilleId(
      String familleId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('transactions')
          .where('familleId', isEqualTo: familleId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        };
      }).toList();
    } catch (e) {
      print('Erreur lors de la récupération des transactions: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STATISTIQUES FINANCIÈRES
  // ═══════════════════════════════════════════════════════════════════════════

  /// Calculer le total des recharges par statut
  Future<Map<String, double>> getRechargeStatistics() async {
    try {
      // Recharges pending
      QuerySnapshot pendingSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'pending')
          .get();
      double totalPending = pendingSnapshot.docs.fold(0.0, (sum, doc) {
        return sum + ((doc.data() as Map<String, dynamic>)['montant'] ?? 0);
      });

      // Recharges approved
      QuerySnapshot approvedSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'approved')
          .get();
      double totalApproved = approvedSnapshot.docs.fold(0.0, (sum, doc) {
        return sum + ((doc.data() as Map<String, dynamic>)['montant'] ?? 0);
      });

      // Recharges rejected
      QuerySnapshot rejectedSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'rejected')
          .get();
      double totalRejected = rejectedSnapshot.docs.fold(0.0, (sum, doc) {
        return sum + ((doc.data() as Map<String, dynamic>)['montant'] ?? 0);
      });

      return {
        'pending': totalPending,
        'approved': totalApproved,
        'rejected': totalRejected,
        'total': totalApproved, // Total réellement encaissé
      };
    } catch (e) {
      print('Erreur lors du calcul des statistiques: $e');
      return {
        'pending': 0.0,
        'approved': 0.0,
        'rejected': 0.0,
        'total': 0.0,
      };
    }
  }

  /// Compter les recharges par statut
  Future<Map<String, int>> getRechargeCount() async {
    try {
      QuerySnapshot pendingSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'pending')
          .get();

      QuerySnapshot approvedSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'approved')
          .get();

      QuerySnapshot rejectedSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'rejected')
          .get();

      return {
        'pending': pendingSnapshot.docs.length,
        'approved': approvedSnapshot.docs.length,
        'rejected': rejectedSnapshot.docs.length,
        'total': pendingSnapshot.docs.length +
            approvedSnapshot.docs.length +
            rejectedSnapshot.docs.length,
      };
    } catch (e) {
      print('Erreur lors du comptage des recharges: $e');
      return {
        'pending': 0,
        'approved': 0,
        'rejected': 0,
        'total': 0,
      };
    }
  }

  /// Récupérer les informations de la famille (pour affichage)
  Future<Map<String, dynamic>?> getFamilleInfo(String familleId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('familles').doc(familleId).get();
      if (doc.exists) {
        return {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        };
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération des infos famille: $e');
      return null;
    }
  }
}