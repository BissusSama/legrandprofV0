import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_colors.dart';
import 'mission_detail_screen.dart';

class MissionsProfScreen extends StatelessWidget {
  const MissionsProfScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        title: const Text(
          'Mes missions',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFE8E5F5),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: uid == null
          ? const Center(child: Text('Non connecté'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('missions')
                  .where('professeurId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF6B4CE6),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aucune mission pour le moment',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                // Trier : traitement d'abord, puis en_cours
                final docs = snapshot.data!.docs;
                docs.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aStatut = aData['statut'] ?? '';
                  final bStatut = bData['statut'] ?? '';
                  if (aStatut == 'traitement' && bStatut != 'traitement') return -1;
                  if (aStatut != 'traitement' && bStatut == 'traitement') return 1;
                  return 0;
                });

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      return _MissionCard(
                        missionId: doc.id,
                        data: data,
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final String missionId;
  final Map<String, dynamic> data;

  const _MissionCard({
    required this.missionId,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final eleveId = data['eleveId'] as String?;
    final familleId = data['familleId'] as String?;

    return FutureBuilder<List<DocumentSnapshot>>(
      future: Future.wait([
        if (eleveId != null)
          FirebaseFirestore.instance.collection('eleves').doc(eleveId).get()
        else
          Future.value(null as dynamic),
        if (familleId != null)
          FirebaseFirestore.instance.collection('familles').doc(familleId).get()
        else
          Future.value(null as dynamic),
      ]),
      builder: (context, snap) {
        String studentName = data['prenomEleve'] ?? '—';
        String level = data['niveauEleve'] ?? '';
        String family = data['nomFamille'] ?? '';
        String subject = data['matiere'] ?? '';
        String? photoUrl;

        if (snap.hasData) {
          final eleveDoc = snap.data![0];
          final familleDoc = snap.data![1];
          if (eleveDoc != null && eleveDoc.exists) {
            final e = eleveDoc.data() as Map<String, dynamic>;
            studentName = e['prenom'] ?? studentName;
            level = e['niveau'] ?? level;
            photoUrl = e['photoUrl'];
          }
          if (familleDoc != null && familleDoc.exists) {
            final f = familleDoc.data() as Map<String, dynamic>;
            family = f['nomFamille'] ?? f['prenomParent'] ?? family;
          }
        }

        final statut = data['statut'] ?? 'en_attente';
        final status = _parseStatut(statut);

        // Construire l'objet Mission pour MissionDetailScreen
        final mission = Mission(
          id: missionId,
          studentName: studentName,
          family: family,
          subject: subject,
          level: level,
          status: status,
          schedule: data['horaires'],
          location: data['lieu'],
          rate: (data['tarifHoraire'] as num?)?.toDouble(),
          availability: _parseAvailability(data['disponibilites']),
        );

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MissionDetailScreen(mission: mission),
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
                    // Photo de l'élève - Carrée 65x65px avec border radius 18
                    Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(18),
                        image: photoUrl != null
                            ? DecorationImage(
                                image: NetworkImage(photoUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: photoUrl == null
                          ? const Icon(Icons.person, size: 24, color: Colors.grey)
                          : null,
                    ),
                    const SizedBox(width: 16),

                    // Informations
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Prénom et classe sur la même ligne
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: studentName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                TextSpan(
                                  text: level.isNotEmpty ? ', $level' : '',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Famille : $family',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subject,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B46C1),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Statut en top right
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _getStatusTextColor(status),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  MissionStatus _parseStatut(String s) {
    switch (s) {
      case 'en_cours': return MissionStatus.enCours;
      case 'traitement': return MissionStatus.traitement;
      default: return MissionStatus.enAttente;
    }
  }

  Map<String, String>? _parseAvailability(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return null;
  }

  Color _getStatusColor(MissionStatus status) {
    switch (status) {
      case MissionStatus.enCours: return const Color(0xFFD1FAE5);
      case MissionStatus.traitement: return const Color(0xFFFFEDD5);
      case MissionStatus.enAttente: return const Color(0xFFE5E7EB);
    }
  }

  Color _getStatusTextColor(MissionStatus status) {
    switch (status) {
      case MissionStatus.enCours: return const Color(0xFF059669);
      case MissionStatus.traitement: return const Color(0xFFEA580C);
      case MissionStatus.enAttente: return const Color(0xFF6B7280);
    }
  }

  String _getStatusText(MissionStatus status) {
    switch (status) {
      case MissionStatus.enCours: return 'En cours';
      case MissionStatus.traitement: return 'Traitement';
      case MissionStatus.enAttente: return 'En attente';
    }
  }
}

// ─── Modèles de données (identiques à l'original) ───────────────────────────

enum MissionStatus { enCours, traitement, enAttente }

class Mission {
  final String id;
  final String studentName;
  final String family;
  final String subject;
  final String level;
  final MissionStatus status;
  final String? schedule;
  final String? location;
  final double? rate;
  final ProfileInfo? profileInfo;
  final Map<String, String>? availability;
  final String? firstCourseDate;

  Mission({
    required this.id,
    required this.studentName,
    required this.family,
    required this.subject,
    required this.level,
    required this.status,
    this.schedule,
    this.location,
    this.rate,
    this.profileInfo,
    this.availability,
    this.firstCourseDate,
  });
}

class ProfileInfo {
  final String lastNote;
  final String lastEval;
  final String motivation;
  final String workStyle;

  ProfileInfo({
    required this.lastNote,
    required this.lastEval,
    required this.motivation,
    required this.workStyle,
  });
}