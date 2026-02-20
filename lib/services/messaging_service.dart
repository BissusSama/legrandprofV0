import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service de gestion de la messagerie entre parents et professeurs
/// 
/// Fonctionnalités :
/// - Création automatique de conversations lors de l'acceptation d'une demande
/// - Envoi et réception de messages en temps réel
/// - Gestion des messages non lus
/// - Statut en ligne/hors ligne
/// - Support des notifications FCM
class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // ============================================================================
  // CRÉATION DE CONVERSATIONS
  // ============================================================================

  /// Crée une conversation automatiquement quand une demande est acceptée par un prof
  /// 
  /// À appeler depuis le backend professeur quand il accepte une demande
  /// 
  /// Paramètres :
  /// - [demandeId] : ID de la demande acceptée
  /// - [parentId] : ID du parent
  /// - [professeurId] : ID du professeur
  /// - [professeurNom] : Nom complet du professeur
  /// - [matiere] : Matière enseignée
  /// - [eleveNom] : Nom de l'élève concerné
  /// 
  /// Retourne l'ID de la conversation créée ou existante
  Future<String> createConversationFromDemande({
    required String demandeId,
    required String parentId,
    required String professeurId,
    required String professeurNom,
    required String matiere,
    required String eleveNom,
  }) async {
    try {
      // Vérifier si une conversation existe déjà pour cette demande
      final existingConversation = await _firestore
          .collection('conversations')
          .where('demandeId', isEqualTo: demandeId)
          .limit(1)
          .get();

      if (existingConversation.docs.isNotEmpty) {
        print('✅ Conversation existante trouvée pour la demande $demandeId');
        return existingConversation.docs.first.id;
      }

      // Créer une nouvelle conversation
      final conversationRef = _firestore.collection('conversations').doc();

      final conversationData = {
        'participantIds': [parentId, professeurId],
        'parentId': parentId,
        'teacherId': professeurId,
        'teacherName': professeurNom,
        'teacherOnline': false,
        'subject': matiere,
        'studentName': eleveNom,
        'demandeId': demandeId,
        'lastMessage': 'Nouvelle conversation',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount_$parentId': 0,
        'unreadCount_$professeurId': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await conversationRef.set(conversationData);

      print('✅ Conversation créée : ${conversationRef.id}');
      print('   Parent: $parentId');
      print('   Professeur: $professeurId ($professeurNom)');
      print('   Matière: $matiere');
      print('   Élève: $eleveNom');

      // Envoyer un message automatique de bienvenue
      await sendSystemMessage(
        conversationId: conversationRef.id,
        message: 'Le professeur $professeurNom a accepté votre demande de cours en $matiere pour $eleveNom. Vous pouvez maintenant échanger directement !',
      );

      return conversationRef.id;
    } catch (e) {
      print('❌ Erreur lors de la création de la conversation: $e');
      rethrow;
    }
  }

  /// Crée une conversation manuelle (pour les tests ou cas spéciaux)
  Future<String> createConversation({
    required String parentId,
    required String professeurId,
    required String professeurNom,
    required String matiere,
    required String eleveNom,
    String? demandeId,
  }) async {
    try {
      final conversationRef = _firestore.collection('conversations').doc();

      final conversationData = {
        'participantIds': [parentId, professeurId],
        'parentId': parentId,
        'teacherId': professeurId,
        'teacherName': professeurNom,
        'teacherOnline': false,
        'subject': matiere,
        'studentName': eleveNom,
        'demandeId': demandeId ?? '',
        'lastMessage': 'Nouvelle conversation',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount_$parentId': 0,
        'unreadCount_$professeurId': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await conversationRef.set(conversationData);
      return conversationRef.id;
    } catch (e) {
      print('❌ Erreur lors de la création de la conversation: $e');
      rethrow;
    }
  }

  // ============================================================================
  // ENVOI DE MESSAGES
  // ============================================================================

  /// Envoie un message dans une conversation
  /// 
  /// Gère automatiquement :
  /// - L'ajout du message dans la sous-collection
  /// - La mise à jour du lastMessage
  /// - L'incrémentation du compteur de non lus
  /// - Le timestamp
  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    if (text.trim().isEmpty) {
      return;
    }

    try {
      final conversationRef = _firestore
          .collection('conversations')
          .doc(conversationId);

      // Récupérer les infos de la conversation
      final conversationSnap = await conversationRef.get();
      if (!conversationSnap.exists) {
        throw Exception('Conversation introuvable');
      }

      final conversationData = conversationSnap.data()!;
      final participantIds = List<String>.from(conversationData['participantIds'] ?? []);
      final otherUserId = participantIds.firstWhere(
        (id) => id != currentUserId,
        orElse: () => '',
      );

      // Ajouter le message dans la sous-collection
      await conversationRef.collection('messages').add({
        'text': text.trim(),
        'senderId': currentUserId,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

      // Mettre à jour la conversation
      await conversationRef.update({
        'lastMessage': text.trim(),
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount_$otherUserId': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Message envoyé dans la conversation $conversationId');

      // TODO: Envoyer une notification FCM à l'autre utilisateur
      // await _sendPushNotification(otherUserId, text);

    } catch (e) {
      print('❌ Erreur lors de l\'envoi du message: $e');
      rethrow;
    }
  }

  /// Envoie un message système (automatique)
  Future<void> sendSystemMessage({
    required String conversationId,
    required String message,
  }) async {
    try {
      final conversationRef = _firestore
          .collection('conversations')
          .doc(conversationId);

      // Ajouter le message système
      await conversationRef.collection('messages').add({
        'text': message,
        'senderId': 'system',
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
        'isSystem': true,
      });

      // Mettre à jour la conversation
      await conversationRef.update({
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Erreur lors de l\'envoi du message système: $e');
    }
  }

  // ============================================================================
  // GESTION DES MESSAGES NON LUS
  // ============================================================================

  /// Marque tous les messages d'une conversation comme lus pour l'utilisateur actuel
  Future<void> markConversationAsRead(String conversationId) async {
    if (currentUserId == null) return;

    try {
      final conversationRef = _firestore
          .collection('conversations')
          .doc(conversationId);

      // Réinitialiser le compteur de non lus
      await conversationRef.update({
        'unreadCount_$currentUserId': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Marquer tous les messages comme lus
      final messages = await conversationRef
          .collection('messages')
          .where('senderId', isNotEqualTo: currentUserId)
          .where('read', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in messages.docs) {
        batch.update(doc.reference, {'read': true});
      }
      await batch.commit();

      print('✅ Messages marqués comme lus dans la conversation $conversationId');
    } catch (e) {
      print('❌ Erreur lors du marquage des messages: $e');
    }
  }

  /// Récupère le nombre total de messages non lus pour l'utilisateur actuel
  Stream<int> getTotalUnreadCount() {
    if (currentUserId == null) {
      return Stream.value(0);
    }

    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: currentUserId)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final unread = data['unreadCount_$currentUserId'] ?? 0;
        total += unread as int;
      }
      return total;
    });
  }

  // ============================================================================
  // RÉCUPÉRATION DES CONVERSATIONS ET MESSAGES
  // ============================================================================

  /// Stream de toutes les conversations de l'utilisateur actuel
  Stream<QuerySnapshot> getConversations() {
    if (currentUserId == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  /// Stream des messages d'une conversation
  Stream<QuerySnapshot> getMessages(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  /// Récupère une conversation spécifique
  Future<DocumentSnapshot> getConversation(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .get();
  }

  /// Vérifie si une conversation existe pour une demande donnée
  Future<String?> getConversationIdByDemande(String demandeId) async {
    try {
      final querySnapshot = await _firestore
          .collection('conversations')
          .where('demandeId', isEqualTo: demandeId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.id;
      }
      return null;
    } catch (e) {
      print('❌ Erreur lors de la recherche de conversation: $e');
      return null;
    }
  }

  // ============================================================================
  // STATUT EN LIGNE / HORS LIGNE
  // ============================================================================

  /// Met à jour le statut en ligne du professeur
  /// À appeler depuis l'app professeur quand il ouvre/ferme l'app
  Future<void> updateTeacherOnlineStatus({
    required String teacherId,
    required bool isOnline,
  }) async {
    try {
      // Mettre à jour toutes les conversations du professeur
      final conversations = await _firestore
          .collection('conversations')
          .where('teacherId', isEqualTo: teacherId)
          .get();

      final batch = _firestore.batch();
      for (final doc in conversations.docs) {
        batch.update(doc.reference, {
          'teacherOnline': isOnline,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      print('✅ Statut en ligne mis à jour pour le professeur $teacherId: $isOnline');
    } catch (e) {
      print('❌ Erreur lors de la mise à jour du statut: $e');
    }
  }

  // ============================================================================
  // SUPPRESSION
  // ============================================================================

  /// Supprime une conversation (et tous ses messages)
  /// À utiliser avec précaution
  Future<void> deleteConversation(String conversationId) async {
    try {
      final conversationRef = _firestore
          .collection('conversations')
          .doc(conversationId);

      // Supprimer tous les messages
      final messages = await conversationRef.collection('messages').get();
      final batch = _firestore.batch();
      for (final doc in messages.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Supprimer la conversation
      await conversationRef.delete();

      print('✅ Conversation supprimée : $conversationId');
    } catch (e) {
      print('❌ Erreur lors de la suppression de la conversation: $e');
      rethrow;
    }
  }

  // ============================================================================
  // NOTIFICATIONS (À implémenter avec FCM)
  // ============================================================================

  /// Envoie une notification push à un utilisateur
  /// TODO: Implémenter avec FCM
  Future<void> _sendPushNotification(String userId, String message) async {
    // Récupérer le token FCM de l'utilisateur
    // Envoyer la notification via Cloud Functions ou l'API FCM
    print('📱 Notification à envoyer à $userId: $message');
  }
}