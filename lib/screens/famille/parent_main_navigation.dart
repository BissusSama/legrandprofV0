import 'package:flutter/material.dart';
import 'parent_home_screen_new.dart';
import 'mes_enfants_screen.dart'; // ✅ Bon import - version principale
import 'parent_enfants_messages_system.dart' hide MesEnfantsScreen; // ✅ Import correct pour MessagesParentScreen, cache MesEnfantsScreen
import 'parent_profile_screen.dart';

// ============================================================================
// NAVIGATION PRINCIPALE PARENT - AVEC BOTTOM NAV PERSISTANTE
// ============================================================================
class ParentMainNavigation extends StatefulWidget {
  const ParentMainNavigation({Key? key}) : super(key: key);

  @override
  State<ParentMainNavigation> createState() => _ParentMainNavigationState();
}

class _ParentMainNavigationState extends State<ParentMainNavigation> {
  int _currentIndex = 0;

  // Liste des pages
  late final List<Widget> _pages = [
    ParentHomeScreenRealData(), // ✅ Page d'accueil (sans const)
    MesEnfantsScreen(), // ✅ Mes Enfants
    MessagesParentScreen(), // ✅ Messages
    ParentProfileScreen(), // ✅ Profil
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      height: 65,
      decoration: BoxDecoration(
        color: const Color(0xFF6B46C1),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B46C1).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 0, 'Accueil'),
          _buildNavItem(Icons.people, 1, 'Enfants'),
          _buildNavItem(Icons.chat_bubble_outline, 2, 'Messages'),
          _buildNavItem(Icons.person_outline, 3, 'Profil'),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index, String label) {
    bool isActive = _currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 26,
          ),
          const SizedBox(height: 4),
          // Indicateur bleu en dessous
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isActive ? 30 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFF42A5F5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}