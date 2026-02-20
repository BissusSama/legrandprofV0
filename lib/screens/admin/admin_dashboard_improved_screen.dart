// 📍 Emplacement : lib/screens/admin/admin_dashboard_improved_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app_theme.dart';
import 'admin_families_list_screen.dart';
import 'admin_professors_list_screen.dart';
import 'admin_missions_list_screen.dart';
import 'admin_payments_screen.dart';
import 'gestion_demandes_screen.dart';
import 'admin_panel_screen.dart';

class AdminDashboardImprovedScreen extends StatefulWidget {
  // Paramètres optionnels conservés pour compatibilité ascendante.
  // Si fournis, ils servent de valeurs initiales avant que Firebase réponde.
  // Firebase Auth + Firestore prennent ensuite le dessus automatiquement.
  final String? adminName;
  final String? adminRole;
  final bool isSuperAdmin;

  const AdminDashboardImprovedScreen({
    Key? key,
    this.adminName,
    this.adminRole,
    this.isSuperAdmin = false,
  }) : super(key: key);

  @override
  State<AdminDashboardImprovedScreen> createState() =>
      _AdminDashboardImprovedScreenState();
}

class _AdminDashboardImprovedScreenState
    extends State<AdminDashboardImprovedScreen>
    with SingleTickerProviderStateMixin {
  String _selectedPeriod = 'une semaine';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Données admin depuis Firestore
  String _adminName = '';
  String _adminRole = '';
  bool _isSuperAdmin = false;
  bool _loadingAdmin = true;

  @override
  void initState() {
    super.initState();
    // Initialisation immédiate depuis les paramètres si disponibles
    if (widget.adminName != null) _adminName = widget.adminName!;
    if (widget.adminRole != null) _adminRole = widget.adminRole!;
    _isSuperAdmin = widget.isSuperAdmin;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _animationController.forward();
    _loadAdminData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAdminData() async {
    // Si des valeurs sont déjà passées en paramètre, on les utilise immédiatement
    // comme valeurs initiales (évite un écran vide pendant le chargement Firebase)
    if (widget.adminName != null && widget.adminName!.isNotEmpty) {
      setState(() {
        _adminName = widget.adminName!;
        _adminRole = widget.adminRole ?? _adminRole;
        _isSuperAdmin = widget.isSuperAdmin;
        _loadingAdmin = false;
      });
    }

    // Dans tous les cas, on va chercher les vraies données depuis Firestore
    // pour avoir les infos à jour (le widget.adminName peut être périmé)
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists && mounted) {
        final data = doc.data()!;
        final role = data['role'] ?? 'admin';
        setState(() {
          _adminName = data['prenom'] ?? data['nom'] ?? widget.adminName ?? 'Admin';
          _adminRole = _getRoleLabel(role);
          _isSuperAdmin = role == 'superadmin' || role == 'super_admin';
          _loadingAdmin = false;
        });
      } else if (mounted) {
        setState(() => _loadingAdmin = false);
      }
    } catch (e) {
      if (mounted) setState(() => _loadingAdmin = false);
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Administrateur';
      case 'superadmin':
      case 'super_admin':
        return 'Super Administrateur';
      case 'conseiller':
        return 'Conseiller pédagogique';
      case 'chef_agence':
        return "Chef d'agence";
      default:
        return role;
    }
  }

  IconData _getIconForRole() {
    if (_isSuperAdmin) return Icons.admin_panel_settings;
    switch (_adminRole) {
      case 'Administrateur':
        return Icons.manage_accounts;
      case 'Conseiller pédagogique':
        return Icons.supervisor_account;
      case "Chef d'agence":
        return Icons.business_center;
      default:
        return Icons.person;
    }
  }

  /// Calcule le DateTime de début selon la période sélectionnée
  DateTime _getPeriodStart() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'un jour':
        return now.subtract(const Duration(days: 1));
      case 'une semaine':
        return now.subtract(const Duration(days: 7));
      case 'un mois':
        return now.subtract(const Duration(days: 30));
      default:
        return now.subtract(const Duration(days: 7));
    }
  }

  /// Formate un nombre pour affichage compact (ex: 1200000 → 1,2M)
  String _formatCompact(num value) {
    if (value >= 1000000) {
      final m = value / 1000000;
      return '${m.toStringAsFixed(m.truncateToDouble() == m ? 0 : 1)}M';
    } else if (value >= 1000) {
      final k = value / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}K';
    }
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      _buildHeader(),
                      _buildMainStats(),
                      _buildSecondaryStats(),
                      _buildCreateRequestButton(),
                      const Spacer(),
                      _buildNavigationGrid(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ===================== HEADER =====================
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _loadingAdmin
                  ? const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ShimmerBox(width: 180, height: 32),
                        SizedBox(height: 8),
                        _ShimmerBox(width: 130, height: 22),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Bonjour, $_adminName',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          _adminRole,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 16),
            AspectRatio(
              aspectRatio: 1,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminPanelScreen(),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Icon(
                      _getIconForRole(),
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== STATS PRINCIPALES =====================
  Widget _buildMainStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(50),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Demandes en attente
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GestionDemandesScreen(),
                    ),
                  );
                },
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('demandes')
                      .where('statut', isEqualTo: 'en_attente')
                      .snapshots(),
                  builder: (context, snap) {
                    final count = snap.data?.docs.length ?? 0;
                    return _buildStatCard(
                      count.toString(),
                      'Demandes en cours',
                      color: AppColors.error,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(10),
                      ),
                      isLoading: snap.connectionState == ConnectionState.waiting,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Missions actives
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/admin/missions'),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('missions')
                      .where('statut', isEqualTo: 'en_cours')
                      .snapshots(),
                  builder: (context, snap) {
                    final count = snap.data?.docs.length ?? 0;
                    return _buildStatCard(
                      count.toString(),
                      'Missions actives',
                      color: AppColors.textDark,
                      isLoading:
                          snap.connectionState == ConnectionState.waiting,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Élèves suivis
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('eleves')
                    .snapshots(),
                builder: (context, snap) {
                  final count = snap.data?.docs.length ?? 0;
                  return _buildStatCard(
                    count.toString(),
                    'Élèves suivis',
                    color: AppColors.textDark,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(40),
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(40),
                    ),
                    isLoading: snap.connectionState == ConnectionState.waiting,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String value,
    String label, {
    required Color color,
    BorderRadius? borderRadius,
    bool isLoading = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isLoading
              ? const SizedBox(
                  height: 28,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: color,
                      height: 1,
                    ),
                    maxLines: 1,
                  ),
                ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // ===================== STATS SECONDAIRES + PÉRIODE =====================
  Widget _buildSecondaryStats() {
    final periodStart = _getPeriodStart();
    final periodStartTs = Timestamp.fromDate(periodStart);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Column(
        children: [
          // Sélecteur de période
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'il y\'a : ',
                style: TextStyle(fontSize: 16, color: AppColors.textDark),
              ),
              _buildPeriodChip('un jour', _selectedPeriod == 'un jour'),
              const SizedBox(width: 1),
              _buildPeriodChip('une semaine', _selectedPeriod == 'une semaine'),
              const SizedBox(width: 1),
              _buildPeriodChip('un mois', _selectedPeriod == 'un mois'),
            ],
          ),
          const SizedBox(height: 10),

          // Les 3 cartes avec données Firebase filtrées par période
          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Nouvelles missions sur la période
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('missions')
                            .where('createdAt',
                                isGreaterThanOrEqualTo: periodStartTs)
                            .snapshots(),
                        builder: (context, snap) {
                          final count = snap.data?.docs.length ?? 0;
                          return _buildSecondaryStatCard(
                            count.toString(),
                            'Nouvelles missions',
                            color: AppColors.primaryPurple,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                              bottomLeft: Radius.circular(40),
                              bottomRight: Radius.circular(10),
                            ),
                            isLoading: snap.connectionState ==
                                ConnectionState.waiting,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Entrées financières sur la période
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('transactions')
                            .where('createdAt',
                                isGreaterThanOrEqualTo: periodStartTs)
                            .where('type', isEqualTo: 'recharge')
                            .snapshots(),
                        builder: (context, snap) {
                          num total = 0;
                          if (snap.hasData) {
                            for (var doc in snap.data!.docs) {
                              final data =
                                  doc.data() as Map<String, dynamic>;
                              total += (data['montant'] ?? 0) as num;
                            }
                          }
                          return _buildSecondaryStatCard(
                            _formatCompact(total),
                            'Entrées (FCFA)',
                            color: AppColors.textDark,
                            isLoading: snap.connectionState ==
                                ConnectionState.waiting,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Heures de cours effectuées sur la période
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('missions')
                            .where('updatedAt',
                                isGreaterThanOrEqualTo: periodStartTs)
                            .snapshots(),
                        builder: (context, snap) {
                          double totalH = 0;
                          if (snap.hasData) {
                            for (var doc in snap.data!.docs) {
                              final data =
                                  doc.data() as Map<String, dynamic>;
                              totalH +=
                                  ((data['heuresEffectuees'] ?? 0) as num)
                                      .toDouble();
                            }
                          }
                          return _buildSecondaryStatCard(
                            _formatCompact(totalH),
                            'Hrs de cours effectuées',
                            color: AppColors.textDark,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                              bottomLeft: Radius.circular(10),
                              bottomRight: Radius.circular(40),
                            ),
                            isLoading: snap.connectionState ==
                                ConnectionState.waiting,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String period, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
          _animationController.reset();
          _animationController.forward();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPurple.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          period,
          style: TextStyle(
            fontSize: 14,
            color: isSelected ? Colors.white : AppColors.textLight,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryStatCard(
    String value,
    String label, {
    required Color color,
    BorderRadius? borderRadius,
    bool isLoading = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isLoading
              ? const SizedBox(
                  height: 28,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: color,
                      height: 1,
                    ),
                    maxLines: 1,
                  ),
                ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // ===================== BOUTON CRÉER DEMANDE =====================
  Widget _buildCreateRequestButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/admin/demandes');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryPurple,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Créer une nouvelle demande',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ===================== NAVIGATION GRID =====================
  Widget _buildNavigationGrid() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      child: Column(
        children: [
          // Ligne 1 : Familles + Professeurs | Suivi des missions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildNavCard(
                      'Familles',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminFamiliesListScreen(),
                          ),
                        );
                      },
                      height: 50,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(25),
                        topRight: Radius.circular(25),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildNavCard(
                      'Professeurs',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminProfessorsListScreen(),
                          ),
                        );
                      },
                      height: 50,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(25),
                        bottomRight: Radius.circular(25),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildNavCardWithBadge(
                  'Suivi des\nmissions',
                  () => Navigator.pushNamed(context, '/admin/missions'),
                  height: 110,
                  // Badge : missions en attente d'attribution
                  badgeStream: FirebaseFirestore.instance
                      .collection('missions')
                      .where('statut', isEqualTo: 'en_attente')
                      .snapshots(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Ligne 2 : Suivi des finances | Autorisation et activités
          Row(
            children: [
              Expanded(
                child: _buildNavCard(
                  'Suivi des\nfinances',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminPaymentsScreen(),
                      ),
                    );
                  },
                  height: 110,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildNavCardWithBadge(
                  'Autorisation et\nactivités',
                  () {
                    Navigator.pushNamed(context, '/admin/utilisateurs');
                  },
                  height: 110,
                  // Badge : utilisateurs avec profilComplet = false
                  badgeStream: FirebaseFirestore.instance
                      .collection('users')
                      .where('profilComplet', isEqualTo: false)
                      .snapshots(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavCard(
    String title,
    VoidCallback onTap, {
    double? height,
    BorderRadius? borderRadius,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border.all(color: AppColors.primaryPurple, width: 2),
          borderRadius: borderRadius ?? BorderRadius.circular(25),
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPurple,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  /// Carte de navigation avec badge de notification Firebase
  Widget _buildNavCardWithBadge(
    String title,
    VoidCallback onTap, {
    double? height,
    BorderRadius? borderRadius,
    Stream<QuerySnapshot>? badgeStream,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: height,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(color: AppColors.primaryPurple, width: 2),
              borderRadius: borderRadius ?? BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryPurple,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (badgeStream != null)
            Positioned(
              top: -8,
              right: -8,
              child: StreamBuilder<QuerySnapshot>(
                stream: badgeStream,
                builder: (context, snap) {
                  final count = snap.data?.docs.length ?? 0;
                  if (count == 0) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count > 99 ? '99+' : count.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ===================== SHIMMER PLACEHOLDER =====================
class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  const _ShimmerBox({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}