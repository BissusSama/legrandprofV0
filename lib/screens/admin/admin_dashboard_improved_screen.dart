// 📍 Emplacement : lib/screens/admin/admin_dashboard_improved_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'admin_families_list_screen.dart';
import 'admin_professors_list_screen.dart';
import 'admin_missions_list_screen.dart';
import 'admin_payments_screen.dart';
import 'gestion_demandes_screen.dart';
import 'admin_panel_screen.dart';

class AdminDashboardImprovedScreen extends StatefulWidget {
  final String adminName;
  final String adminRole;
  final bool isSuperAdmin;

  const AdminDashboardImprovedScreen({
    Key? key,
    required this.adminName,
    required this.adminRole,
    this.isSuperAdmin = false,
  }) : super(key: key);

  @override
  State<AdminDashboardImprovedScreen> createState() =>
      _AdminDashboardImprovedScreenState();
}

class _AdminDashboardImprovedScreenState
    extends State<AdminDashboardImprovedScreen> with SingleTickerProviderStateMixin {
  String _selectedPeriod = 'une semaine';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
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
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Icône en fonction du rôle
  IconData _getIconForRole() {
    final role = widget.adminRole.toLowerCase();
    if (widget.isSuperAdmin || role.contains('super')) {
      return Icons.admin_panel_settings;
    } else if (role.contains('admin')) {
      return Icons.manage_accounts;
    } else if (role.contains('gestionnaire')) {
      return Icons.business_center;
    } else if (role.contains('coordinateur')) {
      return Icons.supervisor_account;
    } else {
      return Icons.person;
    }
  }

  // Données dynamiques selon la période
  Map<String, dynamic> _getStatsForPeriod() {
    switch (_selectedPeriod) {
      case 'un jour':
        return {
          'missions': '8',
          'entrees': '1,2M',
          'heures': '156',
        };
      case 'une semaine':
        return {
          'missions': '52',
          'entrees': '10,3M',
          'heures': '1,2K',
        };
      case 'un mois':
        return {
          'missions': '218',
          'entrees': '45,7M',
          'heures': '5,8K',
        };
      default:
        return {
          'missions': '52',
          'entrees': '10,3M',
          'heures': '1,2K',
        };
    }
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
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Header avec dégradé
                      _buildHeader(),
                      
                      // Stats principales (3 cartes)
                      _buildMainStats(),
                      
                      // Sélecteur de période
                      _buildPeriodSelector(),
                      
                      // Stats secondaires (3 cartes)
                      _buildSecondaryStats(),
                      
                      // Bouton Créer une nouvelle demande
                      _buildCreateRequestButton(),
                      
                      // Spacer pour pousser la navigation en bas
                      const Spacer(),
                      
                      // Navigation Cards (Grid 2x3)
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

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
      ),
      padding: const EdgeInsets.all(20),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Colonne avec "Bonjour" et rôle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Bonjour, ${widget.adminName}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    widget.adminRole,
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
            // Photo/Avatar aligné avec la colonne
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
                child: _buildStatCard(
                  '12',
                  'Demandes en cours',
                  color: AppColors.error,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(10),
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                '321',
                'Missions actives',
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                '232',
                'Élèves suivis',
                color: AppColors.textDark,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(40),
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(40),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, {required Color color, BorderRadius? borderRadius}) {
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
          FittedBox(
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

  Widget _buildPeriodSelector() {
    // Cette fonction n'est plus utilisée car le sélecteur est maintenant intégré dans _buildSecondaryStats
    return const SizedBox.shrink();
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

  Widget _buildSecondaryStats() {
    final stats = _getStatsForPeriod();
    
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
          // Sélecteur de période intégré
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'il y\'a : ',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textDark,
                ),
              ),
              _buildPeriodChip('un jour', _selectedPeriod == 'un jour'),
              const SizedBox(width: 1),
              _buildPeriodChip('une semaine', _selectedPeriod == 'une semaine'),
              const SizedBox(width: 1),
              _buildPeriodChip('un mois', _selectedPeriod == 'un mois'),
            ],
          ),
          const SizedBox(height: 10),
          // Les 3 cartes de statistiques avec animation
          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildSecondaryStatCard(
                        stats['missions']!,
                        'Nouvelles missions',
                        color: AppColors.primaryPurple,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSecondaryStatCard(
                        stats['entrees']!,
                        'Entrées (FCFA)',
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSecondaryStatCard(
                        stats['heures']!,
                        'Hrs de cours effectuées',
                        color: AppColors.textDark,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                          bottomLeft: Radius.circular(10),
                          bottomRight: Radius.circular(40),
                        ),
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

  Widget _buildSecondaryStatCard(String value, String label,
      {required Color color, BorderRadius? borderRadius}) {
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
          FittedBox(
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

  Widget _buildCreateRequestButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            // TODO: Naviguer vers création de demande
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

  Widget _buildNavigationGrid() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      child: Column(
        children: [
          // Ligne 1: Colonne(Familles + Professeurs) + Suivi des missions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Colonne gauche: Familles + Professeurs
              Expanded(
                child: Column(
                  children: [
                    _buildNavCard(
                      'Familles',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminFamiliesListScreen(),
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
                            builder: (context) => const AdminProfessorsListScreen(),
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
              // Suivi des missions (grand, à droite)
              Expanded(
                child: _buildNavCard(
                  'Suivi des\nmissions',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminMissionsListScreen(),
                      ),
                    );
                  },
                  height: 110,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Ligne 2: Suivi des finances + Autorisation et activités
          Row(
            children: [
              Expanded(
                child: _buildNavCard(
                  'Suivi des\nfinances',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminPaymentsScreen(),
                      ),
                    );
                  },
                  height: 110,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildNavCard(
                  'Autorisation et\nactivités',
                  () {
                    // TODO: Navigation
                  },
                  height: 110,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavCard(String title, VoidCallback onTap, {double? height, BorderRadius? borderRadius}) {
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
}