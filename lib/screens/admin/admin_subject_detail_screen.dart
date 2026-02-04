// 📍 Emplacement : lib/screens/admin/admin_subject_detail_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class AdminSubjectDetailScreen extends StatelessWidget {
  final Map<String, dynamic> subject;
  final Map<String, dynamic> teacher;

  const AdminSubjectDetailScreen({
    Key? key,
    required this.subject,
    required this.teacher,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cycles = _getCycleEvaluations();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          subject['name'] ?? 'Matière',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: cycles.map((cycle) => _buildCycleCard(context, cycle)).toList(),
      ),
    );
  }

  List<Map<String, dynamic>> _getCycleEvaluations() {
    final cycles = subject['cycles'] as List<dynamic>? ?? ['1er cycle', '2nd cycle'];
    
    // Générer des données d'évaluation pour chaque cycle
    return cycles.asMap().entries.map((entry) {
      int idx = entry.key;
      String cycle = entry.value.toString();
      
      // Simuler différents statuts pour la démo
      if (idx == 0) {
        return {
          'name': cycle,
          'isEvaluated': true,
          'evaluationDate': '12/09/2025',
          'testScore': '17/20',
          'simulationScore': '3/4',
        };
      } else {
        return {
          'name': cycle,
          'isEvaluated': true,
          'evaluationDate': '12/09/2025',
          'testScore': '14/20',
          'simulationScore': '2/4',
        };
      }
    }).toList();
  }

  Widget _buildCycleCard(BuildContext context, Map<String, dynamic> cycle) {
    final isEvaluated = cycle['isEvaluated'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec nom du cycle et badge
          Row(
            children: [
              Text(
                cycle['name'] ?? 'Cycle',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isEvaluated
                      ? const Color(0xFFD1FAE5)
                      : const Color(0xFFFFE4E6),
                  borderRadius: BorderRadius.circular(12),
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
          
          if (isEvaluated) ...[
            const SizedBox(height: 12),
            
            // Date d'évaluation
            Text(
              'Évalué le ${cycle['evaluationDate']}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Score Test
            Row(
              children: [
                const Text(
                  'Score Test : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  cycle['testScore'] ?? '0/20',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B4CE6),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Simulation
            Row(
              children: [
                const Text(
                  'Simulation : ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  cycle['simulationScore'] ?? '0/4',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B4CE6),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
