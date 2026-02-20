import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'missions_prof_screen.dart';
import 'declarer_seance_screen.dart';

class RapportsScreen extends StatefulWidget {
  final Mission mission;

  const RapportsScreen({Key? key, required this.mission}) : super(key: key);

  @override
  State<RapportsScreen> createState() => _RapportsScreenState();
}

class _RapportsScreenState extends State<RapportsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              'Rapports',
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              '${widget.mission.studentName}, ${widget.mission.level} - ${widget.mission.subject}',
              style:
                  TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Bouton déclarer un cours ────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeclarerSeanceScreen(
                        missionId: widget.mission.id,
                        studentName: widget.mission.studentName,
                        subject: widget.mission.subject,
                        level: widget.mission.level,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Déclarer un cours',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Liste des séances depuis Firestore ──────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('seances')
                  .where('missionId', isEqualTo: widget.mission.id)
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF6B46C1)));
                }

                final docs = snap.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Aucun rapport pour cette mission.\nDéclarez votre premier cours !',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data =
                        docs[index].data() as Map<String, dynamic>;
                    return _buildReportCard(data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> data) {
    final ts = data['date'] as Timestamp?;
    final date = ts?.toDate();
    final duree = data['duree'] as String? ?? '';
    final rapport = data['rapport'] as String? ?? '';
    final statut = data['statut'] as String? ?? 'en_attente';

    // Formater la date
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
          '${jours[date.weekday - 1]}. ${date.day} ${mois[date.month - 1]} ${date.year}, ${h}h$m';
    }

    ReportStatus? status;
    if (statut == 'validée') status = ReportStatus.validated;
    if (statut == 'contestée') status = ReportStatus.contested;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête date + durée
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(dateLabel,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              if (duree.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9D8FD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(duree,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B46C1),
                          fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Contenu du rapport
          Text(rapport,
              style: TextStyle(fontSize: 14, color: Colors.grey[700])),

          // Statut (si validé ou contesté par la famille)
          if (status != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                  border: Border(
                      top: BorderSide(color: Colors.grey[200]!))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(_getStatusText(status),
                        style: TextStyle(
                            fontSize: 12,
                            color: _getStatusTextColor(status),
                            fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    'Prof. ${widget.mission.studentName}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(ReportStatus? s) {
    if (s == ReportStatus.validated) return const Color(0xFFD1FAE5);
    if (s == ReportStatus.contested) return const Color(0xFFFEE2E2);
    return const Color(0xFFFEF3C7);
  }

  Color _getStatusTextColor(ReportStatus? s) {
    if (s == ReportStatus.validated) return const Color(0xFF059669);
    if (s == ReportStatus.contested) return const Color(0xFFDC2626);
    return const Color(0xFFD97706);
  }

  String _getStatusText(ReportStatus? s) {
    if (s == ReportStatus.validated) return 'Validé';
    if (s == ReportStatus.contested) return 'Contesté';
    return 'En attente';
  }
}

enum ReportStatus { validated, contested }

// Modèle conservé pour compatibilité
class CourseReport {
  final String date;
  final String duration;
  final String content;
  final ReportStatus? status;
  final String? teacher;

  CourseReport({
    required this.date,
    required this.duration,
    required this.content,
    this.status,
    this.teacher,
  });
}