import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class GestionDemandesScreen extends StatefulWidget {
  const GestionDemandesScreen({Key? key}) : super(key: key);

  @override
  State<GestionDemandesScreen> createState() => _GestionDemandesScreenState();
}

class _GestionDemandesScreenState extends State<GestionDemandesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
          'Gestion des demandes',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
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
          tabs: const [
            Tab(text: 'Nouvelles'),
            Tab(text: 'En cours'),
            Tab(text: 'Attribuées'),
            Tab(text: 'Refusées'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _DemandesListView(statut: 'en_attente'),
          _DemandesListView(statut: 'en_cours'),
          _DemandesListView(statut: 'attribuée'),
          _DemandesListView(statut: 'refusée'),
        ],
      ),
    );
  }
}

class _DemandesListView extends StatelessWidget {
  final String statut;
  const _DemandesListView({Key? key, required this.statut}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('demandes')
          .where('statut', isEqualTo: statut)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Erreur: ${snap.error}'));

        final docs = snap.data?.docs ?? [];

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text('Aucune demande ${_statutLabel(statut).toLowerCase()}',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _DemandeCard(docId: docs[i].id, data: data);
          },
        );
      },
    );
  }

  String _statutLabel(String s) {
    switch (s) {
      case 'en_attente': return 'Nouvelle';
      case 'en_cours': return 'En cours';
      case 'attribuée': return 'Attribuée';
      case 'refusée': return 'Refusée';
      default: return s;
    }
  }
}

class _DemandeCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;

  const _DemandeCard({Key? key, required this.docId, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matiere = data['matiere'] ?? data['matiereNom'] ?? 'Matière inconnue';
    final niveau = data['niveau'] ?? data['niveauEleve'] ?? '';
    final nomFamille = data['nomFamille'] ?? data['parentNom'] ?? 'Famille inconnue';
    final statut = data['statut'] ?? 'en_attente';
    final nomEleve = data['nomEleve'] ?? data['prenomEleve'] ?? '';
    final budget = (data['budget'] ?? data['tarifMax'] ?? 0) as num;
    final heures = (data['heuresSemaine'] ?? data['nbHeures'] ?? 0) as num;
    final ville = data['ville'] ?? '';
    final quartier = data['quartier'] ?? '';

    String dateStr = '-';
    final createdAt = data['createdAt'];
    if (createdAt is Timestamp) {
      final dt = createdAt.toDate();
      dateStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    }

    final isNouvelle = statut == 'en_attente';
    final statusColor = _statusColor(statut);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isNouvelle ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5) : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.school_outlined, color: statusColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(matiere,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      if (niveau.isNotEmpty)
                        Text(niveau, style: TextStyle(fontSize: 12, color: statusColor)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(20)),
                      child: Text(_statutLabel(statut),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                    const SizedBox(height: 4),
                    Text(dateStr, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(child: Text('$nomFamille${nomEleve.isNotEmpty ? ' • $nomEleve' : ''}',
                        style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
                  ],
                ),
                if (ville.isNotEmpty || quartier.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text([quartier, ville].where((s) => s.isNotEmpty).join(', '),
                          style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem('${heures}h/sem', 'Heures'),
                    _statItem('${budget.toStringAsFixed(0)} F', 'Budget/h'),
                  ],
                ),

                if (isNouvelle) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _updateStatut(context, 'refusée'),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                          child: const Text('Refuser'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _updateStatut(context, 'en_cours'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                          child: const Text('Traiter'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Voir les détails'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatut(BuildContext context, String newStatut) async {
    try {
      await FirebaseFirestore.instance.collection('demandes').doc(docId).update({
        'statut': newStatut,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (context.mounted) {
        SnackBarHelper.showSuccess(context,
            message: 'Statut mis à jour: ${_statutLabel(newStatut)}');
      }
    } catch (e) {
      if (context.mounted) {
        SnackBarHelper.showError(context, message: 'Erreur: $e');
      }
    }
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Color _statusColor(String statut) {
    switch (statut) {
      case 'en_attente': return AppColors.primary;
      case 'en_cours': return Colors.orange;
      case 'attribuée': return AppColors.success;
      case 'refusée': return AppColors.error;
      default: return Colors.grey;
    }
  }

  String _statutLabel(String s) {
    switch (s) {
      case 'en_attente': return 'Nouvelle';
      case 'en_cours': return 'En cours';
      case 'attribuée': return 'Attribuée';
      case 'refusée': return 'Refusée';
      default: return s;
    }
  }
}