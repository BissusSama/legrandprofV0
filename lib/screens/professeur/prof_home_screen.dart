import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';
import 'missions_prof_screen.dart';
import 'propositions_screen.dart';
import 'messages_screen.dart';
import 'profil_prof_screen.dart';
import 'ai_coach_screen.dart';

// Helper de carte d'action (style propositions): carte blanche arrondie avec chevron
Widget _buildProfileActionCard(
  BuildContext context, {
  required String title,
  Color? titleColor,
  required VoidCallback onTap,
}) {
  return Container(
    height: 75,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(25),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: titleColor ?? Colors.black,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    ),
  );
}

class ProfHomeScreen extends StatefulWidget {
  const ProfHomeScreen({Key? key}) : super(key: key);

  @override
  State<ProfHomeScreen> createState() => _ProfHomeScreenState();
}

class _ProfHomeScreenState extends State<ProfHomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _positionAnimation;
  double _targetPosition = 0.0;
  double _previousPosition = 0.0;

  // Liste des pages pour chaque onglet (4 onglets maintenant)
  final List<Widget> _pages = [
    const AccueilProfTab(),        // Index 0: Accueil
    const MissionsProfScreen(),    // Index 1: Missions
    const MessagesScreen(),        // Index 2: Messages
    const ProfilTab(),             // Index 3: Profil
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    // Animation de la position horizontale linéaire (0.0 à 1.0)
    _positionAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    
    // Initialiser la position de l'indicateur après le premier frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _previousPosition = _getItemPosition(_currentIndex);
          _targetPosition = _getItemPosition(_currentIndex);
        });
      }
    });
  }

  

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onNavItemTapped(int index) {
    if (_currentIndex != index) {
      _previousPosition = _getItemPosition(_currentIndex);
      _targetPosition = _getItemPosition(index);
      
      setState(() {
        _currentIndex = index;
      });
      
      _animationController.forward(from: 0.0);
    }
  }

  double _getItemPosition(int index) {
    final screenWidth = MediaQuery.of(context).size.width;
    final navBarWidth = screenWidth - 24; // Marges de 20px de chaque côté
    final itemWidth = navBarWidth / 4; // 4 items
    return (itemWidth * index) + (itemWidth / 2) - 15; // Centre de l'item - moitié de la largeur de l'indicateur
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            margin: const EdgeInsets.only(
              left: 12,
              right: 12,
              bottom: 20,
            ),
            height: 75,
        decoration: BoxDecoration(
          color: const Color(0xFF6B4CE6),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6B4CE6).withOpacity(0.4),
              blurRadius: 30,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: const Color(0xFF6B4CE6).withOpacity(0.2),
              blurRadius: 50,
              spreadRadius: 5,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(
                  icon: Icons.home_rounded,
                  index: 0,
                  isSelected: _currentIndex == 0,
                ),
                _buildNavItem(
                  icon: Icons.group,
                  index: 1,
                  isSelected: _currentIndex == 1,
                ),
                _buildNavItem(
                  icon: Icons.chat_bubble_rounded,
                  index: 2,
                  isSelected: _currentIndex == 2,
                  hasNotification: true,
                ),
                _buildNavItem(
                  icon: Icons.person,
                  index: 3,
                  isSelected: _currentIndex == 3,
                ),
              ],
            ),
            // Indicateur animé
            _buildAnimatedIndicator(),
          ],
        ),
          );
        },
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required int index,
    required bool isSelected,
    bool hasNotification = false,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _onNavItemTapped(index),
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 30,
                    color: isSelected 
                        ? const Color(0xFF38B7FF)
                        : Colors.white.withOpacity(0.9),
                  ),
                  if (hasNotification)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF6B4CE6),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIndicator() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        // Interpolation linéaire de la position horizontale
        final currentLeft = _previousPosition + 
            (_targetPosition - _previousPosition) * _positionAnimation.value;
        
        return Positioned(
          left: currentLeft,
          bottom: 0,
          child: Container(
            width: 30,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFF38B7FF),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Page d'accueil du professeur - DESIGN EXACT DE L'IMAGE
class AccueilProfTab extends StatelessWidget {
  const AccueilProfTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: 20.0,
            right: 20.0,
            top: 20.0,
            bottom: 100.0, // Padding pour que le contenu ne soit pas caché par la barre de navigation
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête : Bonjour + Photo avec alignement
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Colonne avec "Bonjour" et "Solde total"
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Bonjour, Daniel',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Solde total cliquable
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/prof/ma-paie');
                            },
                            child: const Row(
                              children: [
                                Text(
                                  'Solde total : 32.800 FCFA',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6B4CE6),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward,
                                  color: Color(0xFF6B4CE6),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Photo alignée avec la colonne (en haut avec "Bonjour" et en bas avec "Solde total")
                    // La hauteur s'ajustera automatiquement grâce à IntrinsicHeight
                    AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(25),
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://i.pravatar.cc/150?img=12',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

              // Encadré avec propositions et nouvelles - Entièrement cliquable
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PropositionsScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: const Color(0xFF6B4CE6),
                      width: 3,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Partie gauche : 32 propositions
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            const Text(
                              '32',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6B4CE6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'propositions de cours',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF6B4CE6),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Icon(
                              Icons.arrow_forward,
                              color: Color(0xFF6B4CE6),
                              size: 30,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 15),

                      // Partie droite : 8 Nouvelles
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 30),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B4CE6),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(40),
                              bottomLeft: Radius.circular(10),
                              bottomRight: Radius.circular(40),
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '8',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Nouvelles',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Bouton "Déclarer mes heures"
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    _showSelectMissionBottomSheet(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B4CE6),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Déclarer mes heures',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Section "Nouvelles missions"
              const Text(
                'Nouvelles missions',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 15),

              // Liste des nouvelles missions (3 missions horizontales)
              Row(
                children: [
                  Expanded(
                    child: _buildMissionCard(
                      initials: 'HT',
                      label: 'Date',
                      name: 'Herman',
                    ),
                  ),
                  Expanded(
                    child: _buildMissionCard(
                      initials: 'AT',
                      label: 'Rapport',
                      name: 'Anaë',
                    ),
                  ),
                  Expanded(
                    child: _buildMissionCard(
                      initials: 'CE',
                      label: 'Programme',
                      name: 'Chloé',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Titre "Prochaine séance"
              const Text(
                'Prochaine séance',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 15),

              // Carte de séance (style cyan/bleu de l'image)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Élève, matière et badge crédit sur la même ligne
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Colonne gauche : Anaë et Mathématiques
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Anaë',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF38B7FF),
                                    ),
                                  ),
                                  Text(
                                    ', 3ème',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Color(0xFF38B7FF),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Mathématiques',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF38B7FF),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Badge crédit restant à droite
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Crédit restant',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.red,
                                  fontStyle: FontStyle.normal,
                                ),
                              ),
                              Text(
                                '2 hrs',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // Adresse
                    const Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Color(0xFF38B7FF),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Biyem assi Lac',
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF38B7FF),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Date et heure
                    const Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Color(0xFF38B7FF),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Lun. 22 Oct. 2025, 17h00-18h30',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF38B7FF),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // Boutons Reprogrammer et Détails
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF38B7FF).withOpacity(0.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Reprogrammer',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF38B7FF),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                final homeState = context.findAncestorStateOfType<_ProfHomeScreenState>();
                                homeState?.setState(() {
                                  homeState._currentIndex = 2;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF38B7FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Détails',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
          
          // Bouton flottant AI Coach en bas à gauche - Design futuriste
          Positioned(
            left: 20,
            bottom: 100,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AiCoachScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF38B7FF), // Cyan
                      Color(0xFF6B4CE6), // Violet
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF38B7FF).withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: const Color(0xFF6B4CE6).withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 0,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icône avec effet de brillance
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Texte avec style moderne
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'AI Coach',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Propulsé par IA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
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

  // Widget pour créer une carte de mission
  Widget _buildMissionCard({
    required String initials,
    required String label,
    required String name,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Conteneur blanc avec initiales bleues et étiquette
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Conteneur blanc principal (100x100px)
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF38B7FF), // Bleu
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            // Étiquette rouge en haut à droite
            Positioned(
              top: -6,
              right: -8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDE2525), // Rouge
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Nom sous le conteneur
        Text(
          name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Afficher le bottom sheet pour sélectionner une mission
  void _showSelectMissionBottomSheet(BuildContext context) {
    // Liste des missions actives (à remplacer par les vraies données)
    final missions = [
      {
        'studentName': 'Anaë',
        'level': '3ème',
        'subject': 'Mathématiques',
        'photoUrl': 'https://i.pravatar.cc/150?img=1',
      },
      {
        'studentName': 'Thomas',
        'level': '1ère',
        'subject': 'Physique-Chimie',
        'photoUrl': 'https://i.pravatar.cc/150?img=2',
      },
      {
        'studentName': 'Chloé',
        'level': '2nde',
        'subject': 'Mathématiques',
        'photoUrl': 'https://i.pravatar.cc/150?img=3',
      },
      {
        'studentName': 'Marie',
        'level': 'Terminale',
        'subject': 'Français',
        'photoUrl': 'https://i.pravatar.cc/150?img=4',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              // Barre de traction
              Container(
                width: 50,
                height: 5,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // Titre
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Sélectionnez une mission',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B4CE6),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Pour quelle mission souhaitez-vous déclarer des heures ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Liste des missions
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  itemCount: missions.length,
                  itemBuilder: (context, index) {
                    final mission = missions[index];
                    return _buildMissionCardForSelection(
                      context,
                      mission,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget pour créer une carte de mission dans le bottom sheet
  Widget _buildMissionCardForSelection(
    BuildContext context,
    Map<String, dynamic> mission,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Fermer le bottom sheet de sélection
        // Petit délai pour une transition fluide
        Future.delayed(const Duration(milliseconds: 200), () {
          _showDeclarerHeuresBottomSheet(
            context,
            mission['studentName'],
            mission['subject'],
            mission['level'],
          );
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Photo de l'élève
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(18),
                image: DecorationImage(
                  image: NetworkImage(mission['photoUrl']),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Informations
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        mission['studentName'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        mission['level'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mission['subject'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B4CE6),
                    ),
                  ),
                ],
              ),
            ),

            // Icône flèche
            const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF6B4CE6),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // Afficher le bottom sheet pour déclarer les heures
  void _showDeclarerHeuresBottomSheet(
    BuildContext context,
    String studentName,
    String level,
    String subject,
  ) {
    // Date et heure par défaut
    final now = DateTime.now();
    DateTime selectedDate = DateTime(now.year, now.month, now.day);
    TimeOfDay selectedTime = TimeOfDay(
      hour: now.hour - 2 >= 0 ? now.hour - 2 : now.hour + 22,
      minute: now.minute,
    );

    String duree = '2 heures';
    final TextEditingController rapportController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            String getMonthName(int month) {
              final months = [
                'Janvier',
                'Février',
                'Mars',
                'Avril',
                'Mai',
                'Juin',
                'Juillet',
                'Août',
                'Septembre',
                'Octobre',
                'Novembre',
                'Décembre'
              ];
              return months[month - 1];
            }

            String formatDate(DateTime date) {
              return '${date.day.toString().padLeft(2, '0')} ${getMonthName(date.month)} ${date.year}';
            }

            String formatTime(TimeOfDay time) {
              return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Barre de traction
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Titre avec nom de l'élève et matière
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'Rapport de séance',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B4CE6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pour $studentName, $subject, $level', 
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Séance du :
                    const Text(
                      'Séance du :',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Date et heure
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: now,
                                initialEntryMode: DatePickerEntryMode.input,
                                locale: const Locale('fr', 'FR'),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: const ColorScheme.light(
                                        primary: Color(0xFF6B4CE6),
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFF6B4CE6),
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatDate(selectedDate),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B4CE6),
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    color: Color(0xFF6B4CE6),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: () async {
                              final TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: selectedTime,
                                initialEntryMode: TimePickerEntryMode.input,
                                builder: (context, child) {
                                  return Localizations.override(
                                    context: context,
                                    locale: const Locale('fr', 'FR'),
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        colorScheme: const ColorScheme.light(
                                          primary: Color(0xFF6B4CE6),
                                        ),
                                      ),
                                      child: MediaQuery(
                                        data: MediaQuery.of(context).copyWith(
                                          alwaysUse24HourFormat: true,
                                        ),
                                        child: child!,
                                      ),
                                    ),
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedTime = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFF6B4CE6),
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatTime(selectedTime),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B4CE6),
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    color: Color(0xFF6B4CE6),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Durée
                    const Text(
                      'Durée :',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: ['1 heure', '1h30', '2 heures', '2h30', '3 heures']
                          .map((d) => ChoiceChip(
                                label: Text(d),
                                selected: duree == d,
                                onSelected: (selected) {
                                  setState(() {
                                    duree = d;
                                  });
                                },
                                selectedColor: const Color(0xFF6B4CE6),
                                backgroundColor: const Color(0xFFF4EFFF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                labelStyle: TextStyle(
                                  color: duree == d
                                      ? Colors.white
                                      : Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ))
                          .toList(),
                    ),

                    const SizedBox(height: 20),

                    // Rapport
                    const Text(
                      'Rapport de séance :',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: rapportController,
                      maxLines: 7,
                      decoration: InputDecoration(
                        hintText: 'Rédigez ici le rapport de votre séance de cours. Dites ce que vous avez fait pendant la séance, et décrivez la progression de l\'élève. Vous pouvez aussi faire des remarques sur le comportement de l\'élève (distrait, exercice compliqué, mal compris...). Précisez aussi quand l\'élève fait des progrès.',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Color(0xFF6B4CE6),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: const Color(0xFF6B4CE6),
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Bouton valider
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          // Validation et envoi
                          Navigator.pop(context);
                          SnackBarHelper.showSuccess(
                            context,
                            message: 'Séance déclarée pour $studentName',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B4CE6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Valider la déclaration',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// Widget Profil - DESIGN EXACT DE L'IMAGE
class ProfilTab extends StatefulWidget {
  const ProfilTab({Key? key}) : super(key: key);

  @override
  State<ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<ProfilTab> {
  String _profileImageUrl = 'https://via.placeholder.com/150';

  // Fonction pour changer la photo de profil
  // Ajoutez cet import en haut du fichier

// Dans la classe _ProfilTabState
Future<void> _changeProfilePhoto() async {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Modifier la photo de profil',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Fonctionnalité de sélection d\'image à intégrer avec image_picker',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Annuler',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Sélection d'image
              final ImagePicker picker = ImagePicker();
              try {
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 512,
                  maxHeight: 512,
                  imageQuality: 85,
                );
                
                if (image != null) {
                  setState(() {
                    _profileImageUrl = image.path;
                  });
                  
                  // TODO: Upload vers serveur
                  SnackBarHelper.showSuccess(
                    context,
                    message: 'Photo de profil modifiée !',
                  );
                }
              } catch (e) {
                SnackBarHelper.showError(
                  context,
                  message: 'Erreur: $e',
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B4CE6),
            ),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // Retour à l'accueil
            final homeState = context.findAncestorStateOfType<_ProfHomeScreenState>();
            homeState?.setState(() {
              homeState._currentIndex = 0;
            });
          },
        ),
        title: const Text(
          'Daniel TOUKEA',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black),
            onPressed: () {
              // Ouvrir les paramètres ou modifier profil
              Navigator.pushNamed(context, '/prof/modifier-profil');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          bottom: 100.0, // Padding pour que le contenu ne soit pas caché par la barre de navigation
        ),
        child: Column(
          children: [

            // Bloc profil: Stack contenant le container blanc et la ligne (settings + Mon profil)
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Container blanc plein largeur, collé à l'entête
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 25),
                  padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 60), // 60px sous la stack (photo+badge)
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Stack photo carrée 130x130 + badge Prof aligné en bas
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          // Photo de profil cliquable (carré 130x130, radius 50, marge basse 16)
                          GestureDetector(
                            onTap: _changeProfilePhoto,
                            child: Container(
                              width: 150,
                              height: 150,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(50),
                                image: DecorationImage(
                                  image: NetworkImage(_profileImageUrl),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),

                          // Badge "Prof" en bas
                          Positioned(
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF60A5FA),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                              child: const Text(
                                'Prof',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          // Icône bleue (édition) en haut à droite
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _changeProfilePhoto,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF38B7FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Ligne Mon profil alignée en bas
                Positioned(
                  left: 50,
                  right: 50,
                  bottom: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ProfilProfScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B4CE6),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Mon profil',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Bloc "Depuis le 12 mai 2024" + statistiques (design image)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(left: 12.0, right: 12.0, top: 16.0, bottom: 16.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Depuis le 12 mai 2024',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Carte 1: Notes et avis
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/prof/notes-avis');
                          },
                          child: Container(
                            height: 120,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                                bottomLeft: Radius.circular(40),
                                bottomRight: Radius.circular(10),
                              ) ,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // étoiles (4 pleines, 1 contour) violettes
                                Row(
                                  children: const [
                                    Icon(Icons.star, color: Color(0xFF6B4CE6), size: 16),
                                    Icon(Icons.star, color: Color(0xFF6B4CE6), size: 16),
                                    Icon(Icons.star, color: Color(0xFF6B4CE6), size: 16),
                                    Icon(Icons.star, color: Color(0xFF6B4CE6), size: 16),
                                    Icon(Icons.star_border, color: Color(0xFF6B4CE6), size: 16),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                RichText(
                                  textAlign: TextAlign.center,
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '56 ',
                                        style: TextStyle(
                                          color: Color(0xFF6B4CE6),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Notes et\navis',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Carte 2: Missions effectuées
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            final homeState = context.findAncestorStateOfType<_ProfHomeScreenState>();
                            homeState?.setState(() {
                              homeState._currentIndex = 1;
                            });
                          },
                          child: Container(
                            height: 120,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  '16',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Missions',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Carte 3: Heures effectuées
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/prof/remuneration');
                          },
                          child: Container(
                            height: 120,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                                bottomLeft: Radius.circular(10),
                                bottomRight: Radius.circular(40),
                              ) ,
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  '422,5',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Hrs de cours',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Cartes d'actions 
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 12.0),
              child: Column(
                children: [
                  _buildProfileActionCard(
                    context,
                    title: 'Ma paie',
                    onTap: () {
                      Navigator.pushNamed(context, '/prof/ma-paie');
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildProfileActionCard(
                    context,
                    title: 'Ressources',
                    onTap: () {
                      Navigator.pushNamed(context, '/prof/ressources');
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildProfileActionCard(
                    context,
                    title: 'Noter l\'application',
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          title: const Text('Noter l\'application'),
                          content: const Text('Merci de votre soutien ! La page d\'évaluation sera bientôt disponible.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Fermer'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildProfileActionCard(
                    context,
                    title: 'Se déconnecter',
                    titleColor: Colors.red,
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Menu du profil (bottom sheet)
  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Barre du haut
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Mon profil',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // Options du menu
              _buildBottomSheetOption(
                context,
                'Matières enseignées',
                Icons.book,
                const Color(0xFF6B46C1),
                () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/prof/matieres');
                },
              ),

              _buildBottomSheetOption(
                context,
                'Modifier mes informations',
                Icons.edit,
                const Color(0xFF3B82F6),
                () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/prof/modifier-profil');
                },
              ),

              _buildBottomSheetOption(
                context,
                'Rémunération',
                Icons.monetization_on,
                const Color(0xFFF59E0B),
                () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/prof/remuneration');
                },
              ),

              _buildBottomSheetOption(
                context,
                'Notes et avis',
                Icons.star,
                const Color(0xFFEC4899),
                () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/prof/notes-avis');
                },
              ),

              const SizedBox(height: 10),

              // Bouton déconnexion
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Se déconnecter',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetOption(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}