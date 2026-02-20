import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service de gestion de la famille et des co-parents
class FamilleServiceExtended {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // ============================================================================
  // RÉCUPÉRATION DONNÉES FAMILLE
  // ============================================================================

  Future<Map<String, dynamic>?> getFamilleData() async {
    if (currentUserId == null) return null;
    try {
      final doc = await _firestore.collection('familles').doc(currentUserId).get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      print('❌ Erreur: $e');
      return null;
    }
  }

  Stream<DocumentSnapshot> getFamilleStream() {
    if (currentUserId == null) return const Stream.empty();
    return _firestore.collection('familles').doc(currentUserId).snapshots();
  }

  // ============================================================================
  // MODIFICATION PROFIL
  // ============================================================================

  Future<void> updateNomFamille(String nomFamille) async {
    if (currentUserId == null) throw Exception('Non connecté');
    await _firestore.collection('familles').doc(currentUserId).update({
      'nomFamille': nomFamille,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateParentInfo({
    String? prenom,
    String? nom,
    String? telephone,
    String? email,
    String? adresse,
  }) async {
    if (currentUserId == null) throw Exception('Non connecté');
    
    final updates = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
    if (prenom != null) updates['prenom'] = prenom;
    if (nom != null) updates['nom'] = nom;
    if (telephone != null) updates['telephone'] = telephone;
    if (email != null) updates['email'] = email;
    if (adresse != null) updates['adresse'] = adresse;

    await _firestore.collection('familles').doc(currentUserId).update(updates);
  }

  // ============================================================================
  // GESTION CO-PARENT
  // ============================================================================

  Future<void> addCoParent(String email) async {
    if (currentUserId == null) throw Exception('Non connecté');

    final usersQuery = await _firestore
        .collection('familles')
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();

    if (usersQuery.docs.isEmpty) {
      throw Exception('Aucun utilisateur trouvé');
    }

    final coParentId = usersQuery.docs.first.id;
    if (coParentId == currentUserId) {
      throw Exception('Vous ne pouvez pas vous ajouter');
    }

    await _firestore.collection('familles').doc(currentUserId).update({
      'coParents': FieldValue.arrayUnion([coParentId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('familles').doc(coParentId).update({
      'linkedFamilies': FieldValue.arrayUnion([currentUserId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeCoParent(String coParentId) async {
    if (currentUserId == null) throw Exception('Non connecté');

    await _firestore.collection('familles').doc(currentUserId).update({
      'coParents': FieldValue.arrayRemove([coParentId]),
    });

    await _firestore.collection('familles').doc(coParentId).update({
      'linkedFamilies': FieldValue.arrayRemove([currentUserId]),
    });
  }

  Future<List<Map<String, dynamic>>> getCoParents() async {
    if (currentUserId == null) return [];

    final doc = await _firestore.collection('familles').doc(currentUserId).get();
    final coParentIds = List<String>.from(doc.data()?['coParents'] ?? []);

    final coParents = <Map<String, dynamic>>[];
    for (final id in coParentIds) {
      final coParentDoc = await _firestore.collection('familles').doc(id).get();
      if (coParentDoc.exists) {
        coParents.add({'id': id, ...coParentDoc.data()!});
      }
    }

    return coParents;
  }

  Future<String> getFamilyDisplayName() async {
    if (currentUserId == null) return 'Famille';

    final doc = await _firestore.collection('familles').doc(currentUserId).get();
    final data = doc.data();
    
    if (data?['nomFamille'] != null && data!['nomFamille'].isNotEmpty) {
      return 'Famille ${data['nomFamille']}';
    }
    
    if (data?['nom'] != null && data!['nom'].isNotEmpty) {
      return 'Famille ${data['nom']}';
    }
    
    return 'Famille';
  }
}