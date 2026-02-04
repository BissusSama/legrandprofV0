// 📍 Emplacement : lib/screens/admin/admin_teacher_id_card_detail_screen.dart
// Page de détail pour afficher la pièce d'identité du professeur

import 'package:flutter/material.dart';

class AdminTeacherIdCardDetailScreen extends StatelessWidget {
  final Map<String, dynamic> teacher;

  const AdminTeacherIdCardDetailScreen({
    Key? key,
    required this.teacher,
  }) : super(key: key);

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '13/05/2022';
    return dateStr;
  }

  @override
  Widget build(BuildContext context) {
    final idCard = teacher['idCard'] ?? '12353214 - CE06 - 13/05/2022';
    final parts = idCard.split(' - ');
    final numero = parts.isNotEmpty ? parts[0] : '12353214';
    final lieu = parts.length > 1 ? parts[1] : 'CE06';
    final dateDelivrance = parts.length > 2 ? parts[2] : '13/05/2022';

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
          'Pièce d\'identité',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildField('Type de pièce d\'identité', teacher['idType'] ?? 'CNI'),
            const SizedBox(height: 20),
            _buildField('Numéro de pièce d\'identité', numero),
            const SizedBox(height: 20),
            _buildField('Lieu de délivrance', lieu),
            const SizedBox(height: 20),
            _buildField('Date de délivrance', dateDelivrance),
            const SizedBox(height: 20),
            _buildField('Date d\'expiration', teacher['idExpiration'] ?? '13/05/2032'),
            const SizedBox(height: 20),
            const Text(
              'Scan de la pièce d\'identité',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: const Color(0xFF6B46C1)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.badge_outlined, size: 60, color: Color(0xFF6B46C1)),
                  const SizedBox(height: 12),
                  const Text(
                    'CNI_Daniel_TOUKEA.jpg',
                    style: TextStyle(
                      color: Color(0xFF6B46C1),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scanné le 12/05/2024',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
