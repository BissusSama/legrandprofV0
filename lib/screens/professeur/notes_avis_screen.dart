import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class NotesAvisScreen extends StatelessWidget {
  const NotesAvisScreen({Key? key}) : super(key: key);

  final List<Map<String, dynamic>> _avis = const [
    {
      'auteur': 'Nathalie TEDONFACK',
      'note': 4,
      'commentaire': 'Daniel est pédagogue et bienveillant. Anaë a repris confiance en elle même et a considérablement évolué.\nMerci Daniel.',
      'date': '13 décembre 2024',
    },
    {
      'auteur': 'Nathalie TEDONFACK',
      'note': 4,
      'commentaire': 'Daniel est pédagogue et bienveillant. Anaë a repris confiance en elle même et a considérablement évolué.\nMerci Daniel.',
      'date': '13 décembre 2024',
    },
    {
      'auteur': 'Nathalie TEDONFACK',
      'note': 4,
      'commentaire': 'Daniel est pédagogue et bienveillant. Anaë a repris confiance en elle même et a considérablement évolué.\nMerci Daniel.',
      'date': '13 décembre 2024',
    },
    {
      'auteur': 'Nathalie TEDONFACK',
      'note': 4,
      'commentaire': 'Daniel est pédagogue et bienveillant. Anaë a repris confiance en elle même et a considérablement évolué.\nMerci Daniel.',
      'date': '13 décembre 2024',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final double moyenneNote = 4.0;
    final int totalAvis = _avis.length;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notes et avis',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Moyenne globale
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      index < moyenneNote.floor()
                          ? Icons.star
                          : (index < moyenneNote 
                              ? Icons.star_half 
                              : Icons.star_border),
                      color: const Color(0xFF6B4CE6),
                      size: 32,
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Text(
                  '$totalAvis Notes et avis',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Liste des avis
          ..._avis.map((avis) => _buildAvisCard(avis)).toList(),
        ],
      ),
    );
  }

  Widget _buildAvisCard(Map<String, dynamic> avis) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec nom et note
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  avis['auteur'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < avis['note']
                        ? Icons.star
                        : Icons.star_border,
                    color: const Color(0xFF6B4CE6),
                    size: 20,
                  );
                }),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Commentaire
          Text(
            avis['commentaire'],
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Date
          Text(
            avis['date'],
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}