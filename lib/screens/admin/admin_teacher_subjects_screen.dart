// 📍 Emplacement : lib/screens/admin/admin_teacher_subjects_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'admin_subject_detail_screen.dart';

class AdminTeacherSubjectsScreen extends StatelessWidget {
  final Map<String, dynamic> teacher;

  const AdminTeacherSubjectsScreen({
    Key? key,
    required this.teacher,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Récupérer les matières du professeur
    final subjects = _getTeacherSubjects();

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
            // Nom du professeur
            Container(
              width: double.infinity,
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
              child: Column(
                children: [
                  Text(
                    teacher['name'] ?? 'Professeur',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${subjects.length} matière${subjects.length > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: subjects.length,
                itemBuilder: (context, index) {
                  final subject = subjects[index];
                  return _buildSubjectCard(context, subject);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getTeacherSubjects() {
    // Récupérer les matières depuis les données du professeur
    final subjectsData = teacher['subjects'] as List<dynamic>? ?? [];
    
    // Si c'est une liste de strings (comme dans la liste des professeurs)
    if (subjectsData.isNotEmpty && subjectsData[0] is String) {
      return subjectsData.map((subject) {
        return {
          'name': subject as String,
          'cycles': ['1er cycle', '2nd cycle'],
          'isEvaluated': true,
        };
      }).toList();
    }
    
    // Si c'est déjà une liste de maps
    return subjectsData.map((subject) {
      if (subject is Map<String, dynamic>) {
        return subject;
      }
      return {
        'name': subject.toString(),
        'cycles': ['1er cycle', '2nd cycle'],
        'isEvaluated': true,
      };
    }).toList();
  }

  Widget _buildSubjectCard(BuildContext context, Map<String, dynamic> subject) {
    final isEvaluated = subject['isEvaluated'] ?? true;
    final cycles = subject['cycles'] as List<dynamic>? ?? ['1er cycle', '2nd cycle'];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminSubjectDetailScreen(
              subject: subject,
              teacher: teacher,
            ),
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
                      Expanded(
                        child: Text(
                          subject['name'] ?? 'Matière',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isEvaluated
                              ? const Color(0xFFD1FAE5)
                              : const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isEvaluated ? 'Évalué' : 'Non évalué',
                          style: TextStyle(
                            fontSize: 12,
                            color: isEvaluated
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
                    cycles.join('\n'),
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
