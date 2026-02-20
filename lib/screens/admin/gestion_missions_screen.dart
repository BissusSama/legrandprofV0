import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';

class GestionMissionsScreen extends StatefulWidget {
  const GestionMissionsScreen({Key? key}) : super(key: key);

  @override
  State<GestionMissionsScreen> createState() => _GestionMissionsScreenState();
}

class _GestionMissionsScreenState extends State<GestionMissionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  final List<_TabConfig> _tabs = const [
    _TabConfig(label: 'Toutes', statut: null),
    _TabConfig(label: 'En cours', statut: 'en_cours'),
    _TabConfig(label: 'Terminées', statut: 'terminée'),
    _TabConfig(label: 'Annulées', statut: 'annulée'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Gestion des missions',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          isScrollable: true,
          tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
        ),
      ),
      body: Column(
        children: [
          if (_showSearch)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher une mission...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _searchQuery = '';
                      _searchController.clear();
                      _showSearch = false;
                    }),
                  ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  filled: true,
                  fillColor: AppColors.background,
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _tabs.map((t) => _MissionsListView(
                statutFilter: t.statut,
                searchQuery: _searchQuery,
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabConfig {
  final String label;
  final String? statut;
  const _TabConfig({required this.label, required this.statut});
}

class _MissionsListView extends StatelessWidget {
  final String? statutFilter;
  final String searchQuery;

  const _MissionsListView({Key? key, this.statutFilter, required this.searchQuery}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection('missions').orderBy('createdAt', descending: true);

    if (statutFilter != null) {
      query = query.where('statut', isEqualTo: statutFilter);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Erreur: ${snap.error}'));

        var docs = snap.data?.docs ?? [];

        if (searchQuery.isNotEmpty) {
          docs = docs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            final q = searchQuery;
            return (data['matiere'] ?? '').toString().toLowerCase().contains(q) ||
                (data['nomFamille'] ?? '').toString().toLowerCase().contains(q) ||
                (data['nomProfesseur'] ?? '').toString().toLowerCase().contains(q);
          }).toList();
        }

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                const Text('Aucune mission', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final id = docs[i].id;
            return _MissionCard(docId: id, data: data);
          },
        );
      },
    );
  }
}

class _MissionCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;

  const _MissionCard({Key? key, required this.docId, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matiere = data['matiere'] ?? 'Matière inconnue';
    final nomFamille = data['nomFamille'] ?? data['familleNom'] ?? 'Famille inconnue';
    final nomProf = data['nomProfesseur'] ?? data['professeurNom'] ?? 'Professeur non attribué';
    final statut = data['statut'] ?? 'en_attente';
    final niveau = data['niveau'] ?? '';
    final heures = (data['heuresSemaine'] ?? 0) as num;
    final montant = (data['montantTotal'] ?? data['tarifHoraire'] ?? 0) as num;

    String dateStr = '-';
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      dateStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }

    final statusColor = _statusColor(statut);
    final statusLabel = _statusLabel(statut);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.menu_book, color: statusColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(matiere,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      if (niveau.isNotEmpty)
                        Text(niveau, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(20)),
                  child: Text(statusLabel,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ],
            ),
          ),

          // Infos
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _infoRow(Icons.family_restroom, nomFamille),
                const SizedBox(height: 8),
                _infoRow(Icons.person, nomProf),
                const SizedBox(height: 8),
                _infoRow(Icons.calendar_today, dateStr),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem('${heures}h/sem', 'Volume'),
                    _statItem('${montant.toStringAsFixed(0)} F', 'Montant'),
                  ],
                ),

                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        child: const Text('Détails'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(backgroundColor: statusColor),
                        child: const Text('Gérer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Color _statusColor(String statut) {
    switch (statut) {
      case 'en_cours': return AppColors.primary;
      case 'terminée': return AppColors.success;
      case 'annulée': return AppColors.error;
      case 'en_attente': return Colors.orange;
      case 'attribuée': return Colors.blue;
      default: return Colors.grey;
    }
  }

  String _statusLabel(String statut) {
    switch (statut) {
      case 'en_cours': return 'En cours';
      case 'terminée': return 'Terminée';
      case 'annulée': return 'Annulée';
      case 'en_attente': return 'En attente';
      case 'attribuée': return 'Attribuée';
      default: return statut;
    }
  }
}