// 📍 Emplacement : lib/screens/admin/admin_professors_list_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../widgets/city_selection_bottom_sheet.dart';
import '../../widgets/subject_selection_bottom_sheet.dart';
import '../../models/admin_mock_data.dart';
import 'admin_teacher_profile_screen.dart';

class AdminProfessorsListScreen extends StatefulWidget {
  const AdminProfessorsListScreen({Key? key}) : super(key: key);

  @override
  State<AdminProfessorsListScreen> createState() =>
      _AdminProfessorsListScreenState();
}

class _AdminProfessorsListScreenState extends State<AdminProfessorsListScreen> {
  String? _selectedCity;
  bool _filterOngoingMissions = false;
  String? _selectedSubject;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Mock data pour les professeurs
  final List<Map<String, dynamic>> _professors = [
    {
      'id': '1',
      'name': 'Daniel TOUKEA DJOU',
      'subjects': ['Aide aux devoirs', 'Mathématiques', 'Physiques'],
      'badge': 3,
    },
    {
      'id': '2',
      'name': 'Carmen Godwin KANMEGNE GOU',
      'subjects': ['Français', 'Anglais', 'Philosophie'],
      'badge': 1,
    },
    {
      'id': '3',
      'name': 'Elysée Gabriel DJELE',
      'subjects': ['Aide aux devoirs', 'Histoire Géo', 'Anglais'],
      'badge': null,
    },
    {
      'id': '4',
      'name': 'Joseph FOMEKONG',
      'subjects': ['Aide aux devoirs', 'Mathématiques', 'Physiques', 'Chimie'],
      'badge': null,
    },
  ];

  List<Map<String, dynamic>> get _filteredProfessors {
    return _professors.where((prof) {
      // Filtre par recherche
      if (_searchQuery.isNotEmpty) {
        if (!prof['name']
            .toString()
            .toLowerCase()
            .contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }
      
      // Filtre par ville
      if (_selectedCity != null) {
        // Filtrer par ville si nécessaire (à implémenter avec les données)
      }
      
      // Filtre par matière
      if (_selectedSubject != null) {
        final subjects = prof['subjects'] as List<String>;
        if (!subjects.contains(_selectedSubject)) {
          return false;
        }
      }
      
      // Filtre par missions en cours
      if (_filterOngoingMissions && (prof['badge'] == null || prof['badge'] == 0)) {
        return false;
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
      backgroundColor: AppColors.background,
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
              child: _buildProfessorsList(),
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
              size: 20,
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Professeurs',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 40), // Pour équilibrer le layout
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
            // Filtre Mission
            _buildFilterChip(
              label: 'Mission',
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
            
            // Champ de recherche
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
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        '${_filteredProfessors.length} professeurs',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildProfessorsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _filteredProfessors.length,
      itemBuilder: (context, index) {
        final professor = _filteredProfessors[index];
        return _buildProfessorCard(professor);
      },
    );
  }

  Widget _buildProfessorCard(Map<String, dynamic> professor) {
    final teacher = AdminMockData.teachers[professor['id']];
    
    return GestureDetector(
      onTap: () {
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
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    professor['name'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (professor['subjects'] as List<String>)
                        .map((subject) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                border: Border.all(
                                  color: AppColors.primaryPurple,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                subject,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryPurple,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            if (professor['badge'] != null)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primaryPurple,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${professor['badge']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

