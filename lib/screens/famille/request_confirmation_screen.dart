import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ============================================================================
// ÉCRAN DE CONFIRMATION DEMANDE - AVEC VALIDATION FIRESTORE
// ============================================================================

class RequestConfirmationScreen extends StatelessWidget {
  final String parentName;
  final String studentName;
  final String? eleveId;
  final String? eleveClasse;
  final String? matiere;
  final String? frequence;
  final String? dateDebut;
  final String? lieu;
  final int? montant;
  final Map<String, dynamic>? disponibilites;

  const RequestConfirmationScreen({
    Key? key,
    required this.parentName,
    required this.studentName,
    this.eleveId,
    this.eleveClasse,
    this.matiere,
    this.frequence,
    this.dateDebut,
    this.lieu,
    this.montant,
    this.disponibilites,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Recherche',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: userId == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Utilisateur non connecté'),
                ],
              ),
            )
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('familles')
                  .doc(userId)
                  .snapshots(),
              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B46C1)),
                    ),
                  );
                }

                // Récupérer le prénom du parent
                String prenomParent = 'Parent';
                if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  prenomParent = data['prenomParent'] ?? 'Parent';
                }

                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      
                      // Titre avec prénom dynamique
                      Text(
                        '$prenomParent, votre demande a\nété bien reçue',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Nous la traitons rapidement',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF6B46C1),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        'Nous sélectionnons le meilleur prof pour\n$studentName.',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Vous serez notifié au plus tard dans 24h.',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Lien méthode
                      InkWell(
                        onTap: () {
                          // TODO: Ouvrir page méthode
                        },
                        child: const Row(
                          children: [
                            Text(
                              'Tout savoir sur notre méthode',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B46C1),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward,
                              size: 18,
                              color: Color(0xFF6B46C1),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Résumé de la demande
                      if (matiere != null || frequence != null || dateDebut != null) ...[
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Résumé de votre demande',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              if (matiere != null && matiere!.isNotEmpty)
                                _buildSummaryRow('Matière', matiere!),
                              
                              if (frequence != null && frequence!.isNotEmpty)
                                _buildSummaryRow('Fréquence', frequence!),
                              
                              if (dateDebut != null && dateDebut!.isNotEmpty)
                                _buildSummaryRow('Début souhaité', dateDebut!),
                              
                              if (lieu != null && lieu!.isNotEmpty)
                                _buildSummaryRow('Lieu', lieu!),
                              
                              if (montant != null && montant! > 0)
                                _buildSummaryRow('Budget', '$montant FCFA'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      const Spacer(),

                      // Boutons d'action
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () => _validerDemande(context, userId!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B46C1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Valider ma demande',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton(
                          onPressed: () {
                            // Retour à l'écran des enfants
                            Navigator.popUntil(context, (route) => route.isFirst);
                            Navigator.pushNamed(context, '/parent/mes-enfants');
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF6B46C1), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Suivre ma demande',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B46C1),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _validerDemande(BuildContext context, String parentId) async {
    try {
      // Afficher un indicateur de chargement
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6B46C1),
          ),
        ),
      );

      print('📝 Création de la demande:');
      print('   - parentId: $parentId');
      print('   - eleveId: $eleveId');
      print('   - eleveNom: $studentName');
      print('   - eleveClasse: $eleveClasse');
      print('   - matiere: $matiere');

      // Enregistrer la demande dans Firestore
      await FirebaseFirestore.instance.collection('demandes').add({
        'parentId': parentId,
        'eleveId': eleveId ?? '',
        'eleveNom': studentName,
        'eleveClasse': eleveClasse ?? '',
        'matiere': matiere ?? '',
        'professeurNom': 'Prof. En sélection',
        'professeurId': '',
        'montant': montant ?? 0,
        'frequence': frequence ?? '',
        'dateDebut': dateDebut ?? '',
        'lieu': lieu ?? '',
        'disponibilites': disponibilites ?? {},
        'statut': 'en_attente', // en_attente, en_cours, acceptee, refusee
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Demande créée avec succès');

      // Fermer le dialog de chargement
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Afficher un message de succès
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Demande validée avec succès !'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Attendre un peu pour que l'utilisateur voie le message
      await Future.delayed(const Duration(milliseconds: 800));

      // Rediriger vers l'écran de l'enfant
      if (context.mounted) {
        // Retourner à l'écran principal et naviguer vers mes enfants
        Navigator.popUntil(context, (route) => route.isFirst);
        Navigator.pushNamed(context, '/parent/mes-enfants');
      }
    } catch (e) {
      // Fermer le dialog de chargement si toujours ouvert
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Afficher l'erreur
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}