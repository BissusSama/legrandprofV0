// 📍 Emplacement : lib/config/init_admin.dart
// Script à exécuter UNE SEULE FOIS pour créer le compte superadmin

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminInitializer {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Créer le compte superadmin
  /// À exécuter UNE SEULE FOIS au premier lancement
  static Future<void> createSuperAdmin() async {
    try {
      print('🔄 Création du compte superadmin...');

      // 1. Créer le compte Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: 'superadmin@legrandprof.com',
        password: '123456789',
      );

      String uid = userCredential.user!.uid;

      // 2. Créer le document dans Firestore
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': 'superadmin@legrandprof.com',
        'role': 'superadmin',
        'nom': 'Admin',
        'prenom': 'Super',
        'phone': '',
        'ville': 'Yaoundé',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'permissions': [
          'manage_users',
          'manage_payments',
          'manage_missions',
          'manage_teachers',
          'manage_families',
          'view_statistics',
          'export_data',
          'manage_admins', // Seul le superadmin peut créer d'autres admins
        ],
      });

      print('✅ Superadmin créé avec succès !');
      print('📧 Email: superadmin@legrandprof.com');
      print('🔑 Mot de passe: 123456789');
      print('');
      print('⚠️ IMPORTANT: Changez ce mot de passe après la première connexion !');

    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        print('ℹ️ Le compte superadmin existe déjà');
      } else {
        print('❌ Erreur lors de la création du superadmin: ${e.message}');
      }
    } catch (e) {
      print('❌ Erreur inattendue: $e');
    }
  }

  /// Créer un admin supplémentaire (réservé au superadmin)
  static Future<bool> createAdmin({
    required String email,
    required String password,
    required String nom,
    required String prenom,
    required String phone,
    String ville = 'Yaoundé',
    bool isSuperAdmin = false,
  }) async {
    try {
      print('🔄 Création du compte admin pour $email...');

      // 1. Créer le compte Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;

      // 2. Créer le document dans Firestore
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'role': isSuperAdmin ? 'superadmin' : 'admin',
        'nom': nom,
        'prenom': prenom,
        'phone': phone,
        'ville': ville,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'permissions': isSuperAdmin
            ? [
                'manage_users',
                'manage_payments',
                'manage_missions',
                'manage_teachers',
                'manage_families',
                'view_statistics',
                'export_data',
                'manage_admins',
              ]
            : [
                'manage_payments',
                'manage_missions',
                'view_statistics',
                'export_data',
              ],
      });

      print('✅ Admin créé avec succès !');
      print('📧 Email: $email');
      return true;

    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        print('❌ Cet email est déjà utilisé');
      } else {
        print('❌ Erreur: ${e.message}');
      }
      return false;
    } catch (e) {
      print('❌ Erreur inattendue: $e');
      return false;
    }
  }

  /// Lister tous les admins
  static Future<void> listAdmins() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('role', whereIn: ['admin', 'superadmin'])
          .get();

      print('\n📋 Liste des administrateurs:');
      print('═' * 50);

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        print('👤 ${data['prenom']} ${data['nom']}');
        print('   📧 ${data['email']}');
        print('   🎭 ${data['role']}');
        print('   ✅ Actif: ${data['isActive'] ?? true}');
        print('─' * 50);
      }

      print('Total: ${snapshot.docs.length} administrateur(s)\n');

    } catch (e) {
      print('❌ Erreur lors de la récupération des admins: $e');
    }
  }
}