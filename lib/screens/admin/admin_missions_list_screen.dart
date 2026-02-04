// 📍 Emplacement : lib/screens/admin/admin_missions_list_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../widgets/city_selection_bottom_sheet.dart';
import '../../widgets/subject_selection_bottom_sheet.dart';
import '../../widgets/period_selection_bottom_sheet.dart';
import 'admin_course_detail_screen.dart';

class AdminMissionsListScreen extends StatefulWidget {
  const AdminMissionsListScreen({Key? key}) : super(key: key);

  @override
  State<AdminMissionsListScreen> createState() =>
      _AdminMissionsListScreenState();
}

class _AdminMissionsListScreenState extends State<AdminMissionsListScreen> {
  bool _filterOngoingMissions = false;
  String? _selectedCity;
  String? _selectedSubject;
  String? _selectedPeriod;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Mock data pour les missions
  final List<Map<String, dynamic>> _missions = [
    {
      'id': '46VH264',
      'studentName': 'Anaë',
      'grade': '3ème',
      'familyName': 'TEDONFACK',
      'subjects': 'Mathématiques',
      'teacherName': 'Daniel TOUKEA DJOU',
      'status': 'En cours',
      'statusColor': Color(0xFF3B82F6), // Light blue
      'credit': '12,5 hrs',
      'creditColor': Color(0xFF3B82F6), // Blue
    },
    {
      'id': '46VH264',
      'studentName': 'Chloé',
      'grade': '4ème',
      'familyName': 'TEDONFACK',
      'subjects': 'Mathématiques, PCT',
      'teacherName': 'Daniel TOUKEA DJOU',
      'status': 'Traitement',
      'statusColor': AppColors.primaryPurple,
      'credit': '23 hrs',
      'creditColor': Color(0xFF3B82F6), // Blue
    },
    {
      'id': '42473Y4',
      'studentName': 'Michelle',
      'grade': 'Terminale C',
      'familyName': 'NOUMENI',
      'subjects': 'Français, Anglais',
      'teacherName': 'Carmen KANMEGNE',
      'status': 'En cours',
      'statusColor': Color(0xFF3B82F6), // Light blue
      'credit': '2 hrs',
      'creditColor': AppColors.error, // Red
    },
    {
      'id': '46VH264',
      'studentName': 'Anaë',
      'grade': '3ème',
      'familyName': 'TEDONFACK',
      'subjects': 'Mathématiques',
      'teacherName': 'Daniel TOUKEA DJOU',
      'status': 'Terminé',
      'statusColor': AppColors.error,
      'credit': null, // No credit for completed
      'creditColor': null,
    },
    {
      'id': '46VH264',
      'studentName': 'Chloé',
      'grade': '4ème',
      'familyName': 'TEDONFACK',
      'subjects': 'Mathématiques, PCT',
      'teacherName': 'Daniel TOUKEA DJOU',
      'status': 'En cours',
      'statusColor': Color(0xFF3B82F6), // Light blue
      'credit': '23 hrs',
      'creditColor': Color(0xFF3B82F6), // Blue
    },
  ];

  List<Map<String, dynamic>> get _filteredMissions {
    return _missions.where((mission) {
      // Filtre par recherche
      if (_searchQuery.isNotEmpty) {
        if (!mission['studentName']
                .toString()
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) &&
            !mission['familyName']
                .toString()
                .toLowerCase()
                .contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }
      
      // Filtre par missions en cours uniquement
      if (_filterOngoingMissions && mission['status'] != 'En cours') {
        return false;
      }
      
      // Filtre par ville
      if (_selectedCity != null) {
        // TODO: Implémenter le filtrage par ville avec les données réelles
      }
      
      // Filtre par matière
      if (_selectedSubject != null) {
        if (!mission['subjects'].toString().contains(_selectedSubject!)) {
          return false;
        }
      }
      
      // Filtre par période (début de mission)
      if (_selectedPeriod != null) {
        // TODO: Implémenter le filtrage réel selon la période
      }
      
      return true;
    }).toList();
  }

  void _toggleMissionFilter() {
    setState(() {
      _filterOngoingMissions = !_filterOngoingMissions;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFF),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Filters
            _buildFilters(),
            
            // Count
            _buildCount(),
            
            // List
            Expanded(
              child: _buildMissionsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.transparent,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back,
              color: AppColors.textDark,
              size: 24,
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Missions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 24), // Balance
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      color: Colors.transparent,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Filtre En cours
            _buildFilterChip(
              label: 'En cours',
              isActive: _filterOngoingMissions,
              onTap: _toggleMissionFilter,
              showClose: _filterOngoingMissions,
            ),
            const SizedBox(width: 12),
            
            // Filtre Matière
            GestureDetector(
              onTap: () async {
                if (_selectedSubject == null) {
                  final subject = await SubjectSelectionBottomSheet.show(
                    context,
                    selectedSubject: _selectedSubject,
                  );
                  if (subject != null) {
                    setState(() {
                      _selectedSubject = subject;
                    });
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedSubject != null ? AppColors.primaryPurple : Colors.white,
                  border: Border.all(
                    color: _selectedSubject != null ? AppColors.primaryPurple : AppColors.greyMedium,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_selectedSubject != null) ...[
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSubject = null;
                          });
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      _selectedSubject ?? 'Matière',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _selectedSubject != null ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Filtre Ville
            GestureDetector(
              onTap: () async {
                if (_selectedCity == null) {
                  final city = await CitySelectionBottomSheet.show(
                    context,
                    selectedCity: _selectedCity,
                  );
                  if (city != null) {
                    setState(() {
                      _selectedCity = city;
                    });
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedCity != null ? AppColors.primaryPurple : Colors.white,
                  border: Border.all(
                    color: _selectedCity != null ? AppColors.primaryPurple : AppColors.greyMedium,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_selectedCity != null) ...[
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCity = null;
                          });
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      _selectedCity ?? 'Ville',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _selectedCity != null ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Filtre Période
            GestureDetector(
              onTap: () async {
                final period = await PeriodSelectionBottomSheet.show(
                  context,
                  selectedPeriod: _selectedPeriod,
                );
                if (period != null) {
                  setState(() {
                    _selectedPeriod = period;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedPeriod != null ? AppColors.primaryPurple : Colors.white,
                  border: Border.all(
                    color: _selectedPeriod != null ? AppColors.primaryPurple : AppColors.greyMedium,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_selectedPeriod != null) ...[
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPeriod = null;
                          });
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      _selectedPeriod ?? 'Période',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _selectedPeriod != null ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Search field
            Container(
              width: 200,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.greyMedium),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Rechercher',
                  hintStyle: TextStyle(
                    fontSize: 16,
                    color: AppColors.textLight,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: AppColors.textLight,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textDark,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    bool showClose = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryPurple : Colors.white,
          border: Border.all(
            color: isActive ? AppColors.primaryPurple : AppColors.greyMedium,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showClose) ...[
              const Icon(
                Icons.close,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isActive ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildCount() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      alignment: Alignment.centerLeft,
      child: Text(
        '${_filteredMissions.length} missions',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildMissionsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _filteredMissions.length,
      itemBuilder: (context, index) {
        final mission = _filteredMissions[index];
        return _buildMissionCard(mission);
      },
    );
  }

  Widget _buildMissionCard(Map<String, dynamic> mission) {
    final isLowCredit = mission['credit'] == '2 hrs';
    final showCredit = mission['status'] != 'Terminé';
    
    return GestureDetector(
      onTap: () {
        // Créer les structures de données pour AdminCourseDetailScreen
        final course = {
          'id': mission['id'],
          'subject': mission['subjects'],
          'status': mission['status'],
          'statusColor': mission['statusColor'],
          'credit': mission['credit'],
          'creditRemaining': mission['credit'] ?? '0 hrs',
          'teacherName': mission['teacherName'],
          'teacherId': 'teacher1', // TODO: Récupérer l'ID réel
          'teacherAge': '28',
          'parentRate': '2000 FCFA/H',
          'teacherRate': '1800 FCFA/H',
          'commission': '10%',
          'commissionAmount': '200 FCFA/H',
          'location': 'Yaoundé',
          'schedule': 'Lun. 17h00-18h30 ; Mer. 16h-17h30',
          'startDate': '15 octobre 2025',
          'frequency': '2 fois par semaine',
          'availability': 'Lundi, Mercredi, Samedi',
        };
        
        final child = {
          'name': mission['studentName'],
          'grade': mission['grade'],
        };
        
        final family = {
          'name': mission['familyName'],
        };
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminCourseDetailScreen(
              course: course,
              child: child,
              family: family,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne 1 : Nom élève, niveau + statut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: mission['studentName'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: ', ${mission['grade']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Badge statut
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: mission['statusColor'] as Color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      mission['status'],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: mission['statusColor'] as Color,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 2),
            
            // Ligne 2 : Famille
            Text(
              'Famille ${mission['familyName']}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
                fontStyle: FontStyle.italic,
              ),
            ),
            
            const SizedBox(height: 4),
            
            // Ligne 3 : Matière(s) en violet
            Text(
              mission['subjects'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4CE6),
              ),
            ),
            
            const SizedBox(height: 2),
            
            // Ligne 4 : Flèche + Nom professeur
            Row(
              children: [
                const Icon(
                  Icons.subdirectory_arrow_right,
                  color: Color(0xFF38B7FF),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mission['teacherName'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 4),
            
            // Ligne 5 : ID mission + Badge crédit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${mission['id']}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[500],
                  ),
                ),
                if (showCredit && mission['credit'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isLowCredit 
                          ? const Color(0xFFEF4444) 
                          : const Color(0xFF38B7FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Crédit : ${mission['credit']}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                if (!showCredit)
                  Text(
                    '#${mission['id']}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[400],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

