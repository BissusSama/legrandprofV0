// 📍 Emplacement : lib/screens/admin/admin_course_detail_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/admin_mock_data.dart';
import 'admin_teacher_profile_screen.dart';
import 'admin_family_profile_screen.dart';

class AdminCourseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> course;
  final Map<String, dynamic> child;
  final Map<String, dynamic> family;

  const AdminCourseDetailScreen({
    Key? key,
    required this.course,
    required this.child,
    required this.family,
  }) : super(key: key);

  @override
  State<AdminCourseDetailScreen> createState() => _AdminCourseDetailScreenState();
}

class _AdminCourseDetailScreenState extends State<AdminCourseDetailScreen> {
  bool _showBottomActions = false;

  @override
  void initState() {
    super.initState();
    // Animation d'apparition du container bas (avec délai 500ms)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _showBottomActions = true;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE8E5F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.child['name'],
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Contenu scrollable
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statut "En cours"
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF38B7FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.course['status'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF38B7FF),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Nom de l'élève
                Text(
                  widget.child['name'],
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Famille (encadré) - Cliquable
                GestureDetector(
                  onTap: () {
                    // Naviguer vers le profil de la famille
                    final family = AdminMockData.families.firstWhere(
                      (f) => f['name'] == widget.family['name'],
                      orElse: () => widget.family,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminFamilyProfileScreen(family: family),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Famille ${widget.family['name']}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: Colors.black,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Niveau et Matière
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${widget.child['grade']}, ',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      TextSpan(
                        text: widget.course['subject'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B4CE6),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 6),
                
                // Localisation
                Text(
                  widget.course['location'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Horaires avec icône
                _buildCompactSchedule(),
                
                const SizedBox(height: 16),
                
                // Professeur avec flèche
                _buildCompactTeacher(context),
                
                const SizedBox(height: 16),
                
                // Crédit restant + Recharger
                _buildCompactCredit(),
                
                const SizedBox(height: 16),
                
                // Tarifs et commissions
                _buildCompactRates(),
                
                const SizedBox(height: 16),
                
                // Informations avec icônes
                _buildCompactInfo(),
                
                const SizedBox(height: 16),
                
                // Profil de l'élève
                _buildCompactStudentProfile(),
                
                const SizedBox(height: 16),
                
                // ID Mission
                _buildCompactMissionId(),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
          
          // Boutons fixes en bas
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildFixedBottomButtons(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSchedule() {
    final schedule = widget.course['schedule'] ?? '';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FD),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.calendar_today, size: 16, color: Color(0xFF38B7FF)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              schedule,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTeacher(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final teacherId = widget.course['teacherId'];
        final teacher = AdminMockData.teachers[teacherId];
        if (teacher != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AdminTeacherProfileScreen(teacher: teacher),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F4FD),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF38B7FF), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(Icons.person, size: 24, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Prof.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF38B7FF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${widget.course['teacherName']} - ${widget.course['teacherAge']} ans',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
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

  Widget _buildCompactCredit() {
    final isLowCredit = widget.course['credit'] == '2 hrs';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLowCredit ? Colors.red : const Color(0xFF38B7FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Crédit restant',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.course['creditRemaining'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  // TODO: Recharger
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Recharger',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B4CE6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactRates() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tarif parent
        Row(
          children: [
            const Icon(Icons.arrow_downward, size: 16, color: Color(0xFF38B7FF)),
            const SizedBox(width: 8),
            Text(
              widget.course['parentRate'] ?? '2000 FCFA/H',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Tarif prof + Modifier
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.arrow_upward, size: 16, color: Color(0xFF6B4CE6)),
                const SizedBox(width: 8),
                Text(
                  widget.course['teacherRate'] ?? '1800 FCFA/H',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                // TODO: Modifier
              },
              child: const Text(
                'Modifier',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B4CE6),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Commissions
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Commissions : ${widget.course['commission']} ${widget.course['commissionAmount']}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoLine(
          Icons.calendar_today,
          'Début souhaité le',
          widget.course['startDate'],
        ),
        const SizedBox(height: 10),
        _buildInfoLine(
          Icons.repeat,
          'Fréquence',
          widget.course['frequency'],
        ),
        const SizedBox(height: 10),
        _buildInfoLine(
          Icons.event_available,
          'Disponibilité de l\'élève',
          widget.course['availability'],
          multiline: true,
        ),
      ],
    );
  }

  Widget _buildInfoLine(IconData icon, String label, String value, {bool multiline = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF6B4CE6)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildCompactStudentProfile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person_outline, size: 16, color: Color(0xFF6B4CE6)),
            const SizedBox(width: 8),
            const Text(
              'Profil de l\'élève',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4CE6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildProfileLine('Dernière note obtenue en ${widget.course['subject']} :', '6/20'),
        _buildProfileLine('Moyenne générale à la dernière évaluation :', '9/20'),
        _buildProfileLine('Motivation face à l\'apprentissage :', 'Démotive et peu impliqué', color: const Color(0xFF6B4CE6)),
        _buildProfileLine('Autonomie dans le travail :', 'Faible'),
        _buildProfileLine('Confiance en soi :', 'Besoin constant d\'être guidé', color: const Color(0xFF6B4CE6)),
        _buildProfileLine('Capacité d\'attention / Concentration :', 'Se dévorise facilement', color: const Color(0xFF6B4CE6)),
        _buildProfileLine('Difficultés particulières à signaler :', 'RAS', color: const Color(0xFFEF4444)),
      ],
    );
  }

  Widget _buildProfileLine(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
          children: [
            TextSpan(text: label),
            TextSpan(
              text: '\n$value',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color ?? Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactMissionId() {
    return Text(
      '#4901284',
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black54,
      ),
    );
  }

  Widget _buildTeacherCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final teacherId = widget.course['teacherId'];
        final teacher = AdminMockData.teachers[teacherId];
        if (teacher != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AdminTeacherProfileScreen(teacher: teacher),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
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
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(
                  Icons.person,
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Professeur',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF38B7FF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.course['teacherName'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF6B4CE6),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditCard() {
    final isLowCredit = widget.course['credit'] == '2 hrs';
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne 1 : Badge crédit restant + Bouton Recharger
          Row(
            children: [
              // Badge crédit restant (cyan ou rouge)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: isLowCredit ? Colors.red : const Color(0xFF38B7FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Crédit restant',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.course['creditRemaining'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Bouton Recharger
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    // TODO: Recharger
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: const Center(
                      child: Text(
                        'Recharger',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B4CE6),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Ligne 2 : Tarifs et commissions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF4EFFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tarif parent (flèche cyan)
                Row(
                  children: [
                    const Icon(
                      Icons.arrow_downward,
                      color: Color(0xFF38B7FF),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.course['parentRate'] ?? '2000 FCFA/H',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Tarif prof (flèche violette) + Modifier
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.arrow_upward,
                          color: Color(0xFF6B4CE6),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          widget.course['teacherRate'] ?? '1800 FCFA/H',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        // TODO: Modifier
                      },
                      child: const Text(
                        'Modifier',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B4CE6),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Badge commissions (vert)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Commissions : 10%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '200 FCFA/H',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          
          // Date de début
          _buildInfoItem(
            icon: Icons.calendar_today,
            label: 'Début souhaité',
            value: widget.course['startDate'],
          ),
          
          const SizedBox(height: 12),
          
          // Fréquence
          _buildInfoItem(
            icon: Icons.repeat,
            label: 'Fréquence',
            value: widget.course['frequency'],
          ),
          
          const SizedBox(height: 12),
          
          // Disponibilités
          _buildInfoItem(
            icon: Icons.event_available,
            label: 'Disponibilité',
            value: widget.course['availability'],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFF38B7FF),
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCourseProgramCard() {
    // Parser le schedule pour extraire les jours et heures
    final schedule = widget.course['schedule'] ?? '';
    final scheduleItems = _parseSchedule(schedule);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF38B7FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF38B7FF),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Horaires de cours',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Liste des horaires
          if (scheduleItems.isNotEmpty)
            ...scheduleItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  if (index > 0) const SizedBox(height: 12),
                  _buildScheduleItem(
                    day: item['day']!,
                    time: item['time']!,
                  ),
                ],
              );
            }).toList()
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFFF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: Color(0xFF38B7FF),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      schedule,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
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

  List<Map<String, String>> _parseSchedule(String schedule) {
    // Parse "Lun. 17h00-18h30 ; Mer. 16h-17h30 ; Sam. 9h00-11h00"
    final items = <Map<String, String>>[];
    final parts = schedule.split(';');
    
    for (var part in parts) {
      part = part.trim();
      if (part.isEmpty) continue;
      
      // Extraire le jour et l'heure
      final match = RegExp(r'([A-Za-zé]+\.?)\s+(.+)').firstMatch(part);
      if (match != null) {
        items.add({
          'day': match.group(1)!.trim(),
          'time': match.group(2)!.trim(),
        });
      }
    }
    
    return items;
  }

  Widget _buildScheduleItem({
    required String day,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4EFFF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF38B7FF).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF38B7FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              day,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                const Icon(
                  Icons.access_time,
                  color: Color(0xFF38B7FF),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentProfileCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profil de l\'élève',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          
          // Dernière note en Mathématiques
          _buildProfileDetailItem(
            label: 'Dernière note obtenue en ${widget.course['subject']}',
            value: '15/20',
            icon: Icons.grade,
            color: const Color(0xFF10B981),
          ),
          
          const SizedBox(height: 12),
          
          // Moyenne générale
          _buildProfileDetailItem(
            label: 'Moyenne générale à la dernière évaluation',
            value: '13,5/20',
            icon: Icons.assessment,
            color: const Color(0xFF38B7FF),
          ),
          
          const SizedBox(height: 12),
          
          // Motivation
          _buildProfileDetailItem(
            label: 'Motivation face à l\'apprentissage',
            value: 'Bonne',
            icon: Icons.emoji_emotions,
            color: const Color(0xFFF59E0B),
          ),
          
          const SizedBox(height: 12),
          
          // Autonomie
          _buildProfileDetailItem(
            label: 'Autonomie dans le travail',
            value: 'Moyenne',
            icon: Icons.person_outline,
            color: const Color(0xFF8B5CF6),
          ),
          
          const SizedBox(height: 12),
          
          // Confiance en soi
          _buildProfileDetailItem(
            label: 'Confiance en soi',
            value: 'À développer',
            icon: Icons.favorite,
            color: const Color(0xFFEC4899),
          ),
          
          const SizedBox(height: 12),
          
          // Capacité d'attention
          _buildProfileDetailItem(
            label: 'Capacité d\'attention / Concentration',
            value: 'Bonne mais peut être améliorée',
            icon: Icons.visibility,
            color: const Color(0xFF06B6D4),
          ),
          
          const SizedBox(height: 12),
          
          // Difficultés particulières
          _buildProfileDetailItem(
            label: 'Difficultés particulières à signaler',
            value: 'Difficulté avec les équations du second degré',
            icon: Icons.warning_amber,
            color: const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetailItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionIdRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF6B4CE6).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF6B4CE6).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.tag,
            color: Color(0xFF6B4CE6),
            size: 20,
          ),
          const SizedBox(width: 12),
          const Text(
            'ID Mission : ',
            style: TextStyle(
              fontSize: 15,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            widget.course['id'] ?? 'N/A',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B4CE6),
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.copy, color: Color(0xFF6B4CE6), size: 20),
            onPressed: () {
              // TODO: Copier l'ID
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFixedBottomButtons(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      opacity: _showBottomActions ? 1 : 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        offset: _showBottomActions ? Offset.zero : const Offset(0, 0.15),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // TODO: Changer de prof
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                          color: Color(0xFF6B46C1),
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Changer de prof',
                        style: TextStyle(
                          color: Color(0xFF6B46C1),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Rapports de cours
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B46C1),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Rapports de cours',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}