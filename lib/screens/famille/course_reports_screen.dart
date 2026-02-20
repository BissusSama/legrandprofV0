import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/snackbar_helper.dart';

class CourseReportsScreen extends StatefulWidget {
  final String studentName;
  final String studentClass;
  final String subject;
  // ID de l'élève pour charger ses séances depuis Firestore
  final String? eleveId;
  final String? missionId;

  const CourseReportsScreen({
    Key? key,
    required this.studentName,
    required this.studentClass,
    required this.subject,
    this.eleveId,
    this.missionId,
  }) : super(key: key);

  @override
  State<CourseReportsScreen> createState() => _CourseReportsScreenState();
}

class _CourseReportsScreenState extends State<CourseReportsScreen> {
  @override
  Widget build(BuildContext context) {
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
          'Rapports',
          style: TextStyle(
              color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Construire la requête selon les paramètres disponibles
    Query query = FirebaseFirestore.instance
        .collection('seances')
        .orderBy('date', descending: true);

    if (widget.missionId != null) {
      query = query.where('missionId', isEqualTo: widget.missionId);
    } else if (widget.eleveId != null) {
      // Trouver les missions de cet élève d'abord
      return FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('missions')
            .where('eleveId', isEqualTo: widget.eleveId)
            .get(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFF6B46C1)));
          }
          final missionIds =
              snap.data!.docs.map((d) => d.id).toList();
          if (missionIds.isEmpty) {
            return _buildEmptyState();
          }
          return _buildSeancesStream(
              FirebaseFirestore.instance
                  .collection('seances')
                  .where('missionId', whereIn: missionIds)
                  .orderBy('date', descending: true)
                  .snapshots());
        },
      );
    }

    return _buildSeancesStream(query.snapshots());
  }

  Widget _buildSeancesStream(Stream<QuerySnapshot> stream) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFF6B46C1)));
        }

        final docs = snap.data?.docs ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info élève
              Text(
                '${widget.studentName}, ${widget.studentClass} - ${widget.subject}',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),

              // Intervenants (prof de la mission)
              if (widget.missionId != null)
                _TeachersBadges(missionId: widget.missionId!),

              const SizedBox(height: 24),

              // Liste des rapports
              if (docs.isEmpty)
                _buildEmptyState()
              else
                ...docs.map((doc) {
                  final data =
                      doc.data() as Map<String, dynamic>;
                  return _buildReportCard(context, doc.id, data);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Text(
          'Aucun rapport de cours pour le moment.',
          style: TextStyle(color: Colors.grey, fontSize: 15),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildReportCard(
      BuildContext context, String seanceId, Map<String, dynamic> data) {
    final ts = data['date'] as Timestamp?;
    final date = ts?.toDate();
    final duree = data['duree'] as String? ?? '';
    final rapport = data['rapport'] as String? ?? '';
    final statut = data['statut'] as String? ?? 'en_attente';
    final professeurId = data['professeurId'] as String?;

    String dateLabel = '—';
    if (date != null) {
      const jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
      const mois = [
        'jan', 'fév', 'mar', 'avr', 'mai', 'jun',
        'jul', 'aoû', 'sep', 'oct', 'nov', 'déc'
      ];
      final h = date.hour.toString().padLeft(2, '0');
      final m = date.minute.toString().padLeft(2, '0');
      dateLabel =
          '${jours[date.weekday - 1]}. ${date.day} ${mois[date.month - 1]} ${date.year}, $h:$m';
    }

    Color statusColor = Colors.orange;
    String statusText = 'En attente';
    if (statut == 'validée') {
      statusColor = Colors.green;
      statusText = 'Validé';
    } else if (statut == 'contestée') {
      statusColor = Colors.red;
      statusText = 'Contesté';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date et durée
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(dateLabel,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B46C1))),
              if (duree.isNotEmpty)
                Text(duree,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B46C1))),
            ],
          ),
          const SizedBox(height: 12),

          // Contenu
          Text(rapport,
              style: const TextStyle(
                  fontSize: 13, height: 1.5, color: Colors.black87)),
          const SizedBox(height: 12),

          // Prof
          if (professeurId != null)
            _ProfName(professeurId: professeurId),
          const SizedBox(height: 8),

          // Statut ou boutons action
          if (statut == 'en_attente')
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReportValidationScreen(
                    seanceId: seanceId,
                    dateLabel: dateLabel,
                    duree: duree,
                    rapport: rapport,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(statusText,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor)),
                  ),
                  const Spacer(),
                  const Text('Appuyer pour valider',
                      style: TextStyle(
                          fontSize: 12, color: Colors.black38)),
                  const Icon(Icons.chevron_right,
                      size: 16, color: Colors.black38),
                ],
              ),
            )
          else
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(statusText,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor)),
            ),
        ],
      ),
    );
  }
}

// ── Widget nom du prof (FutureBuilder) ───────────────────────────────────────

class _ProfName extends StatelessWidget {
  final String professeurId;
  const _ProfName({required this.professeurId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(professeurId)
          .get(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox();
        final d = snap.data!.data() as Map<String, dynamic>? ?? {};
        final nom =
            '${d['prenom'] ?? ''} ${d['nom'] ?? ''}'.trim();
        return Text(
          'Prof: $nom',
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        );
      },
    );
  }
}

// ── Widget intervenants ───────────────────────────────────────────────────────

class _TeachersBadges extends StatelessWidget {
  final String missionId;
  const _TeachersBadges({required this.missionId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('missions')
          .doc(missionId)
          .get(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox();
        final d = snap.data!.data() as Map<String, dynamic>? ?? {};
        final professeurId = d['professeurId'] as String?;
        if (professeurId == null) return const SizedBox();

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(professeurId)
              .get(),
          builder: (context, profSnap) {
            if (!profSnap.hasData) return const SizedBox();
            final pd =
                profSnap.data!.data() as Map<String, dynamic>? ?? {};
            final nom =
                '${pd['prenom'] ?? ''} ${pd['nom'] ?? ''}'.trim();

            return Row(
              children: [
                Column(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey[300],
                      child: Text(
                        nom.isNotEmpty ? nom[0] : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text('Prof',
                        style: TextStyle(
                            fontSize: 11, color: Colors.black54)),
                    Text(nom,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ── Écran de validation ───────────────────────────────────────────────────────

class ReportValidationScreen extends StatelessWidget {
  final String seanceId;
  final String dateLabel;
  final String duree;
  final String rapport;

  const ReportValidationScreen({
    Key? key,
    required this.seanceId,
    required this.dateLabel,
    required this.duree,
    required this.rapport,
  }) : super(key: key);

  Future<void> _updateStatut(
      BuildContext context, String statut, String message) async {
    try {
      await FirebaseFirestore.instance
          .collection('seances')
          .doc(seanceId)
          .update({'statut': statut});

      if (context.mounted) {
        Navigator.pop(context); // Ferme validation screen
        Navigator.pop(context); // Retourne à la liste
        if (statut == 'validée') {
          SnackBarHelper.showSuccess(context, message: message);
        } else {
          SnackBarHelper.showError(context, message: message);
        }
      }
    } catch (e) {
      if (context.mounted) {
        SnackBarHelper.showError(context, message: 'Erreur : $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(dateLabel,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B46C1))),
                      if (duree.isNotEmpty)
                        Text(duree,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B46C1))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(rapport,
                      style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Colors.black87)),
                ],
              ),
            ),
          ),

          // Boutons Contester / Valider
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2))
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () => _showContestDialog(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: Colors.red, width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Contester',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.red)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => _updateStatut(
                          context, 'validée', 'Rapport validé avec succès'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Valider',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showContestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Contester le rapport'),
        content: const Text(
          'Êtes-vous sûr de vouloir contester ce rapport ? Un membre de l\'équipe vous contactera dans les 24h.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _updateStatut(
                  context, 'contestée', 'Rapport contesté avec succès');
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Contester'),
          ),
        ],
      ),
    );
  }
}

// Modèle conservé pour compatibilité
class CourseReport {
  final String id;
  final String teacherName;
  final String teacherPhoto;
  final String teacherTitle;
  final DateTime date;
  final String duration;
  final String content;
  final String status;

  CourseReport({
    required this.id,
    required this.teacherName,
    required this.teacherPhoto,
    required this.teacherTitle,
    required this.date,
    required this.duration,
    required this.content,
    required this.status,
  });
}