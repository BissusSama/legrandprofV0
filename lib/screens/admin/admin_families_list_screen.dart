// 📍 Emplacement : lib/screens/admin/admin_families_list_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Construit la query Firestore selon les filtres actifs
  Query<Map<String, dynamic>> _buildQuery() {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection('familles');

    if (_filterCity != null) {
      query = query.where('ville', isEqualTo: _filterCity);
    }

    return query.orderBy('nomFamille');
  }

  /// Applique les filtres locaux (recherche + missions) sur les docs déjà lus
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _applyLocalFilters(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return docs.where((doc) {
      final data = doc.data();
      final nomFamille = (data['nomFamille'] ?? '').toString().toLowerCase();
      final nomParent = (data['nomParent'] ?? '').toString().toLowerCase();
      final prenomParent = (data['prenomParent'] ?? '').toString().toLowerCase();

      // Filtre recherche
      if (_searchQuery.isNotEmpty) {
        if (!nomFamille.contains(_searchQuery) &&
            !nomParent.contains(_searchQuery) &&
            !prenomParent.contains(_searchQuery)) {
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
            child: const Icon(Icons.arrow_back, color: AppColors.textDark, size: 20),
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
          const SizedBox(width: 40),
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
          // Filtre Mission en cours
          _buildFilterChip(
            label: 'Mission',
            isActive: _filterOngoingMissions,
            onTap: () => setState(() => _filterOngoingMissions = !_filterOngoingMissions),
            showClose: _filterOngoingMissions,
          ),
          const SizedBox(width: 12),

          // Filtre Ville
          GestureDetector(
            onTap: () async {
              if (_filterCity != null) {
                setState(() => _filterCity = null);
                return;
              }
              final city = await CitySelectionBottomSheet.show(
                context,
                selectedCity: _filterCity,
              );
              if (city != null) setState(() => _filterCity = city);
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
                    const Icon(Icons.close, size: 16, color: Colors.white),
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
                  hintStyle: TextStyle(fontSize: 16, color: AppColors.textLight),
                  prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textLight),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                ),
                style: const TextStyle(fontSize: 16, color: AppColors.textDark),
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

  Widget _buildFamilyList() {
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

        // Filtre missions en cours : on a besoin du badge (calculé dans la carte)
        // On garde tous les docs et on laisse chaque carte se gérer

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compteur
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                '${docs.length} famille${docs.length > 1 ? 's' : ''}',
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
                          Icon(Icons.family_restroom,
                              size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucune famille trouvée',
                            style: TextStyle(color: AppColors.textLight),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        return _FamilyCard(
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

// ==================== CARTE FAMILLE ====================
class _FamilyCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool filterOngoingMissions;

  const _FamilyCard({
    Key? key,
    required this.doc,
    required this.filterOngoingMissions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final nomFamille = data['nomFamille'] ?? '';
    final nomParent = data['nomParent'] ?? '';
    final prenomParent = data['prenomParent'] ?? '';
    final parentDisplay = '$prenomParent $nomParent'.trim();

    return FutureBuilder<int>(
      future: _countMissionsActives(doc.id),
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
                builder: (_) => AdminFamilyProfileScreen(
                  family: _toFamilyMap(data, doc.id, nbMissions),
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
                      Text(
                        nomFamille,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        parentDisplay.isEmpty ? 'Parent non renseigné' : parentDisplay,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                if (nbMissions > 0)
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
            ),
          ),
        );
      },
    );
  }

  Future<int> _countMissionsActives(String familleId) async {
    final snap = await FirebaseFirestore.instance
        .collection('missions')
        .where('familleId', isEqualTo: familleId)
        .where('statut', isEqualTo: 'en_cours')
        .get();
    return snap.docs.length;
  }

  /// Convertit le document Firestore en map compatible avec AdminFamilyProfileScreen
  Map<String, dynamic> _toFamilyMap(
      Map<String, dynamic> data, String id, int nbMissions) {
    return {
      'id': id,
      'name': data['nomFamille'] ?? '',
      'parentName': '${data['prenomParent'] ?? ''} ${data['nomParent'] ?? ''}'.trim(),
      'email': data['email'] ?? '',
      'phone': data['telephone'] ?? '',
      'city': data['ville'] ?? '',
      'quartier': data['quartier'] ?? '',
      'solde': data['solde'] ?? 0,
      'missions': nbMissions,
      'photoUrl': data['photoUrl'] ?? '',
      // Données brutes Firestore conservées pour les sous-écrans
      '_raw': data,
      '_familleId': id,
    };
  }
}