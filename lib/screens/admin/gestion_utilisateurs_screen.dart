import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class GestionUtilisateursScreen extends StatefulWidget {
  const GestionUtilisateursScreen({Key? key}) : super(key: key);

  @override
  State<GestionUtilisateursScreen> createState() =>
      _GestionUtilisateursScreenState();
}

class _GestionUtilisateursScreenState extends State<GestionUtilisateursScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
          'Gestion des utilisateurs',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add, color: AppColors.textPrimary),
            onPressed: _showAddUserDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Familles'),
            Tab(text: 'Professeurs'),
            Tab(text: 'Administrateurs'),
          ],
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
                  hintText: 'Rechercher...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                        _searchController.clear();
                        _showSearch = false;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _FamillesTab(searchQuery: _searchQuery),
                _ProfesseursTab(searchQuery: _searchQuery),
                _AdministrateursTab(searchQuery: _searchQuery),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog() {
    final nomCtrl = TextEditingController();
    final prenomCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String selectedRole = 'parent';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Ajouter un utilisateur'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nomCtrl, decoration: const InputDecoration(labelText: 'Nom')),
                TextField(controller: prenomCtrl, decoration: const InputDecoration(labelText: 'Prénom')),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Téléphone'), keyboardType: TextInputType.phone),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(labelText: 'Rôle'),
                  items: const [
                    DropdownMenuItem(value: 'parent', child: Text('Famille')),
                    DropdownMenuItem(value: 'professeur', child: Text('Professeur')),
                    DropdownMenuItem(value: 'conseiller', child: Text('Conseiller')),
                    DropdownMenuItem(value: 'admin', child: Text('Administrateur')),
                  ],
                  onChanged: (v) => setS(() => selectedRole = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (nomCtrl.text.isEmpty || emailCtrl.text.isEmpty) return;
                try {
                  await FirebaseFirestore.instance.collection('users').add({
                    'nom': nomCtrl.text.trim().toUpperCase(),
                    'prenom': prenomCtrl.text.trim(),
                    'email': emailCtrl.text.trim(),
                    'telephone': phoneCtrl.text.trim(),
                    'role': selectedRole,
                    'statut': 'actif',
                    'profilComplet': false,
                    'dateInscription': FieldValue.serverTimestamp(),
                  });
                  if (context.mounted) {
                    Navigator.pop(ctx);
                    SnackBarHelper.showSuccess(context, message: 'Utilisateur ajouté avec succès');
                  }
                } catch (e) {
                  if (context.mounted) SnackBarHelper.showError(context, message: 'Erreur: $e');
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== TAB FAMILLES ====================
class _FamillesTab extends StatelessWidget {
  final String searchQuery;
  const _FamillesTab({Key? key, required this.searchQuery}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('familles')
          .orderBy('createdAt', descending: true)
          .snapshots(),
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
            return (data['nomFamille'] ?? '').toString().toLowerCase().contains(q) ||
                (data['nomParent'] ?? '').toString().toLowerCase().contains(q) ||
                (data['prenomParent'] ?? '').toString().toLowerCase().contains(q) ||
                (data['email'] ?? '').toString().toLowerCase().contains(q);
          }).toList();
        }

        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.family_restroom, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucune famille inscrite', style: TextStyle(color: AppColors.textSecondary)),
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
            return _FamilleCard(docId: id, data: data);
          },
        );
      },
    );
  }
}

class _FamilleCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  const _FamilleCard({Key? key, required this.docId, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final prenom = data['prenomParent'] ?? '';
    final nom = data['nomParent'] ?? '';
    final nomFamille = data['nomFamille'] ?? '';
    final email = data['email'] ?? '';
    final telephone = data['telephone'] ?? '';
    final solde = (data['solde'] ?? 0) as num;
    final ville = data['ville'] ?? '';
    final quartier = data['quartier'] ?? '';
    final statut = data['statut'] ?? 'actif';
    final actif = statut != 'inactif' && statut != 'suspendu';
    final displayName = '$prenom $nom'.trim().isEmpty ? nomFamille : '$prenom $nom'.trim();
    final location = [quartier, ville].where((s) => s.isNotEmpty).join(', ');

    return FutureBuilder<List<int>>(
      future: _fetchStats(),
      builder: (context, snap) {
        final nbEnfants = snap.data?[0] ?? 0;
        final nbMissions = snap.data?[1] ?? 0;

        return _buildUserCard(
          context: context,
          nom: displayName,
          email: email,
          phone: telephone,
          actif: actif,
          subtitle: location,
          stats: [
            {'label': 'Enfants', 'value': nbEnfants.toString()},
            {'label': 'Missions', 'value': nbMissions.toString()},
            {'label': 'Solde', 'value': '${solde.toStringAsFixed(0)} F'},
          ],
          role: 'Famille',
          color: AppColors.secondary,
          onEdit: () => _editDialog(context),
          onView: () {},
        );
      },
    );
  }

  Future<List<int>> _fetchStats() async {
    final enfants = await FirebaseFirestore.instance
        .collection('eleves')
        .where('familleId', isEqualTo: docId)
        .get();
    final missions = await FirebaseFirestore.instance
        .collection('missions')
        .where('familleId', isEqualTo: docId)
        .get();
    return [enfants.docs.length, missions.docs.length];
  }

  void _editDialog(BuildContext context) {
    final nomCtrl = TextEditingController(text: data['nomParent'] ?? '');
    final prenomCtrl = TextEditingController(text: data['prenomParent'] ?? '');
    final phoneCtrl = TextEditingController(text: data['telephone'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Modifier la famille'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: prenomCtrl, decoration: const InputDecoration(labelText: 'Prénom')),
            TextField(controller: nomCtrl, decoration: const InputDecoration(labelText: 'Nom')),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Téléphone')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('familles').doc(docId).update({
                'nomParent': nomCtrl.text.trim(),
                'prenomParent': prenomCtrl.text.trim(),
                'telephone': phoneCtrl.text.trim(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}

// ==================== TAB PROFESSEURS ====================
class _ProfesseursTab extends StatelessWidget {
  final String searchQuery;
  const _ProfesseursTab({Key? key, required this.searchQuery}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'professeur')
          .snapshots(),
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
            return (data['nom'] ?? '').toString().toLowerCase().contains(q) ||
                (data['prenom'] ?? '').toString().toLowerCase().contains(q) ||
                (data['email'] ?? '').toString().toLowerCase().contains(q);
          }).toList();
        }

        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucun professeur inscrit', style: TextStyle(color: AppColors.textSecondary)),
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
            return _ProfesseurCard(docId: id, data: data);
          },
        );
      },
    );
  }
}

class _ProfesseurCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  const _ProfesseurCard({Key? key, required this.docId, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final nom = data['nom'] ?? '';
    final prenom = data['prenom'] ?? '';
    final email = data['email'] ?? '';
    final telephone = data['telephone'] ?? '';
    final statut = data['statut'] ?? 'actif';
    final actif = statut == 'actif';
    final noteGlobale = (data['noteGlobale'] ?? 0.0) as num;

    return FutureBuilder<List<num>>(
      future: _fetchStats(),
      builder: (context, snap) {
        final nbMissions = snap.data?[0] ?? 0;
        final totalHeures = snap.data?[1] ?? 0.0;

        return _buildUserCard(
          context: context,
          nom: '$prenom $nom'.trim(),
          email: email,
          phone: telephone,
          actif: actif,
          stats: [
            {'label': 'Note', 'value': noteGlobale > 0 ? '⭐ ${noteGlobale.toStringAsFixed(1)}' : '⭐ -'},
            {'label': 'Missions', 'value': nbMissions.toString()},
            {'label': 'Heures', 'value': totalHeures > 0 ? '${(totalHeures as double).toStringAsFixed(1)}h' : '-'},
          ],
          role: 'Professeur',
          color: AppColors.primary,
          onEdit: () {},
          onView: () {},
        );
      },
    );
  }

  Future<List<num>> _fetchStats() async {
    final missions = await FirebaseFirestore.instance
        .collection('missions')
        .where('professeurId', isEqualTo: docId)
        .get();
    double totalH = 0;
    for (var d in missions.docs) {
      totalH += ((d.data()['heuresEffectuees'] ?? 0) as num).toDouble();
    }
    return [missions.docs.length, totalH];
  }
}

// ==================== TAB ADMINISTRATEURS ====================
class _AdministrateursTab extends StatelessWidget {
  final String searchQuery;
  const _AdministrateursTab({Key? key, required this.searchQuery}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', whereIn: ['admin', 'conseiller', 'chef_agence'])
          .snapshots(),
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
            return (data['nom'] ?? '').toString().toLowerCase().contains(q) ||
                (data['prenom'] ?? '').toString().toLowerCase().contains(q) ||
                (data['email'] ?? '').toString().toLowerCase().contains(q);
          }).toList();
        }

        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.admin_panel_settings, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aucun administrateur', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final nom = data['nom'] ?? '';
            final prenom = data['prenom'] ?? '';
            final email = data['email'] ?? '';
            final telephone = data['telephone'] ?? '';
            final role = data['role'] ?? 'admin';
            final statut = data['statut'] ?? 'actif';
            final actif = statut == 'actif';

            String dateStr = '-';
            final dateInscription = data['dateInscription'];
            if (dateInscription is Timestamp) {
              final dt = dateInscription.toDate();
              dateStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
            }

            return _buildUserCard(
              context: context,
              nom: '$prenom $nom'.trim(),
              email: email,
              phone: telephone,
              actif: actif,
              stats: [
                {'label': 'Rôle', 'value': _roleLabel(role)},
                {'label': 'Depuis', 'value': dateStr},
              ],
              role: 'Admin',
              color: AppColors.error,
              onEdit: () {},
              onView: () {},
            );
          },
        );
      },
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin': return 'Administrateur';
      case 'conseiller': return 'Conseiller péd.';
      case 'chef_agence': return "Chef d'agence";
      default: return role;
    }
  }
}

// ==================== COMPOSANT CARTE UTILISATEUR ====================
Widget _buildUserCard({
  required BuildContext context,
  required String nom,
  required String email,
  required String phone,
  required bool actif,
  required List<Map<String, String>> stats,
  required String role,
  required Color color,
  String? subtitle,
  required VoidCallback onEdit,
  required VoidCallback onView,
}) {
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
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color,
                child: Text(
                  nom.isNotEmpty ? nom[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nom,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(role, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w600)),
                    if (subtitle != null && subtitle.isNotEmpty)
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: actif ? AppColors.success : AppColors.error,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  actif ? 'Actif' : 'Inactif',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // Détails
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.email_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      email.isEmpty ? 'Email non renseigné' : email,
                      style: const TextStyle(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    phone.isEmpty ? 'Téléphone non renseigné' : phone,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: stats.map((stat) {
                  return Column(
                    children: [
                      Text(stat['value']!,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(stat['label']!,
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(onPressed: onEdit, child: const Text('Modifier')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onView,
                      style: ElevatedButton.styleFrom(backgroundColor: color),
                      child: const Text('Voir profil'),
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