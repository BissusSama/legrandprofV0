import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';

class NotesAvisScreen extends StatelessWidget {
  const NotesAvisScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
        title: const Text('Notes et avis', style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: uid == null
          ? const Center(child: Text('Non connecté'))
          : StreamBuilder<QuerySnapshot>(
              // TODO: créer collection 'evaluations' si elle n'existe pas encore
              stream: FirebaseFirestore.instance
                  .collection('evaluations')
                  .where('professeurId', isEqualTo: uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF6B4CE6)));
                }
                if (snap.hasError) {
                  return Center(child: Text('Erreur : ${snap.error}'));
                }

                final docs = snap.data?.docs ?? [];

                // Calcul de la moyenne
                double moyenneNote = 0;
                if (docs.isNotEmpty) {
                  final total = docs.fold<double>(0, (s, d) => s + (((d.data() as Map)['note'] as num?)?.toDouble() ?? 0));
                  moyenneNote = total / docs.length;
                }
                final totalAvis = docs.length;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Moyenne globale
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(50)),
                      child: Column(children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) => Icon(
                            i < moyenneNote.floor() ? Icons.star : (i < moyenneNote ? Icons.star_half : Icons.star_border),
                            color: const Color(0xFF6B4CE6), size: 32,
                          )),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$totalAvis Notes et avis',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ]),
                    ),

                    const SizedBox(height: 24),

                    // Liste des avis
                    if (docs.isEmpty)
                      const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Aucun avis pour le moment', style: TextStyle(color: Colors.grey, fontSize: 16))))
                    else
                      ...docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return _AvisCardFirebase(data: data);
                      }),
                  ],
                );
              },
            ),
    );
  }
}

class _AvisCardFirebase extends StatelessWidget {
  final Map<String, dynamic> data;
  const _AvisCardFirebase({required this.data});

  @override
  Widget build(BuildContext context) {
    final note = (data['note'] as num?)?.toInt() ?? 0;
    final commentaire = data['commentaire'] ?? data['comment'] ?? '';
    final familleId = data['familleId'] as String?;
    final createdAtTs = data['createdAt'] as Timestamp?;
    final date = createdAtTs?.toDate();

    String dateLabel = '';
    if (date != null) {
      const mois = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
      dateLabel = '${date.day} ${mois[date.month - 1]} ${date.year}';
    }

    return FutureBuilder<DocumentSnapshot?>(
      future: familleId != null ? FirebaseFirestore.instance.collection('familles').doc(familleId).get() : Future.value(null),
      builder: (context, famSnap) {
        final fData = famSnap.data?.data() as Map<String, dynamic>? ?? {};
        final auteur = data['auteur'] ?? '${fData['prenomParent'] ?? ''} ${fData['nomFamille'] ?? ''}'.trim();

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(auteur.isNotEmpty ? auteur : 'Famille', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary))),
              Row(children: List.generate(5, (i) => Icon(i < note ? Icons.star : Icons.star_border, color: const Color(0xFF6B4CE6), size: 20))),
            ]),
            const SizedBox(height: 12),
            Text(commentaire, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.5)),
            const SizedBox(height: 12),
            Text(dateLabel, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ]),
        );
      },
    );
  }
}