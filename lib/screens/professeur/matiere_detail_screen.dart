import 'package:flutter/material.dart';
import 'evaluation_screen.dart';
import 'matieres_enseignees_screen.dart';

class MatiereDetailScreen extends StatelessWidget {
  final Matiere matiere;

  const MatiereDetailScreen({
    Key? key,
    required this.matiere,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Générer les cycles basés sur les cycles de la matière
    final cycles = matiere.cycles.asMap().entries.map((entry) {
      int idx = entry.key;
      String cycle = entry.value;
      
      // Simuler différents statuts pour la démo
      if (idx == 0) {
        return {
          'nom': cycle,
          'note': 15,
          'statut': 'validé',
          'date': '15 Août 2024',
        };
      } else if (idx == 1) {
        return {
          'nom': cycle,
          'note': 8,
          'statut': 'échoué',
          'date': '22 Août 2024',
        };
      } else {
        return {
          'nom': cycle,
          'note': null,
          'statut': 'en_attente',
          'date': null,
        };
      }
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              matiere.nom,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              matiere.cycles.join(' • '),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // En-tête avec informations générales
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.book, color: Color(0xFF6B4CE6)),
                    const SizedBox(width: 8),
                    Text(
                      matiere.nom,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Cycles : ${matiere.cycles.join(', ')}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Progression du professeur',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Liste des cycles
          ...cycles.map((cycle) => _buildCycleCard(context, cycle)).toList(),
        ],
      ),
    );
  }

  Widget _buildCycleCard(BuildContext context, Map<String, dynamic> cycle) {
    final statut = cycle['statut'] as String;
    final note = cycle['note'] as int?;
    
    Color couleurStatut;
    String texteStatut;
    IconData iconeStatut;
    String texteBouton;
    bool boutonActif;

    // Déterminer les couleurs et textes selon le statut
    if (statut == 'validé') {
      couleurStatut = Colors.green;
      texteStatut = 'Validé';
      iconeStatut = Icons.check_circle;
      texteBouton = 'Repasser';
      boutonActif = true;
    } else if (statut == 'échoué') {
      couleurStatut = Colors.red;
      texteStatut = 'Échoué';
      iconeStatut = Icons.cancel;
      texteBouton = 'Repasser';
      boutonActif = true;
    } else {
      couleurStatut = Colors.orange;
      texteStatut = 'En attente';
      iconeStatut = Icons.schedule;
      texteBouton = 'Évaluation';
      boutonActif = true;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête du cycle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(iconeStatut, color: couleurStatut, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    cycle['nom'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (note != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: couleurStatut.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    '$note/20',
                    style: TextStyle(
                      color: couleurStatut,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          // Statut
          Row(
            children: [
              Text(
                'Statut : ',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                texteStatut,
                style: TextStyle(
                  fontSize: 14,
                  color: couleurStatut,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          // Date si disponible
          if (cycle['date'] != null) ...[
            const SizedBox(height: 4),
            Text(
              'Date : ${cycle['date']}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Bouton d'action
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: boutonActif
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EvaluationScreen(
                            matiere: matiere.nom,
                            niveau: matiere.cycles.join(', '),
                            cycle: cycle['nom'],
                            isReprise: statut != 'en_attente',
                          ),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B4CE6),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                texteBouton,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}