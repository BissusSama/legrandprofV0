// 📍 Emplacement : lib/screens/admin/admin_professors_list_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../widgets/city_selection_bottom_sheet.dart';
import '../../widgets/subject_selection_bottom_sheet.dart';
import 'admin_teacher_profile_screen.dart';

class AdminProfessorsListScreen extends StatefulWidget {
  const AdminProfessorsListScreen({Key? key}) : super(key: key);

  @override
  State<AdminProfessorsListScreen> createState() =>
      _AdminProfessorsListScreenState();
}

class _AdminProfessorsListScreenState
    extends State<AdminProfessorsListScreen> {
  String? _selectedCity;
  bool _filterOngoingMissions = false;
  String? _selectedSubject;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Query Firestore de base pour les professeurs
  Query<Map<String, dynamic>> _buildQuery() {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'professeur');

    if (_selectedCity != null) {
      query = query.where('ville', isEqualTo: _selectedCity);
    }

    return query;
  }

  /// Filtres locaux (recherche, matière, missions) appliqués après lecture
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _applyLocalFilters(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return docs.where((doc) {
      final data = doc.data();
      final nom = (data['nom'] ?? '').toString().toLowerCase();
      final prenom = (data['prenom'] ?? '').toString().toLowerCase();

      // Filtre recherche
      if (_searchQuery.isNotEmpty) {
        if (!nom.contains(_searchQuery) && !prenom.contains(_searchQuery)) {
          return false;
        }
      }

      // Filtre matière
      if (_selectedSubject != null) {
        final matieres = (data['matieres'] ?? data['subjects'] ?? []) as List<dynamic>;
        if (!matieres.any((m) =>
            m.toString().toLowerCase() == _selectedSubject!.toLowerCase())) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilters(),
            Expanded(child: _buildProfessorsList()),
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
            child: const Icon(Icons.arrow_back, color: AppColors.textDark, size: 20),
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
          const SizedBox(width: 40),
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
              onTap: () => setState(() => _filterOngoingMissions = !_filterOngoingMissions),
              showClose: _filterOngoingMissions,
            ),
            const SizedBox(width: 12),

            // Filtre Matière
            GestureDetector(
              onTap: () async {
                if (_selectedSubject != null) {
                  setState(() => _selectedSubject = null);
                  return;
                }
                final subject = await SubjectSelectionBottomSheet.show(
                  context,
                  selectedSubject: _selectedSubject,
                );
                if (subject != null) setState(() => _selectedSubject = subject);
              },
              child: _buildDropdownChip(
                label: _selectedSubject ?? 'Matière',
                isActive: _selectedSubject != null,
              ),
            ),
            const SizedBox(width: 12),

            // Filtre Ville
            GestureDetector(
              onTap: () async {
                if (_selectedCity != null) {
                  setState(() => _selectedCity = null);
                  return;
                }
                final city = await CitySelectionBottomSheet.show(
                  context,
                  selectedCity: _selectedCity,
                );
                if (city != null) setState(() => _selectedCity = city);
              },
              child: _buildDropdownChip(
                label: _selectedCity ?? 'Ville',
                isActive: _selectedCity != null,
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
                  hintStyle: TextStyle(fontSize: 16, color: AppColors.textLight),
                  prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textLight),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                style: const TextStyle(fontSize: 16, color: AppColors.textDark),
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
              const Icon(Icons.close, size: 16, color: Colors.white),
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

  Widget _buildDropdownChip({required String label, required bool isActive}) {
    return Container(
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
          if (isActive) ...[
            const Icon(Icons.close, size: 16, color: Colors.white),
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
    );
  }

  Widget _buildProfessorsList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _buildQuery().snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Erreur: ${snap.error}'));
        }

        var docs = snap.data?.docs ?? [];
        docs = _applyLocalFilters(docs);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compteur
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                '${docs.length} professeur${docs.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
            Expanded(
              child: docs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.school, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucun professeur trouvé',
                            style: TextStyle(color: AppColors.textLight),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        return _ProfessorCard(
                          doc: docs[index],
                          filterOngoingMissions: _filterOngoingMissions,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ==================== CARTE PROFESSEUR ====================
class _ProfessorCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool filterOngoingMissions;

  const _ProfessorCard({
    Key? key,
    required this.doc,
    required this.filterOngoingMissions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final uid = doc.id;
    final nom = (data['nom'] ?? '').toString().toUpperCase();
    final prenom = data['prenom'] ?? '';
    final displayName = '$prenom $nom'.trim();

    // Récupération des matières — champ 'matieres' (liste) ou 'subjects'
    final matieresRaw = (data['matieres'] ?? data['subjects'] ?? []) as List<dynamic>;
    final matieres = matieresRaw.map((m) => m.toString()).toList();

    return FutureBuilder<int>(
      future: _countMissionsActives(uid),
      builder: (context, snap) {
        final nbMissions = snap.data ?? 0;

        // Filtre missions actives côté client
        if (filterOngoingMissions && nbMissions == 0) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminTeacherProfileScreen(
                  teacher: _toTeacherMap(data, uid, nbMissions, matieres),
                ),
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
                      // Nom du professeur
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Tags matières
                      matieres.isEmpty
                          ? const Text(
                              'Matières non renseignées',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textLight,
                              ),
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: matieres
                                  .take(4) // max 4 tags affichés
                                  .map((subject) => _SubjectChip(label: subject))
                                  .toList()
                                ..addAll(
                                  matieres.length > 4
                                      ? [_SubjectChip(label: '+${matieres.length - 4}')]
                                      : [],
                                ),
                            ),
                    ],
                  ),
                ),

                // Badge missions actives
                if (nbMissions > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPurple,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$nbMissions',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<int> _countMissionsActives(String professeurId) async {
    // On cherche dans 'users' uid OU dans un champ professeurId dans missions
    final snap = await FirebaseFirestore.instance
        .collection('missions')
        .where('professeurId', isEqualTo: professeurId)
        .where('statut', isEqualTo: 'en_cours')
        .get();
    return snap.docs.length;
  }

  /// Convertit le document Firestore en map compatible avec AdminTeacherProfileScreen
  Map<String, dynamic> _toTeacherMap(
    Map<String, dynamic> data,
    String uid,
    int nbMissions,
    List<String> matieres,
  ) {
    return {
      'id': uid,
      'uid': uid,
      'name': '${data['prenom'] ?? ''} ${(data['nom'] ?? '').toUpperCase()}'.trim(),
      'firstName': data['prenom'] ?? '',
      'lastName': data['nom'] ?? '',
      'email': data['email'] ?? '',
      'phone': data['telephone'] ?? '',
      'city': data['ville'] ?? '',
      'quartier': data['quartier'] ?? '',
      'subjects': matieres,
      'badge': nbMissions > 0 ? nbMissions : null,
      'rating': data['noteGlobale'] ?? 0.0,
      'status': data['statut'] ?? 'actif',
      'profilComplet': data['profilComplet'] ?? false,
      'dateInscription': data['dateInscription'],
      // Données brutes conservées
      '_raw': data,
      '_uid': uid,
    };
  }
}

// ==================== CHIP MATIÈRE ====================
class _SubjectChip extends StatelessWidget {
  final String label;
  const _SubjectChip({Key? key, required this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.primaryPurple, width: 1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.primaryPurple,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}