// 📍 Emplacement : lib/screens/admin/admin_subjects_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'admin_subject_detail_screen.dart';

class AdminSubjectsScreen extends StatelessWidget {
  final Map<String, dynamic> teacher;

  const AdminSubjectsScreen({
    Key? key,
    required this.teacher,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final subjects = teacher['subjects'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            
            // Liste des matières
            Expanded(
              child: _buildSubjectsList(context, subjects),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppColors.textDark,
                size: 20,
              ),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Matières enseignées',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildSubjectsList(BuildContext context, List<dynamic> subjects) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        return _buildSubjectItem(context, subject);
      },
    );
  }

  Widget _buildSubjectItem(BuildContext context, Map<String, dynamic> subject) {
    return GestureDetector(
      onTap: () {
        if (subject['evaluated']) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AdminSubjectDetailScreen(
                subject: subject,
                teacher: teacher,
              ),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          subject['name'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: subject['evaluated']
                              ? const Color(0xFFD1FAE5)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          subject['evaluated'] ? 'Évalué' : 'Non évalué',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: subject['evaluated']
                                ? const Color(0xFF059669)
                                : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subject['level'],
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (subject['evaluated']) ...[
              const SizedBox(width: 12),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.greyMedium,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}