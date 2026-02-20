// 📍 Emplacement : lib/services/admin_auth_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Vérifier si l'utilisateur actuel est admin
  Future<bool> isAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!userDoc.exists) {
        print('⚠️ Document user introuvable pour UID: ${user.uid}');
        return false;
      }

      final role = userDoc.data()?['role'];
      print('✅ Rôle de l\'utilisateur: $role');
      
      return role == 'admin';
    } catch (e) {
      print('❌ Erreur vérification admin: $e');
      return false;
    }
  }

  /// Récupérer l'utilisateur connecté
  User? get currentUser => _auth.currentUser;

  /// Récupérer les infos de l'utilisateur connecté
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!userDoc.exists) return null;

      return {
        'uid': user.uid,
        'email': user.email,
        ...userDoc.data()!,
      };
    } catch (e) {
      print('❌ Erreur récupération données user: $e');
      return null;
    }
  }

  /// Créer le document admin dans Firestore (à faire une fois)
  Future<void> createAdminUser({
    required String email,
    required String nom,
    required String prenom,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ Aucun utilisateur connecté');
        return;
      }

      await _firestore.collection('users').doc(user.uid).set({
        'role': 'admin',
        'email': email,
        'nom': nom,
        'prenom': prenom,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('✅ Document admin créé avec succès');
    } catch (e) {
      print('❌ Erreur création admin: $e');
    }
  }

  /// Se déconnecter
  Future<void> signOut() async {
    await _auth.signOut();
  }
}