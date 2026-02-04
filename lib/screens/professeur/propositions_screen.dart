// 📍 lib/screens/professeur/propositions_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import 'proposition_detail_screen.dart';

class PropositionsScreen extends StatelessWidget {
  const PropositionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Proposition> propositions = [
      Proposition(
        id: '1',
        lieu: 'Biyem-assi Lac, Yaoundé',
        matieres: 'Mathématiques',
        classe: 'Terminale C',
        dateDebut: '13 octobre 2025',
        status: PropositionStatus.nouvelle,
        disponible: true,
        ratePerHour: 1800,
      ),
      Proposition(
        id: '2',
        lieu: 'Fokou Mendong, Yaoundé',
        matieres: 'Physiques',
        classe: '1ère D',
        dateDebut: '8 octobre 2025',
        status: PropositionStatus.nouvelle,
        disponible: true,
        ratePerHour: 2000,
      ),
      Proposition(
        id: '3',
        lieu: 'Carrefour Acacia, Yaoundé',
        matieres: 'Mathématiques',
        classe: '2nde C',
        dateDebut: '31 septembre 2025',
        status: PropositionStatus.interesse,
        disponible: false,
        ratePerHour: 1500,
      ),
      Proposition(
        id: '4',
        lieu: 'Obili, Yaoundé',
        matieres: 'Chimie',
        classe: '3ème',
        dateDebut: '2 octobre 2025',
        status: PropositionStatus.ignoree,
        disponible: false,
        ratePerHour: 1300,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        title: const Text(
          'Propositions de cours',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFE8E5F5),
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: propositions.length,
          itemBuilder: (context, index) {
            final prop = propositions[index];
            return _buildPropositionCard(context, prop);
          },
        ),
      ),
    );
  }

  Widget _buildPropositionCard(BuildContext context, Proposition prop) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PropositionDetailScreen(
              lieu: prop.lieu,
              matieres: prop.matieres,
              classe: prop.classe,
              dateDebut: prop.dateDebut,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: prop.lieu,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        prop.matieres,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B46C1),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        prop.classe,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            'Début souhaité : ${prop.dateDebut}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(prop.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(prop.status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _getStatusTextColor(prop.status),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${prop.ratePerHour}F/h',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(PropositionStatus status) {
    switch (status) {
      case PropositionStatus.nouvelle:
        return const Color(0xFFEDE9FE);
      case PropositionStatus.interesse:
        return const Color(0xFFD1FAE5);
      case PropositionStatus.ignoree:
        return const Color(0xFFE5E7EB);
    }
  }

  Color _getStatusTextColor(PropositionStatus status) {
    switch (status) {
      case PropositionStatus.nouvelle:
        return AppColors.primaryPurple;
      case PropositionStatus.interesse:
        return const Color(0xFF059669);
      case PropositionStatus.ignoree:
        return const Color(0xFF6B7280);
    }
  }

  String _getStatusText(PropositionStatus status) {
    switch (status) {
      case PropositionStatus.nouvelle:
        return 'Nouvelle';
      case PropositionStatus.interesse:
        return 'Intéressé';
      case PropositionStatus.ignoree:
        return 'Ignoré';
    }
  }
}

enum PropositionStatus { nouvelle, interesse, ignoree }

class Proposition {
  final String id;
  final String lieu;
  final String matieres;
  final String classe;
  final String dateDebut;
  final PropositionStatus status;
  final bool disponible;
  final int ratePerHour;

  const Proposition({
    required this.id,
    required this.lieu,
    required this.matieres,
    required this.classe,
    required this.dateDebut,
    required this.status,
    required this.disponible,
    required this.ratePerHour,
  });
}