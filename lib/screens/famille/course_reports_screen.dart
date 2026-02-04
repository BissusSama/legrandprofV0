import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';

// Modèle de rapport
class CourseReport {
  final String id;
  final String teacherName;
  final String teacherPhoto;
  final String teacherTitle;
  final DateTime date;
  final String duration;
  final String content;
  final String status; // 'pending', 'validated', 'contested'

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

class CourseReportsScreen extends StatefulWidget {
  final String studentName;
  final String studentClass;
  final String subject;

  const CourseReportsScreen({
    Key? key,
    required this.studentName,
    required this.studentClass,
    required this.subject,
  }) : super(key: key);

  @override
  State<CourseReportsScreen> createState() => _CourseReportsScreenState();
}

class _CourseReportsScreenState extends State<CourseReportsScreen> {
  // Teachers involved
  final List<Map<String, String>> teachers = [
    {
      'name': 'Daniel',
      'title': 'Prof',
      'age': '30 ans',
      'photo': '',
    },
    {
      'name': 'Celine Belinga',
      'title': 'Cours Pédagogique',
      'age': '',
      'photo': '',
    },
  ];

  // Reports list
  final List<CourseReport> reports = [
    CourseReport(
      id: '1',
      teacherName: 'Daniel TOUKEA',
      teacherPhoto: '',
      teacherTitle: 'Prof',
      date: DateTime(2025, 10, 4, 9, 0),
      duration: '2hrs',
      content:
          'Elle est arrivée avec un gros retard et n\'avait pas fait les exercices alors que je lui ai laissé la dernière fois en raison des évènements familiaux.\n\nElle a pu faire correctement sur place les exercices de la leçon. Ensuite nous avons travaillé sur les opérations de racines carrées.',
      status: 'pending',
    ),
    CourseReport(
      id: '2',
      teacherName: 'Daniel TOUKEA',
      teacherPhoto: '',
      teacherTitle: 'Prof',
      date: DateTime(2025, 10, 1, 10, 0),
      duration: '1h30',
      content:
          'Nous avons travaillé sur les opérations de racines carrées et la notion d\'équation. Anaë assimile mieux la notion. Je lui ai laissé quelques exercices pour s\'entrainer.',
      status: 'pending',
    ),
    CourseReport(
      id: '3',
      teacherName: 'Daniel TOUKEA',
      teacherPhoto: '',
      teacherTitle: 'Prof',
      date: DateTime(2025, 9, 29, 10, 0),
      duration: '',
      content:
          'Nous avons travaillé sur les opérations de racines carrées et la notion d\'équation. Anaë assimile mieux la notion. Elle ne sait pas encore bien exploiter cela dans les exercices. Je lui ai laissé quelques exercices pour s\'entraîner un peu.',
      status: 'validated',
    ),
    CourseReport(
      id: '4',
      teacherName: 'Daniel TOUKEA',
      teacherPhoto: '',
      teacherTitle: 'Prof',
      date: DateTime(2025, 9, 27, 9, 0),
      duration: '2hrs',
      content:
          'Nous avons travaillé sur les opérations de racines carrées.',
      status: 'contested',
    ),
  ];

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
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student info
            Text(
              '${widget.studentName}, ${widget.studentClass} - ${widget.subject}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),

            // Teachers
            Row(
              children: teachers.map((teacher) {
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey[300],
                        child: Text(
                          teacher['name']![0],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        teacher['title']!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        teacher['name']!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (teacher['age']!.isNotEmpty)
                        Text(
                          teacher['age']!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Reports list
            ...reports.map((report) => _buildReportCard(report)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(CourseReport report) {
    Color statusColor = Colors.orange;
    String statusText = 'En attente';

    if (report.status == 'validated') {
      statusColor = Colors.green;
      statusText = 'Validé';
    } else if (report.status == 'contested') {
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
          // Date and duration
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(report.date),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B46C1),
                ),
              ),
              if (report.duration.isNotEmpty)
                Text(
                  report.duration,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B46C1),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Content
          Text(
            report.content,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          // Status or action buttons
          if (report.status == 'pending')
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportValidationScreen(
                      report: report,
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Prof: ${report.teacherName}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final months = [
      'jan',
      'fév',
      'mar',
      'avr',
      'mai',
      'jun',
      'jul',
      'aoû',
      'sep',
      'oct',
      'nov',
      'déc'
    ];

    final dayName = days[date.weekday - 1];
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$dayName. $day $month $year, $hour:$minute';
  }
}

// Écran de validation d'un rapport
class ReportValidationScreen extends StatelessWidget {
  final CourseReport report;

  const ReportValidationScreen({
    Key? key,
    required this.report,
  }) : super(key: key);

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
                  // Date and duration
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDate(report.date),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B46C1),
                        ),
                      ),
                      if (report.duration.isNotEmpty)
                        Text(
                          report.duration,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B46C1),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Content
                  Text(
                    report.content,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Additional parts (if content has multiple paragraphs)
                  if (report.content.contains('\n\n'))
                    ...report.content.split('\n\n').skip(1).map((paragraph) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          paragraph,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),

                  const SizedBox(height: 20),

                  // Note about math exercises
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: const Text(
                      'Je lui ai laissé quelques exercices pour s\'entraîner.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Action buttons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () {
                        _showContestDialog(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Contester',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        _showValidationSuccess(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Valider',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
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
      builder: (context) => AlertDialog(
        title: const Text('Contester le rapport'),
        content: const Text(
          'Êtes-vous sûr de vouloir contester ce rapport de cours ? Un membre de l\'équipe vous contactera dans les 24h.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              SnackBarHelper.showError(
            context,
            message: 'Rapport contesté avec succès',
          );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Contester'),
          ),
        ],
      ),
    );
  }

  void _showValidationSuccess(BuildContext context) {
    Navigator.pop(context);
    SnackBarHelper.showSuccess(
            context,
            message: 'Rapport validé avec succès',
          );
  }

  String _formatDate(DateTime date) {
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final months = [
      'jan',
      'fév',
      'mar',
      'avr',
      'mai',
      'jun',
      'jul',
      'aoû',
      'sep',
      'oct',
      'nov',
      'déc'
    ];

    final dayName = days[date.weekday - 1];
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$dayName. $day $month $year, $hour:$minute-${hour}h';
  }
}