import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Service de gestion des photos de profil
class ProfilePhotoService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _picker = ImagePicker();

  String? get currentUserId => _auth.currentUser?.uid;

  // ============================================================================
  // SÉLECTION D'IMAGE
  // ============================================================================

  /// Sélectionner une image depuis la galerie
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,  // ⚡ Réduit pour upload plus rapide
        maxHeight: 512, // ⚡ Réduit pour upload plus rapide
        imageQuality: 70, // ⚡ Réduit pour upload plus rapide
      );
      return image;
    } catch (e) {
      print('❌ Erreur sélection image: $e');
      return null;
    }
  }

  /// Sélectionner une image depuis la caméra
  Future<XFile?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,  // ⚡ Réduit pour upload plus rapide
        maxHeight: 512, // ⚡ Réduit pour upload plus rapide
        imageQuality: 70, // ⚡ Réduit pour upload plus rapide
      );
      return image;
    } catch (e) {
      print('❌ Erreur capture image: $e');
      return null;
    }
  }

  // ============================================================================
  // UPLOAD PHOTO PARENT
  // ============================================================================

  /// Upload photo de profil du parent
  Future<String?> uploadParentPhoto(XFile imageFile) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    try {
      // Référence du fichier dans Storage
      final ref = _storage.ref().child('profiles/parents/$currentUserId.jpg');

      // Upload selon la plateforme
      UploadTask uploadTask;
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        uploadTask = ref.putData(
          bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        uploadTask = ref.putFile(File(imageFile.path));
      }

      // Attendre la fin de l'upload
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Mettre à jour Firestore
      await _firestore.collection('familles').doc(currentUserId).update({
        'photoUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Photo parent uploadée: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Erreur upload photo parent: $e');
      rethrow;
    }
  }

  /// Supprimer la photo de profil du parent
  Future<void> deleteParentPhoto() async {
    if (currentUserId == null) return;

    try {
      // Supprimer de Storage
      final ref = _storage.ref().child('profiles/parents/$currentUserId.jpg');
      await ref.delete();

      // Supprimer de Firestore
      await _firestore.collection('familles').doc(currentUserId).update({
        'photoUrl': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Photo parent supprimée');
    } catch (e) {
      print('❌ Erreur suppression photo parent: $e');
      // Ne pas rethrow si le fichier n'existe pas
    }
  }

  // ============================================================================
  // UPLOAD PHOTO ENFANT
  // ============================================================================

  /// Upload photo de profil d'un enfant
  Future<String?> uploadChildPhoto(String eleveId, XFile imageFile) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    try {
      // Référence du fichier dans Storage
      final ref = _storage.ref().child('profiles/eleves/$eleveId.jpg');

      // Upload selon la plateforme
      UploadTask uploadTask;
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        uploadTask = ref.putData(
          bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        uploadTask = ref.putFile(File(imageFile.path));
      }

      // Attendre la fin de l'upload
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Mettre à jour Firestore
      await _firestore.collection('eleves').doc(eleveId).update({
        'photoUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Photo enfant uploadée: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Erreur upload photo enfant: $e');
      rethrow;
    }
  }

  /// Supprimer la photo de profil d'un enfant
  Future<void> deleteChildPhoto(String eleveId) async {
    try {
      // Supprimer de Storage
      final ref = _storage.ref().child('profiles/eleves/$eleveId.jpg');
      await ref.delete();

      // Supprimer de Firestore
      await _firestore.collection('eleves').doc(eleveId).update({
        'photoUrl': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Photo enfant supprimée');
    } catch (e) {
      print('❌ Erreur suppression photo enfant: $e');
      // Ne pas rethrow si le fichier n'existe pas
    }
  }

  // ============================================================================
  // HELPERS
  // ============================================================================

  /// Afficher une boîte de dialogue pour choisir la source
  static Future<ImageSource?> showImageSourceDialog(context) async {
    return showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir une source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galerie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Appareil photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  /// Récupérer l'URL de la photo depuis Firestore
  Future<String?> getParentPhotoUrl() async {
    if (currentUserId == null) return null;

    try {
      final doc = await _firestore.collection('familles').doc(currentUserId).get();
      return doc.data()?['photoUrl'];
    } catch (e) {
      return null;
    }
  }

  /// Récupérer l'URL de la photo d'un enfant
  Future<String?> getChildPhotoUrl(String eleveId) async {
    try {
      final doc = await _firestore.collection('eleves').doc(eleveId).get();
      return doc.data()?['photoUrl'];
    } catch (e) {
      return null;
    }
  }
}