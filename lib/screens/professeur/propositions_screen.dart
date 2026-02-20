// lib/screens/professeur/propositions_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_colors.dart';
import 'proposition_detail_screen.dart';

class PropositionsScreen extends StatelessWidget {
  const PropositionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        title: const Text(
          'Propositions de cours',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
      body: uid == null
          ? const Center(child: Text('Non connecté'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('demandes')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF6B4CE6)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aucune proposition pour le moment',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                final docs = snapshot.data!.docs;
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      return _PropositionCard(
                          docId: doc.id, data: data, uid: uid);
                    },
                  ),
                );
              },
            ),
    );
  }
}

class _PropositionCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final String uid;

  const _PropositionCard(
      {required this.docId, required this.data, required this.uid});

  @override
  Widget build(BuildContext context) {
    final lieu = data['lieu'] ?? data['quartier'] ?? '—';
    final matieres = data['matiere'] ?? data['matieres'] ?? '—';
    final classe = data['niveau'] ?? data['classe'] ?? '—';
    final tarifMax = data['tarifMax'] ?? data['ratePerHour'] ?? 0;

    // Date de début
    String dateDebut = data['dateDebut'] ?? '';
    if (dateDebut.isEmpty) {
      final ts = data['createdAt'] as Timestamp?;
      if (ts != null) {
        final d = ts.toDate();
        const moisNoms = [
          'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
          'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
        ];
        dateDebut = '${d.day} ${moisNoms[d.month - 1]} ${d.year}';
      }
    }

    // Statut selon si le prof a déjà postulé
    final postulants = List<String>.from(data['postulants'] ?? []);
    PropositionStatus status;
    if (postulants.contains(uid)) {
      status = PropositionStatus.interesse;
    } else {
      final ts = data['createdAt'] as Timestamp?;
      final isNew = ts != null &&
          DateTime.now().difference(ts.toDate()).inDays <= 7;
      status =
          isNew ? PropositionStatus.nouvelle : PropositionStatus.ignoree;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PropositionDetailScreen(
              lieu: lieu,
              matieres: matieres,
              classe: classe,
              dateDebut: dateDebut,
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
                offset: const Offset(0, 2)),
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
                      Text(lieu,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                      const SizedBox(height: 4),
                      Text(matieres,
                          style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B46C1),
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(classe,
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey[600])),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.calendar_today,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text('Début souhaité : $dateDebut',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ]),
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(_getStatusText(status),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _getStatusTextColor(status))),
                  ),
                  const SizedBox(height: 6),
                  Text('${tarifMax}F/h',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryPurple)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(PropositionStatus s) {
    switch (s) {
      case PropositionStatus.nouvelle:
        return const Color(0xFFEDE9FE);
      case PropositionStatus.interesse:
        return const Color(0xFFD1FAE5);
      case PropositionStatus.ignoree:
        return const Color(0xFFE5E7EB);
    }
  }

  Color _getStatusTextColor(PropositionStatus s) {
    switch (s) {
      case PropositionStatus.nouvelle:
        return AppColors.primaryPurple;
      case PropositionStatus.interesse:
        return const Color(0xFF059669);
      case PropositionStatus.ignoree:
        return const Color(0xFF6B7280);
    }
  }

  String _getStatusText(PropositionStatus s) {
    switch (s) {
      case PropositionStatus.nouvelle:
        return 'Nouvelle';
      case PropositionStatus.interesse:
        return 'Intéressé';
      case PropositionStatus.ignoree:
        return 'Ignoré';
    }
  }
}

// ── Modèles (identiques à l'original) ────────────────────────────────────────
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