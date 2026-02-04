import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final String userRole; // 'famille', 'professeur', 'admin'

  const CustomBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.userRole,
  }) : super(key: key);

  List<BottomNavItem> _getItemsForRole() {
    switch (userRole) {
      case 'famille':
        return [
          BottomNavItem(icon: Icons.home_outlined, label: 'Accueil'),
          BottomNavItem(icon: Icons.people_outline, label: 'Enfants'),
          BottomNavItem(icon: Icons.chat_bubble_outline, label: 'Messages'),
          BottomNavItem(icon: Icons.person_outline, label: 'Profil'),
        ];
      case 'professeur':
        return [
          BottomNavItem(icon: Icons.home_outlined, label: 'Accueil'),
          BottomNavItem(icon: Icons.people_outline, label: 'Missions'),
          BottomNavItem(icon: Icons.chat_bubble_outline, label: 'Messages'),
          BottomNavItem(icon: Icons.person_outline, label: 'Profil'),
        ];
      default:
        return [
          BottomNavItem(icon: Icons.home_outlined, label: 'Accueil'),
          BottomNavItem(icon: Icons.people_outline, label: 'Utilisateurs'),
          BottomNavItem(icon: Icons.chat_bubble_outline, label: 'Messages'),
          BottomNavItem(icon: Icons.settings_outlined, label: 'Paramètres'),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _getItemsForRole();
    
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              items.length,
              (index) => _buildNavItem(
                items[index].icon,
                items[index].label,
                index == currentIndex,
                () => onTap(index),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomNavItem {
  final IconData icon;
  final String label;

  BottomNavItem({required this.icon, required this.label});
}