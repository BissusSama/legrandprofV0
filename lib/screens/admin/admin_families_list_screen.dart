// 📍 Emplacement : lib/screens/admin/admin_families_list_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/admin_mock_data.dart';
import '../../widgets/city_selection_bottom_sheet.dart';
import 'admin_family_profile_screen.dart';

class AdminFamiliesListScreen extends StatefulWidget {
  const AdminFamiliesListScreen({Key? key}) : super(key: key);

  @override
  State<AdminFamiliesListScreen> createState() =>
      _AdminFamiliesListScreenState();
}

class _AdminFamiliesListScreenState extends State<AdminFamiliesListScreen> {
  String? _filterCity;
  bool _filterOngoingMissions = false;
  List<Map<String, dynamic>> _filteredFamilies = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _applyFilters();
    _searchController.addListener(() {
      _searchQuery = _searchController.text.toLowerCase();
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      _filteredFamilies = AdminMockData.families.where((family) {
        // Filtre par recherche
        if (_searchQuery.isNotEmpty) {
          final name = family['name'].toString().toLowerCase();
          final parentName = family['parentName'].toString().toLowerCase();
          if (!name.contains(_searchQuery) && !parentName.contains(_searchQuery)) {
            return false;
          }
        }
        // Filtre par ville
        if (_filterCity != null && family['city'] != _filterCity) {
          return false;
        }
        // Filtre par missions en cours
        if (_filterOngoingMissions && family['missions'] == 0) {
          return false;
        }
        return true;
      }).toList();
    });
  }

  void _toggleCityFilter(String city) {
    setState(() {
      if (_filterCity == city) {
        _filterCity = null;
      } else {
        _filterCity = city;
      }
      _applyFilters();
    });
  }

  void _toggleMissionFilter() {
    setState(() {
      _filterOngoingMissions = !_filterOngoingMissions;
      _applyFilters();
    });
  }

  void _clearFilters() {
    setState(() {
      _filterCity = null;
      _filterOngoingMissions = false;
      _applyFilters();
    });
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
            
            // Filtres
            _buildFilters(),
            
            // Nombre de familles
            _buildFamilyCount(),
            
            // Liste des familles
            Expanded(
              child: _buildFamilyList(),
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
                'Familles',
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
          
          // Filtre Ville
          GestureDetector(
            onTap: () async {
              if (_filterCity == null) {
                final city = await CitySelectionBottomSheet.show(
                  context,
                  selectedCity: _filterCity,
                );
                if (city != null) {
                  _toggleCityFilter(city);
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _filterCity != null ? AppColors.primaryPurple : Colors.white,
                border: Border.all(
                  color: _filterCity != null ? AppColors.primaryPurple : AppColors.greyMedium,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_filterCity != null) ...[
                    GestureDetector(
                      onTap: () {
                        _toggleCityFilter(_filterCity!);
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
                    _filterCity ?? 'Ville',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _filterCity != null ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Champ de recherche
          Expanded(
            child: Container(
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
                    size:20,
                    color: AppColors.textLight,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
        ],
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

  Widget _buildFamilyCount() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      alignment: Alignment.centerLeft,
      child: Text(
        '${_filteredFamilies.length} familles',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildFamilyList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _filteredFamilies.length,
      itemBuilder: (context, index) {
        final family = _filteredFamilies[index];
        return _buildFamilyItem(family);
      },
    );
  }

  Widget _buildFamilyItem(Map<String, dynamic> family) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminFamilyProfileScreen(family: family),
          ),
        );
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
                    family['name'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    family['parentName'],
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            if (family['missions'] > 0)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primaryPurple,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${family['missions']}',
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