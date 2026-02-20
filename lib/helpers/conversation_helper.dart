import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:legrandprof/services/messaging_service.dart';

/// Helper pour créer automatiquement des conversations
/// quand une demande est acceptée par un professeur
class ConversationHelper {
  final MessagingService _messagingService = MessagingService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Crée une conversation quand un professeur accepte une demande
  /// 
  /// À appeler depuis le backend professeur (prof accepte la demande)
  /// ou depuis le backend admin (admin attribue un prof à une demande)
  /// 
  /// Exemple d'utilisation :
  /// ```dart
  /// final helper = ConversationHelper();
  /// await helper.createConversationOnDemandeAcceptation(
  ///   demandeId: demande.id,
  /// );
  /// ```
  Future<String?> createConversationOnDemandeAcceptation(
      String demandeId) async {
    try {
      print('🔄 Création de conversation pour la demande: $demandeId');

      // Récupérer les données de la demande
      final demandeDoc =
          await _firestore.collection('demandes').doc(demandeId).get();

      if (!demandeDoc.exists) {
        print('❌ Demande introuvable: $demandeId');
        return null;
      }

      final demandeData = demandeDoc.data()!;

      // Vérifier que la demande a un professeur assigné
      final professeurId = demandeData['professeurId'] as String?;
      if (professeurId == null || professeurId.isEmpty) {
        print('❌ Aucun professeur assigné à cette demande');
        return null;
      }

      // Récupérer les infos du parent
      final parentId = demandeData['parentId'] as String;

      // Récupérer les infos du professeur
      final professeurDoc =
          await _firestore.collection('professeurs').doc(professeurId).get();

      if (!professeurDoc.exists) {
        print('❌ Professeur introuvable: $professeurId');
        return null;
      }

      final professeurData = professeurDoc.data()!;
      final professeurNom = professeurData['nomComplet'] ??
          '${professeurData['prenom'] ?? ''} ${professeurData['nom'] ?? ''}'
              .trim();

      // Extraire les infos de la demande
      final matiere = demandeData['matiere'] as String? ?? 'Cours';
      final eleveNom = demandeData['eleveNom'] as String? ?? 'Élève';

      // Créer la conversation
      final conversationId =
          await _messagingService.createConversationFromDemande(
        demandeId: demandeId,
        parentId: parentId,
        professeurId: professeurId,
        professeurNom: professeurNom,
        matiere: matiere,
        eleveNom: eleveNom,
      );

      // Mettre à jour la demande avec l'ID de la conversation
      await _firestore.collection('demandes').doc(demandeId).update({
        'conversationId': conversationId,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Conversation créée avec succès: $conversationId');
      return conversationId;
    } catch (e) {
      print('❌ Erreur lors de la création de la conversation: $e');
      return null;
    }
  }

  /// Met à jour le statut d'une demande ET crée la conversation si acceptée
  /// 
  /// À utiliser quand un admin ou un prof change le statut d'une demande
  /// 
  /// Exemple :
  /// ```dart
  /// await helper.updateDemandeStatusAndCreateConversation(
  ///   demandeId: 'demande_123',
  ///   newStatus: 'acceptee',
  ///   professeurId: 'prof_456', // Si c'est une attribution
  /// );
  /// ```
  Future<void> updateDemandeStatusAndCreateConversation({
    required String demandeId,
    required String newStatus,
    String? professeurId,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'statut': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Si on assigne un professeur, l'ajouter
      if (professeurId != null && professeurId.isNotEmpty) {
        // Récupérer le nom du professeur
        final professeurDoc =
            await _firestore.collection('professeurs').doc(professeurId).get();

        if (professeurDoc.exists) {
          final professeurData = professeurDoc.data()!;
          final professeurNom = professeurData['nomComplet'] ??
              '${professeurData['prenom'] ?? ''} ${professeurData['nom'] ?? ''}'
                  .trim();

          updateData['professeurId'] = professeurId;
          updateData['professeurNom'] = professeurNom;
        }
      }

      // Mettre à jour la demande
      await _firestore.collection('demandes').doc(demandeId).update(updateData);

      print('✅ Demande mise à jour: $demandeId → $newStatus');

      // Si la demande est acceptée, créer la conversation
      if (newStatus == 'acceptee') {
        await createConversationOnDemandeAcceptation(demandeId);
      }
    } catch (e) {
      print('❌ Erreur lors de la mise à jour de la demande: $e');
      rethrow;
    }
  }

  /// Vérifie si une conversation existe déjà pour une demande
  Future<bool> conversationExistsForDemande(String demandeId) async {
    try {
      final conversationId =
          await _messagingService.getConversationIdByDemande(demandeId);
      return conversationId != null;
    } catch (e) {
      return false;
    }
  }

  /// Récupère l'ID de la conversation pour une demande donnée
  Future<String?> getConversationIdForDemande(String demandeId) async {
    try {
      return await _messagingService.getConversationIdByDemande(demandeId);
    } catch (e) {
      return null;
    }
  }

  /// Crée des conversations en masse pour toutes les demandes acceptées
  /// qui n'ont pas encore de conversation
  /// 
  /// Utile pour la migration des données existantes
  Future<void> migrateExistingDemandesAcceptees() async {
    try {
      print('🔄 Migration des demandes acceptées...');

      final demandesAcceptees = await _firestore
          .collection('demandes')
          .where('statut', isEqualTo: 'acceptee')
          .get();

      int created = 0;
      int skipped = 0;

      for (final demandeDoc in demandesAcceptees.docs) {
        final demandeData = demandeDoc.data();
        final conversationId = demandeData['conversationId'] as String?;

        // Skip si une conversation existe déjà
        if (conversationId != null && conversationId.isNotEmpty) {
          skipped++;
          continue;
        }

        // Créer la conversation
        await createConversationOnDemandeAcceptation(demandeDoc.id);
        created++;

        // Pause pour éviter de surcharger Firestore
        await Future.delayed(const Duration(milliseconds: 100));
      }

      print('✅ Migration terminée:');
      print('   - $created conversations créées');
      print('   - $skipped demandes ignorées (conversation existante)');
    } catch (e) {
      print('❌ Erreur lors de la migration: $e');
    }
  }
}

/// Widget de debug pour tester la création de conversations
/// depuis les demandes (à ajouter temporairement dans ton app)
class DebugConversationCreationButton extends StatelessWidget {
  final String demandeId;

  const DebugConversationCreationButton({
    Key? key,
    required this.demandeId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () async {
        final helper = ConversationHelper();
        
        // Afficher un loader
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        try {
          final conversationId =
              await helper.createConversationOnDemandeAcceptation(demandeId);

          Navigator.pop(context); // Fermer le loader

          if (conversationId != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✅ Conversation créée: $conversationId'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ Impossible de créer la conversation'),
                backgroundColor: Colors.red,
              ),
            );
          }
        } catch (e) {
          Navigator.pop(context); // Fermer le loader
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Erreur: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      icon: const Icon(Icons.chat),
      label: const Text('Créer conversation'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6B46C1),
        foregroundColor: Colors.white,
      ),
    );
  }
}