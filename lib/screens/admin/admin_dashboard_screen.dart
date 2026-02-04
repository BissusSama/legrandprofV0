import 'package:flutter/material.dart';

import 'admin_dashboard_improved_screen.dart';

/// Point d'entrée principal du tableau de bord administrateur.
///
/// Cette classe enveloppe `AdminDashboardImprovedScreen` afin de conserver
/// la compatibilité avec les anciennes routes (`/admin`) et les imports
/// historiques (`admin_dashboard_screen.dart`).
class AdminDashboardScreen extends StatelessWidget {
  final String adminName;
  final String adminRole;
  final bool isSuperAdmin;

  const AdminDashboardScreen({
    Key? key,
    this.adminName = 'Carmen',
    this.adminRole = 'Administrateur',
    this.isSuperAdmin = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AdminDashboardImprovedScreen(
      adminName: adminName,
      adminRole: adminRole,
      isSuperAdmin: isSuperAdmin,
    );
  }
}

