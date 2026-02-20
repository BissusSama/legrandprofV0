import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service de gestion des paiements et des wallets
/// 
/// Gère :
/// - Création de demandes de paiement
/// - Validation/Rejet par l'admin
/// - Gestion des wallets (portefeuilles d'heures)
/// - Historique des transactions
class PaiementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // ============================================================================
  // FORFAITS DISPONIBLES
  // ============================================================================

  /// Liste des forfaits d'heures disponibles
  static const List<Map<String, dynamic>> forfaits = [
    {
      'heures': 5,
      'prix': 10000,
      'economie': 0,
      'tarifHoraire': 2000,
    },
    {
      'heures': 10,
      'prix': 19000,
      'economie': 1000,
      'tarifHoraire': 1900,
      'badge': '5% de réduction',
    },
    {
      'heures': 20,
      'prix': 36000,
      'economie': 4000,
      'tarifHoraire': 1800,
      'badge': '10% de réduction',
      'populaire': true,
    },
    {
      'heures': 40,
      'prix': 70000,
      'economie': 10000,
      'tarifHoraire': 1750,
      'badge': '12.5% de réduction',
    },
    {
      'heures': 0, // Personnalisé
      'prix': 0,
      'economie': 0,
      'tarifHoraire': 2000,
      'custom': true,
    },
  ];

  /// Modes de paiement disponibles
  static const List<Map<String, String>> modesPaiement = [
    {
      'code': 'orange_money',
      'nom': 'Orange Money',
      'numero': '+237 6XX XX XX XX', // À remplacer
      'icon': '🟠',
    },
    {
      'code': 'mtn_momo',
      'nom': 'MTN Mobile Money',
      'numero': '+237 6XX XX XX XX', // À remplacer
      'icon': '🟡',
    },
  ];

  // ============================================================================
  // CRÉATION DE PAIEMENT (CÔTÉ PARENT)
  // ============================================================================

  /// Crée une demande de paiement
  /// 
  /// [eleveId] : ID de l'enfant
  /// [eleveNom] : Nom de l'enfant
  /// [eleveClasse] : Classe de l'enfant
  /// [forfait] : Forfait choisi (Map avec heures, prix, etc.)
  /// [modePaiement] : 'orange_money' ou 'mtn_momo'
  /// [numeroPayeur] : Numéro de téléphone du payeur
  /// [referenceTransaction] : Référence optionnelle
  Future<String> creerDemandePaiement({
    required String eleveId,
    required String eleveNom,
    required String eleveClasse,
    required Map<String, dynamic> forfait,
    required String modePaiement,
    required String numeroPayeur,
    String? referenceTransaction,
  }) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    try {
      final paiementRef = _firestore.collection('paiements').doc();

      final paiementData = {
        'parentId': currentUserId,
        'eleveId': eleveId,
        'eleveNom': eleveNom,
        'eleveClasse': eleveClasse,
        'montant': forfait['prix'],
        'nombreHeures': forfait['heures'],
        'tarifHoraire': forfait['tarifHoraire'],
        'modePaiement': modePaiement,
        'numeroPayeur': numeroPayeur,
        'referenceTransaction': referenceTransaction ?? '',
        'statut': 'en_attente',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await paiementRef.set(paiementData);

      print('✅ Paiement créé : ${paiementRef.id}');
      print('   Montant: ${forfait['prix']} FCFA');
      print('   Heures: ${forfait['heures']}h');
      print('   Mode: $modePaiement');

      return paiementRef.id;
    } catch (e) {
      print('❌ Erreur création paiement: $e');
      rethrow;
    }
  }

  /// Annule une demande de paiement (avant validation)
  Future<void> annulerPaiement(String paiementId) async {
    try {
      await _firestore.collection('paiements').doc(paiementId).update({
        'statut': 'annule',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Paiement annulé : $paiementId');
    } catch (e) {
      print('❌ Erreur annulation paiement: $e');
      rethrow;
    }
  }

  // ============================================================================
  // VALIDATION ADMIN
  // ============================================================================

  /// Valide un paiement (admin uniquement)
  /// 
  /// Actions :
  /// - Change le statut à 'valide'
  /// - Ajoute les heures au wallet
  /// - Crée une transaction dans l'historique
  Future<void> validerPaiement({
    required String paiementId,
    required String adminId,
    String? notes,
  }) async {
    try {
      final paiementRef = _firestore.collection('paiements').doc(paiementId);
      final paiementSnap = await paiementRef.get();

      if (!paiementSnap.exists) {
        throw Exception('Paiement introuvable');
      }

      final paiementData = paiementSnap.data()!;

      // Vérifier que le paiement est en attente
      if (paiementData['statut'] != 'en_attente') {
        throw Exception('Ce paiement ne peut plus être validé');
      }

      // Mettre à jour le paiement
      await paiementRef.update({
        'statut': 'valide',
        'validatedBy': adminId,
        'validatedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'notes': notes ?? '',
      });

      // Ajouter les heures au wallet
      await _ajouterHeuresWallet(
        eleveId: paiementData['eleveId'],
        parentId: paiementData['parentId'],
        heures: paiementData['nombreHeures'].toDouble(),
        montant: paiementData['montant'].toDouble(),
      );

      // Créer une transaction dans l'historique
      await _creerTransaction(
        type: 'recharge',
        eleveId: paiementData['eleveId'],
        parentId: paiementData['parentId'],
        paiementId: paiementId,
        montant: paiementData['montant'].toDouble(),
        heures: paiementData['nombreHeures'].toDouble(),
        description: 'Recharge de ${paiementData['nombreHeures']}h pour ${paiementData['eleveNom']}',
      );

      print('✅ Paiement validé : $paiementId');
      print('   ${paiementData['nombreHeures']}h ajoutées au wallet de ${paiementData['eleveId']}');

      // TODO: Envoyer notification FCM au parent

    } catch (e) {
      print('❌ Erreur validation paiement: $e');
      rethrow;
    }
  }

  /// Rejette un paiement (admin uniquement)
  Future<void> rejeterPaiement({
    required String paiementId,
    required String adminId,
    required String motifRejet,
  }) async {
    try {
      await _firestore.collection('paiements').doc(paiementId).update({
        'statut': 'rejete',
        'validatedBy': adminId,
        'validatedAt': FieldValue.serverTimestamp(),
        'motifRejet': motifRejet,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Paiement rejeté : $paiementId');
      print('   Motif: $motifRejet');

      // TODO: Envoyer notification FCM au parent

    } catch (e) {
      print('❌ Erreur rejet paiement: $e');
      rethrow;
    }
  }

  // ============================================================================
  // GESTION DES WALLETS (PORTEFEUILLES D'HEURES)
  // ============================================================================

  /// Ajoute des heures au wallet d'un élève
  Future<void> _ajouterHeuresWallet({
    required String eleveId,
    required String parentId,
    required double heures,
    required double montant,
  }) async {
    try {
      final walletRef = _firestore.collection('wallets').doc(eleveId);
      final walletSnap = await walletRef.get();

      if (!walletSnap.exists) {
        // Créer le wallet s'il n'existe pas
        await walletRef.set({
          'eleveId': eleveId,
          'parentId': parentId,
          'heuresDisponibles': heures,
          'heuresConsommees': 0.0,
          'totalHeuresAchetees': heures,
          'totalDepense': montant,
          'derniereRecharge': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Mettre à jour le wallet existant
        await walletRef.update({
          'heuresDisponibles': FieldValue.increment(heures),
          'totalHeuresAchetees': FieldValue.increment(heures),
          'totalDepense': FieldValue.increment(montant),
          'derniereRecharge': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      print('✅ Wallet mis à jour : $eleveId');
      print('   +$heures heures ajoutées');
    } catch (e) {
      print('❌ Erreur mise à jour wallet: $e');
      rethrow;
    }
  }

  /// Consomme des heures du wallet (quand un cours est effectué)
  Future<void> consommerHeuresWallet({
    required String eleveId,
    required double heures,
    required String demandeId,
    required String description,
  }) async {
    try {
      final walletRef = _firestore.collection('wallets').doc(eleveId);
      final walletSnap = await walletRef.get();

      if (!walletSnap.exists) {
        throw Exception('Wallet introuvable pour cet élève');
      }

      final walletData = walletSnap.data()!;
      final heuresDisponibles = walletData['heuresDisponibles'] ?? 0.0;

      if (heuresDisponibles < heures) {
        throw Exception('Pas assez d\'heures disponibles');
      }

      // Mettre à jour le wallet
      await walletRef.update({
        'heuresDisponibles': FieldValue.increment(-heures),
        'heuresConsommees': FieldValue.increment(heures),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Créer une transaction
      await _creerTransaction(
        type: 'consommation',
        eleveId: eleveId,
        parentId: walletData['parentId'],
        demandeId: demandeId,
        heures: -heures,
        description: description,
      );

      print('✅ Heures consommées : $eleveId');
      print('   -$heures heures retirées');
    } catch (e) {
      print('❌ Erreur consommation heures: $e');
      rethrow;
    }
  }

  /// Récupère le wallet d'un élève
  Stream<DocumentSnapshot> getWallet(String eleveId) {
    return _firestore.collection('wallets').doc(eleveId).snapshots();
  }

  /// Récupère tous les wallets des enfants d'un parent
  Stream<QuerySnapshot> getWalletsByParent() {
    if (currentUserId == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('wallets')
        .where('parentId', isEqualTo: currentUserId)
        .snapshots();
  }

  // ============================================================================
  // TRANSACTIONS (HISTORIQUE)
  // ============================================================================

  /// Crée une transaction dans l'historique
  Future<void> _creerTransaction({
    required String type,
    required String eleveId,
    required String parentId,
    String? paiementId,
    String? demandeId,
    double? montant,
    required double heures,
    required String description,
  }) async {
    try {
      await _firestore.collection('transactions').add({
        'type': type,
        'eleveId': eleveId,
        'parentId': parentId,
        'paiementId': paiementId ?? '',
        'demandeId': demandeId ?? '',
        'montant': montant ?? 0,
        'heures': heures,
        'description': description,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Erreur création transaction: $e');
    }
  }

  /// Récupère les transactions d'un élève
  Stream<QuerySnapshot> getTransactionsByEleve(String eleveId) {
    return _firestore
        .collection('transactions')
        .where('eleveId', isEqualTo: eleveId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Récupère toutes les transactions d'un parent
  Stream<QuerySnapshot> getTransactionsByParent() {
    if (currentUserId == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('transactions')
        .where('parentId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ============================================================================
  // RÉCUPÉRATION DES PAIEMENTS
  // ============================================================================

  /// Récupère tous les paiements d'un parent
  Stream<QuerySnapshot> getPaiementsByParent() {
    if (currentUserId == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('paiements')
        .where('parentId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Récupère les paiements en attente (pour l'admin)
  Stream<QuerySnapshot> getPaiementsEnAttente() {
    return _firestore
        .collection('paiements')
        .where('statut', isEqualTo: 'en_attente')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  /// Récupère tous les paiements (pour l'admin)
  Stream<QuerySnapshot> getAllPaiements() {
    return _firestore
        .collection('paiements')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Récupère un paiement spécifique
  Future<DocumentSnapshot> getPaiement(String paiementId) {
    return _firestore.collection('paiements').doc(paiementId).get();
  }

  // ============================================================================
  // STATISTIQUES
  // ============================================================================

  /// Calcule le total dépensé par un parent
  Future<double> getTotalDepenseParent() async {
    if (currentUserId == null) return 0;

    try {
      final paiements = await _firestore
          .collection('paiements')
          .where('parentId', isEqualTo: currentUserId)
          .where('statut', isEqualTo: 'valide')
          .get();

      double total = 0;
      for (final doc in paiements.docs) {
        total += (doc.data()['montant'] ?? 0).toDouble();
      }

      return total;
    } catch (e) {
      print('❌ Erreur calcul total dépensé: $e');
      return 0;
    }
  }

  /// Calcule le total des heures disponibles pour un parent
  Future<double> getTotalHeuresDisponibles() async {
    if (currentUserId == null) return 0;

    try {
      final wallets = await _firestore
          .collection('wallets')
          .where('parentId', isEqualTo: currentUserId)
          .get();

      double total = 0;
      for (final doc in wallets.docs) {
        total += (doc.data()['heuresDisponibles'] ?? 0).toDouble();
      }

      return total;
    } catch (e) {
      print('❌ Erreur calcul total heures: $e');
      return 0;
    }
  }
}