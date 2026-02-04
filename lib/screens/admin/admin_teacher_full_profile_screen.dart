// 📍 Emplacement : lib/screens/admin/admin_teacher_full_profile_screen.dart

import 'package:flutter/material.dart';
import 'admin_teacher_info_detail_screen.dart';
import 'admin_teacher_diploma_detail_screen.dart';
import 'admin_teacher_phone_detail_screen.dart';
import 'admin_teacher_address_detail_screen.dart';
import 'admin_teacher_id_card_detail_screen.dart';
import 'admin_teacher_subjects_screen.dart';

class AdminTeacherFullProfileScreen extends StatelessWidget {
  final Map<String, dynamic> teacher;

  const AdminTeacherFullProfileScreen({
    Key? key,
    required this.teacher,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          'Profil professeur',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        children: [
          _fieldCard(
            context,
            label: 'Prénom',
            value: teacher['firstName'] ?? 'Daniel',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherInfoDetailScreen(
                    label: 'Prénom',
                    value: teacher['firstName'] ?? 'Daniel',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Nom',
            value: teacher['lastName'] ?? 'TOUKEA DJOU',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherInfoDetailScreen(
                    label: 'Nom',
                    value: teacher['lastName'] ?? 'TOUKEA DJOU',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Matières enseignées',
            value: 'Voir détails',
            valueStyle: const TextStyle(
              color: Color(0xFF6B4CE6),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherSubjectsScreen(teacher: teacher),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Diplômes / Niveau',
            value: teacher['diploma'] ?? 'Licence Physiques',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherDiplomaDetailScreen(
                    teacher: teacher,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Téléphone',
            value: teacher['phone'] ?? '+237 677212541',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherPhoneDetailScreen(
                    teacher: teacher,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Adresse',
            value: teacher['address'] ?? 'Biyem-assi, Yaoundé',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherAddressDetailScreen(
                    teacher: teacher,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Pièce d\'identité',
            value: teacher['idCard'] ?? '12353214 - CE06 - 13/05/2022',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherIdCardDetailScreen(
                    teacher: teacher,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Adresse mail',
            value: teacher['email'] ?? 'dtoukeadjou@gmail.com',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherInfoDetailScreen(
                    label: 'Adresse mail',
                    value: teacher['email'] ?? 'dtoukeadjou@gmail.com',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Date d\'inscription',
            value: teacher['joinDate'] ?? 'Depuis le 12 mai 2024',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherInfoDetailScreen(
                    label: 'Date d\'inscription',
                    value: teacher['joinDate'] ?? 'Depuis le 12 mai 2024',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Ville',
            value: teacher['city'] ?? 'Yaoundé',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminTeacherInfoDetailScreen(
                    label: 'Ville',
                    value: teacher['city'] ?? 'Yaoundé',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _fieldCard(
    BuildContext context, {
    required String label,
    required String value,
    TextStyle? valueStyle,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 75,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: valueStyle ??
                            const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
