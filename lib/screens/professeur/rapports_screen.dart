import 'package:flutter/material.dart';
import 'missions_prof_screen.dart';
import 'declarer_cours_screen.dart';

class RapportsScreen extends StatefulWidget {
  final Mission mission;

  const RapportsScreen({Key? key, required this.mission}) : super(key: key);

  @override
  State<RapportsScreen> createState() => _RapportsScreenState();
}

class _RapportsScreenState extends State<RapportsScreen> {
  final List<CourseReport> reports = [
    CourseReport(
      date: 'Sam. 4 oct 2025, 9h00-11h',
      duration: '2hrs',
      content: 'Elle est arrivé avec un gros retard et n\'avait pas fait les exercices. Résultat, elle a laissé la dernière fois en raison des évènements survenus.\n\nElle a pu faire correctement son plac...',
      status: ReportStatus.validated,
      teacher: 'Prof. Daniel YOUKLA',
    ),
    CourseReport(
      date: 'Mer. 1 oct 2025, 16h00-17h30',
      duration: '1h30',
      content: 'Nous avons travaillé sur les opérations de racines carrées. Anaë assimile mieux la notion. Elle ne sait pas encore exploité cela dans les exercices. On lui a laissé quelques exercices pour s\'entraîner.',
      status: ReportStatus.contested,
      teacher: 'Prof. Daniel YOUKLA',
    ),
    CourseReport(
      date: 'Lun. 29 sept 2025',
      duration: 'Conseil pédagogique',
      content: 'Nous avons travaillé sur les opérations de racines carrées. Anaë assimile mieux la notion. Elle ne sait pas encore bien exploité cela dans les exercices pour s\'entraîner.',
      status: null,
      teacher: null,
    ),
    CourseReport(
      date: 'Sam. 27 sept 2025, 9h00-11h00',
      duration: '2hrs',
      content: 'Nous avons travaillé sur les opérations...',
      status: null,
      teacher: null,
    ),
  ];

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
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${widget.mission.studentName}, ${widget.mission.level} - ${widget.mission.subject}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeclarerCoursScreen(mission: widget.mission),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Déclarer un cours',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                return _buildReportCard(reports[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(CourseReport report) {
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
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec date et durée
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  report.date,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (report.duration != 'Conseil pédagogique')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9D8FD),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    report.duration,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B46C1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEDD5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    report.duration,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFEA580C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Contenu
          Text(
            report.content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),

          // Statut et professeur
          if (report.status != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey[200]!),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(report.status!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusText(report.status!),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusTextColor(report.status!),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (report.teacher != null)
                    Text(
                      report.teacher!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(ReportStatus status) {
    switch (status) {
      case ReportStatus.validated:
        return const Color(0xFFD1FAE5);
      case ReportStatus.contested:
        return const Color(0xFFFEE2E2);
    }
  }

  Color _getStatusTextColor(ReportStatus status) {
    switch (status) {
      case ReportStatus.validated:
        return const Color(0xFF059669);
      case ReportStatus.contested:
        return const Color(0xFFDC2626);
    }
  }

  String _getStatusText(ReportStatus status) {
    switch (status) {
      case ReportStatus.validated:
        return 'Validé';
      case ReportStatus.contested:
        return 'Contesté';
    }
  }
}

enum ReportStatus { validated, contested }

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