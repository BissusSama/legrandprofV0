import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_colors.dart';
import '../../utils/snackbar_helper.dart';
import 'gestion_utilisateurs_screen.dart';
import 'gestion_demandes_screen.dart';
import 'admin_payments_screen.dart';
import 'gestion_finance_screen.dart';
import 'admin_families_list_screen.dart';
import 'admin_professors_list_screen.dart';
import 'gestion_missions_screen.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panneau Administrateur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            const Text(
              'Administration',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Gérez la plateforme LeGrandProf',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),

            // Statistiques globales
            const Text(
              'Statistiques globales',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Ligne 1 : Parents + Professeurs
            Row(
              children: [
                // Carte Parents
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminFamiliesListScreen(),
                        ),
                      );
                    },
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('familles')
                          .snapshots(),
                      builder: (context, snap) {
                        final count = snap.data?.docs.length ?? 0;
                        return _StatCard(
                          title: 'Parents',
                          value: count.toString(),
                          icon: Icons.family_restroom,
                          color: AppColors.primary,
                          isLoading: snap.connectionState ==
                              ConnectionState.waiting,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Carte Professeurs
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminProfessorsListScreen(),
                        ),
                      );
                    },
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .where('role', isEqualTo: 'professeur')
                          .snapshots(),
                      builder: (context, snap) {
                        final count = snap.data?.docs.length ?? 0;
                        return _StatCard(
                          title: 'Professeurs',
                          value: count.toString(),
                          icon: Icons.school,
                          color: AppColors.secondary,
                          isLoading: snap.connectionState ==
                              ConnectionState.waiting,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Ligne 2 : Élèves + Séances
            Row(
              children: [
                // Carte Élèves
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminFamiliesListScreen(),
                        ),
                      );
                    },
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('eleves')
                          .snapshots(),
                      builder: (context, snap) {
                        final count = snap.data?.docs.length ?? 0;
                        return _StatCard(
                          title: 'Élèves',
                          value: count.toString(),
                          icon: Icons.people,
                          color: AppColors.success,
                          isLoading: snap.connectionState ==
                              ConnectionState.waiting,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Carte Séances (total des missions)
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GestionMissionsScreen(),
                        ),
                      );
                    },
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('missions')
                          .snapshots(),
                      builder: (context, snap) {
                        final count = snap.data?.docs.length ?? 0;
                        return _StatCard(
                          title: 'Séances',
                          value: _formatNumber(count),
                          icon: Icons.event,
                          color: AppColors.warning,
                          isLoading: snap.connectionState ==
                              ConnectionState.waiting,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Sections de gestion
            const Text(
              'Gestion',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            _ManagementCard(
              title: 'Utilisateurs',
              subtitle: 'Gérer parents et professeurs',
              icon: Icons.people_alt,
              color: AppColors.primary,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GestionUtilisateursScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ManagementCard(
              title: 'Demandes de cours',
              subtitle: 'Superviser toutes les demandes',
              icon: Icons.assignment,
              color: AppColors.secondary,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GestionDemandesScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ManagementCard(
              title: 'Paiements',
              subtitle: 'Gérer les transactions',
              icon: Icons.payment,
              color: AppColors.success,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminPaymentsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ManagementCard(
              title: 'Rapports',
              subtitle: 'Voir les rapports et statistiques',
              icon: Icons.analytics,
              color: AppColors.warning,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GestionFinanceScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            _ManagementCard(
              title: 'Paramètres',
              subtitle: 'Configuration de la plateforme',
              icon: Icons.settings,
              color: AppColors.textSecondary,
              onTap: () {
                SnackBarHelper.showInfo(
                  context,
                  message: 'Paramètres - En développement',
                );
              },
            ),
            const SizedBox(height: 32),

            // Activité récente
            const Text(
              'Activité récente',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Activités en temps réel depuis Firestore
            _RecentActivityWidget(),
          ],
        ),
      ),
    );
  }

  /// Formate les nombres avec virgule pour les milliers
  String _formatNumber(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1).replaceAll('.', ',')}K';
    }
    return n.toString();
  }
}

// ==================== CARTE STATISTIQUE ====================
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isLoading;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          isLoading
              ? SizedBox(
                  height: 28,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color,
                      ),
                    ),
                  ),
                )
              : Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== CARTE DE GESTION ====================
class _ManagementCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ManagementCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textLight,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== WIDGET ACTIVITÉ RÉCENTE ====================
class _RecentActivityWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .orderBy('dateInscription', descending: true)
          .limit(3)
          .snapshots(),
      builder: (context, userSnap) {
        if (userSnap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Activités basées sur les nouveaux inscrits
        final activities = <Widget>[];

        if (userSnap.hasData && userSnap.data!.docs.isNotEmpty) {
          for (var doc in userSnap.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final role = data['role'] ?? '';
            final nom = data['nom'] ?? '';
            final prenom = data['prenom'] ?? '';
            final dateInscription = data['dateInscription'];

            String timeAgo = 'Récemment';
            if (dateInscription is Timestamp) {
              final diff = DateTime.now().difference(dateInscription.toDate());
              if (diff.inDays > 0) {
                timeAgo = 'Il y a ${diff.inDays}j';
              } else if (diff.inHours > 0) {
                timeAgo = 'Il y a ${diff.inHours}h';
              } else if (diff.inMinutes > 0) {
                timeAgo = 'Il y a ${diff.inMinutes}min';
              } else {
                timeAgo = "À l'instant";
              }
            }

            final title = role == 'professeur'
                ? 'Nouveau professeur inscrit'
                : role == 'parent'
                    ? 'Nouveau parent inscrit'
                    : 'Nouvel utilisateur';

            final icon = role == 'professeur'
                ? Icons.school
                : role == 'parent'
                    ? Icons.person_add
                    : Icons.person;

            final color = role == 'professeur'
                ? AppColors.primary
                : role == 'parent'
                    ? AppColors.success
                    : AppColors.secondary;

            activities.add(
              _ActivityCard(
                title: title,
                subtitle: '$prenom $nom',
                time: timeAgo,
                icon: icon,
                color: color,
              ),
            );
            activities.add(const SizedBox(height: 12));
          }
        }

        // Activités depuis demandes récentes
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('demandes')
              .orderBy('createdAt', descending: true)
              .limit(2)
              .snapshots(),
          builder: (context, demandeSnap) {
            if (demandeSnap.hasData && demandeSnap.data!.docs.isNotEmpty) {
              for (var doc in demandeSnap.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final matiere = data['matiere'] ?? data['matiereNom'] ?? 'Cours';
                final niveau = data['niveau'] ?? data['niveauEleve'] ?? '';
                final createdAt = data['createdAt'];

                String timeAgo = 'Récemment';
                if (createdAt is Timestamp) {
                  final diff = DateTime.now().difference(createdAt.toDate());
                  if (diff.inDays > 0) {
                    timeAgo = 'Il y a ${diff.inDays}j';
                  } else if (diff.inHours > 0) {
                    timeAgo = 'Il y a ${diff.inHours}h';
                  } else {
                    timeAgo = "À l'instant";
                  }
                }

                activities.add(
                  _ActivityCard(
                    title: 'Demande de cours créée',
                    subtitle: '$matiere${niveau.isNotEmpty ? ' - $niveau' : ''}',
                    time: timeAgo,
                    icon: Icons.add_circle,
                    color: AppColors.primary,
                  ),
                );
                activities.add(const SizedBox(height: 12));
              }
            }

            return activities.isEmpty
                ? const Center(
                    child: Text(
                      'Aucune activité récente',
                      style: TextStyle(color: AppColors.textLight),
                    ),
                  )
                : Column(children: activities);
          },
        );
      },
    );
  }
}

// ==================== CARTE ACTIVITÉ ====================
class _ActivityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color color;

  const _ActivityCard({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}