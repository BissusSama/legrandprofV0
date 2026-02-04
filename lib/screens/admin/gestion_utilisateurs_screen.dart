import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class GestionUtilisateursScreen extends StatefulWidget {
  const GestionUtilisateursScreen({Key? key}) : super(key: key);

  @override
  State<GestionUtilisateursScreen> createState() => _GestionUtilisateursScreenState();
}

class _GestionUtilisateursScreenState extends State<GestionUtilisateursScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
          'Gestion des utilisateurs',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add, color: AppColors.textPrimary),
            onPressed: _showAddUserDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {},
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
      body: TabBarView(
        controller: _tabController,
        children: const [
          _FamillesTab(),
          _ProfesseursTab(),
          _AdministrateursTab(),
        ],
      ),
    );
  }

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un utilisateur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Rôle'),
              items: const [
                DropdownMenuItem(value: 'famille', child: Text('Famille')),
                DropdownMenuItem(value: 'professeur', child: Text('Professeur')),
                DropdownMenuItem(value: 'conseiller', child: Text('Conseiller')),
                DropdownMenuItem(value: 'admin', child: Text('Administrateur')),
              ],
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              SnackBarHelper.showSuccess(
                context,
                message: 'Utilisateur ajouté avec succès',
              );
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}

// ==================== TAB FAMILLES ====================
class _FamillesTab extends StatelessWidget {
  const _FamillesTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final familles = [
      {
        'nom': 'TEDONFACK',
        'prenom': 'Nathalie',
        'email': 'nathalie@email.com',
        'phone': '+237 677065544',
        'nbEnfants': 3,
        'nbMissions': 5,
        'montantTotal': 150000,
        'dateInscription': '12/05/2024',
        'actif': true,
      },
      {
        'nom': 'FOUDA',
        'prenom': 'Cynthia',
        'email': 'cynthia@email.com',
        'phone': '+237 6XX XXX XXX',
        'nbEnfants': 2,
        'nbMissions': 3,
        'montantTotal': 89000,
        'dateInscription': '15/06/2024',
        'actif': true,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: familles.length,
      itemBuilder: (context, index) {
        final famille = familles[index];
        return _buildUserCard(
          context: context,
          nom: '${famille['prenom']} ${famille['nom']}',
          email: famille['email'] as String,
          phone: famille['phone'] as String,
          actif: famille['actif'] as bool,
          stats: [
            {'label': 'Enfants', 'value': famille['nbEnfants'].toString()},
            {'label': 'Missions', 'value': famille['nbMissions'].toString()},
            {'label': 'Total', 'value': '${famille['montantTotal']} F'},
          ],
          role: 'Famille',
          color: AppColors.secondary,
        );
      },
    );
  }
}

// ==================== TAB PROFESSEURS ====================
class _ProfesseursTab extends StatelessWidget {
  const _ProfesseursTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profs = [
      {
        'nom': 'TOUKEA DJOU',
        'prenom': 'Daniel',
        'email': 'daniel@email.com',
        'phone': '+237 677212541',
        'note': 4.5,
        'nbMissions': 16,
        'heures': 422.5,
        'dateInscription': '12/05/2024',
        'actif': true,
      },
      {
        'nom': 'KANMEGNE GOU',
        'prenom': 'Carmen',
        'email': 'carmen@email.com',
        'phone': '+237 6XX XXX XXX',
        'note': 4.8,
        'nbMissions': 24,
        'heures': 687.0,
        'dateInscription': '20/04/2024',
        'actif': true,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: profs.length,
      itemBuilder: (context, index) {
        final prof = profs[index];
        return _buildUserCard(
          context: context,
          nom: '${prof['prenom']} ${prof['nom']}',
          email: prof['email'] as String,
          phone: prof['phone'] as String,
          actif: prof['actif'] as bool,
          stats: [
            {'label': 'Note', 'value': '⭐ ${prof['note']}'},
            {'label': 'Missions', 'value': prof['nbMissions'].toString()},
            {'label': 'Heures', 'value': '${prof['heures']}h'},
          ],
          role: 'Professeur',
          color: AppColors.primary,
        );
      },
    );
  }
}

// ==================== TAB ADMINISTRATEURS ====================
class _AdministrateursTab extends StatelessWidget {
  const _AdministrateursTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final admins = [
      {
        'nom': 'KANMEGNE GOU',
        'prenom': 'Carmen',
        'email': 'carmen.admin@legrandprof.cm',
        'phone': '+237 6XX XXX XXX',
        'role': 'Administrateur',
        'dateInscription': '01/01/2024',
        'actif': true,
      },
      {
        'nom': 'FOTSING',
        'prenom': 'Dominique',
        'email': 'dominique@legrandprof.cm',
        'phone': '+237 6XX XXX XXX',
        'role': 'Conseiller pédagogique',
        'dateInscription': '15/02/2024',
        'actif': true,
      },
      {
        'nom': 'BELINGA',
        'prenom': 'Celine',
        'email': 'celine@legrandprof.cm',
        'phone': '+237 6XX XXX XXX',
        'role': 'Chef d\'agence',
        'dateInscription': '20/03/2024',
        'actif': true,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: admins.length,
      itemBuilder: (context, index) {
        final admin = admins[index];
        return _buildUserCard(
          context: context,
          nom: '${admin['prenom']} ${admin['nom']}',
          email: admin['email'] as String,
          phone: admin['phone'] as String,
          actif: admin['actif'] as bool,
          stats: [
            {'label': 'Rôle', 'value': admin['role'] as String},
            {'label': 'Depuis', 'value': admin['dateInscription'] as String},
          ],
          role: 'Admin',
          color: AppColors.error,
        );
      },
    );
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
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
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
                  nom[0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role,
                      style: TextStyle(
                        fontSize: 13,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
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
                  Text(email, style: const TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(phone, style: const TextStyle(fontSize: 13)),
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
                      Text(
                        stat['value']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stat['label']!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 16),
              
              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Modifier'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                      ),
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