import 'package:flutter/material.dart';
import 'matiere_detail_screen.dart';

class MatieresEnseigneesScreen extends StatelessWidget {
  const MatieresEnseigneesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matieres = [
      Matiere(
        nom: 'Soutien scolaire',
        cycles: ['Primaire'],
        isEvalue: true,
      ),
      Matiere(
        nom: 'Mathématiques',
        cycles: ['1er cycle', '2nd cycle'],
        isEvalue: true,
      ),
      Matiere(
        nom: 'Physiques',
        cycles: ['1er cycle'],
        isEvalue: false,
      ),
      Matiere(
        nom: 'Chimie',
        cycles: ['1er cycle', '2nd cycle'],
        isEvalue: false,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Matières enseignées',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: matieres.length,
                itemBuilder: (context, index) {
                  final matiere = matieres[index];
                  return _buildMatiereCard(context, matiere);
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Ajouter une matière
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Ajouter une matière',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatiereCard(BuildContext context, Matiere matiere) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MatiereDetailScreen(matiere: matiere),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        matiere.nom,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: matiere.isEvalue
                              ? const Color(0xFFD1FAE5)
                              : const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          matiere.isEvalue ? 'Évalué' : 'Non évalué',
                          style: TextStyle(
                            fontSize: 12,
                            color: matiere.isEvalue
                                ? const Color(0xFF059669)
                                : const Color(0xFFDC2626),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    matiere.cycles.join('\n'),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class Matiere {
  final String nom;
  final List<String> cycles;
  final bool isEvalue;

  Matiere({
    required this.nom,
    required this.cycles,
    required this.isEvalue,
  });
}