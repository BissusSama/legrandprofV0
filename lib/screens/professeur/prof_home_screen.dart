import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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

class _ProfHomeScreenState extends State<ProfHomeScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _positionAnimation;
  double _targetPosition = 0.0;
  double _previousPosition = 0.0;

  final List<Widget> _pages = [
    const _AccueilProfTab(),
    const MissionsProfScreen(),
    const MessagesScreen(),
    const ProfilTab(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _positionAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);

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
    final navBarWidth = screenWidth - 24;
    final itemWidth = navBarWidth / 4;
    return (itemWidth * index) + (itemWidth / 2) - 15;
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
                        isSelected: _currentIndex == 0),
                    _buildNavItem(
                        icon: Icons.group,
                        index: 1,
                        isSelected: _currentIndex == 1),
                    _buildNavItem(
                        icon: Icons.chat_bubble_rounded,
                        index: 2,
                        isSelected: _currentIndex == 2,
                        hasNotification: true),
                    _buildNavItem(
                        icon: Icons.person,
                        index: 3,
                        isSelected: _currentIndex == 3),
                  ],
                ),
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
        final currentLeft = _previousPosition +
            (_targetPosition - _previousPosition) *
                _positionAnimation.value;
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

// ─── Page d'accueil ──────────────────────────────────────────────────────────

class _AccueilProfTab extends StatelessWidget {
  const _AccueilProfTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFE8E5F5),
        body: Center(child: Text('Non connecté')),
      );
    }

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
                bottom: 100.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── En-tête : Bonjour + Photo ────────────────────────────
                  _HeaderSection(uid: uid),

                  const SizedBox(height: 30),

                  // ── Encadré propositions ─────────────────────────────────
                  _PropositionsBox(uid: uid),

                  const SizedBox(height: 16),

                  // ── Bouton Déclarer mes heures ───────────────────────────
                  _DeclarerHeuresButton(uid: uid),

                  const SizedBox(height: 30),

                  // ── Nouvelles missions ───────────────────────────────────
                  const Text(
                    'Nouvelles missions',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _NouvellesMissions(uid: uid),

                  const SizedBox(height: 30),

                  // ── Prochaine séance ─────────────────────────────────────
                  const Text(
                    'Prochaine séance',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _ProchaineSeance(uid: uid),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // ── Bouton AI Coach flottant ─────────────────────────────────────
          Positioned(
            left: 20,
            bottom: 100,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AiCoachScreen()),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF38B7FF), Color(0xFF6B4CE6)],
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
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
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
}

// ─── En-tête : Bonjour + solde + photo ──────────────────────────────────────

class _HeaderSection extends StatelessWidget {
  final String uid;
  const _HeaderSection({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, snap) {
        final data =
            snap.hasData && snap.data!.exists ? snap.data!.data() as Map<String, dynamic> : {};
        final prenom = data['prenom'] ?? data['nom'] ?? 'Professeur';
        final solde = data['solde'];
        final soldeStr = solde != null
            ? '${_formatNumber(solde)} FCFA'
            : '—';
        final photoUrl = data['photoUrl'] as String?;

        return IntrinsicHeight(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Bonjour, $prenom',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/prof/ma-paie'),
                      child: Row(
                        children: [
                          Text(
                            'Solde total : $soldeStr',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B4CE6),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward,
                              color: Color(0xFF6B4CE6), size: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(25),
                    image: photoUrl != null
                        ? DecorationImage(
                            image: NetworkImage(photoUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: photoUrl == null
                      ? const Icon(Icons.person, size: 40, color: Colors.grey)
                      : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatNumber(dynamic n) {
    final num value = n is num ? n : num.tryParse(n.toString()) ?? 0;
    return value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
        );
  }
}

// ─── Encadré propositions ────────────────────────────────────────────────────

class _PropositionsBox extends StatelessWidget {
  final String uid;
  const _PropositionsBox({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('demandes')
          .where('statut', isEqualTo: 'en_attente')
          .snapshots(),
      builder: (context, snap) {
        final total =
            snap.hasData ? snap.data!.docs.length : 0;

        // Nouvelles = créées dans les 7 derniers jours
        int nouvelles = 0;
        if (snap.hasData) {
          final cutoff = Timestamp.fromDate(
              DateTime.now().subtract(const Duration(days: 7)));
          nouvelles = snap.data!.docs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            final createdAt = data['createdAt'] as Timestamp?;
            return createdAt != null && createdAt.compareTo(cutoff) > 0;
          }).length;
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const PropositionsScreen()),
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
                // Partie gauche : total propositions
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Text(
                        '$total',
                        style: const TextStyle(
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
                      const Icon(Icons.arrow_forward,
                          color: Color(0xFF6B4CE6), size: 30),
                    ],
                  ),
                ),

                const SizedBox(width: 15),

                // Partie droite : nouvelles
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    decoration: const BoxDecoration(
                      color: Color(0xFF6B4CE6),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(40),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$nouvelles',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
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
        );
      },
    );
  }
}

// ─── Bouton Déclarer mes heures ──────────────────────────────────────────────

class _DeclarerHeuresButton extends StatelessWidget {
  final String uid;
  const _DeclarerHeuresButton({required this.uid});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () => _showSelectMissionBottomSheet(context, uid),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B4CE6),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          elevation: 0,
        ),
        child: const Text(
          'Déclarer mes heures',
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  void _showSelectMissionBottomSheet(BuildContext context, String uid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 5,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Sélectionnez une mission',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B4CE6)),
                ),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Pour quelle mission souhaitez-vous déclarer des heures ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('missions')
                      .where('professeurId', isEqualTo: uid)
                      .where('statut',
                          whereIn: ['en_cours', 'traitement'])
                      .snapshots(),
                  builder: (ctx2, snap) {
                    if (!snap.hasData || snap.data!.docs.isEmpty) {
                      return const Center(
                          child: Text('Aucune mission active'));
                    }
                    return ListView.builder(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20.0),
                      itemCount: snap.data!.docs.length,
                      itemBuilder: (ctx3, i) {
                        final doc = snap.data!.docs[i];
                        final data =
                            doc.data() as Map<String, dynamic>;
                        return _MissionSelectionCard(
                          missionId: doc.id,
                          data: data,
                          onTap: (missionId, studentName, subject, level) {
                            Navigator.pop(ctx);
                            Future.delayed(
                                const Duration(milliseconds: 200), () {
                              _showDeclarerHeuresBottomSheet(
                                context,
                                missionId,
                                studentName,
                                subject,
                                level,
                              );
                            });
                          },
                        );
                      },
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

  void _showDeclarerHeuresBottomSheet(
    BuildContext context,
    String missionId,
    String studentName,
    String subject,
    String level,
  ) {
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
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setStateBS) {
            String getMonthName(int month) {
              const months = [
                'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
                'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
              ];
              return months[month - 1];
            }

            String formatDate(DateTime date) =>
                '${date.day.toString().padLeft(2, '0')} ${getMonthName(date.month)} ${date.year}';

            String formatTime(TimeOfDay time) =>
                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

            double durationToHours(String d) {
              switch (d) {
                case '1 heure': return 1.0;
                case '1h30': return 1.5;
                case '2 heures': return 2.0;
                case '2h30': return 2.5;
                case '3 heures': return 3.0;
                default: return 1.0;
              }
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (ctx3, scrollController) {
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
                    padding:
                        const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 50,
                            height: 5,
                            margin: const EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        Center(
                          child: Column(
                            children: [
                              const Text(
                                'Rapport de séance',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6B4CE6)),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Pour $studentName, $subject, $level',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text('Séance du :',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: GestureDetector(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: ctx2,
                                    initialDate: selectedDate,
                                    firstDate: DateTime(2020),
                                    lastDate: now,
                                    initialEntryMode:
                                        DatePickerEntryMode.input,
                                    locale: const Locale('fr', 'FR'),
                                    builder: (c, child) => Theme(
                                      data: Theme.of(c).copyWith(
                                        colorScheme:
                                            const ColorScheme.light(
                                                primary:
                                                    Color(0xFF6B4CE6)),
                                      ),
                                      child: child!,
                                    ),
                                  );
                                  if (picked != null) {
                                    setStateBS(
                                        () => selectedDate = picked);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 15),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(0xFF6B4CE6),
                                        width: 2),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          formatDate(selectedDate),
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF6B4CE6)),
                                        ),
                                      ),
                                      const Icon(Icons.arrow_drop_down,
                                          color: Color(0xFF6B4CE6)),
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
                                  final picked = await showTimePicker(
                                    context: ctx2,
                                    initialTime: selectedTime,
                                    initialEntryMode:
                                        TimePickerEntryMode.input,
                                    builder: (c, child) =>
                                        Localizations.override(
                                      context: c,
                                      locale:
                                          const Locale('fr', 'FR'),
                                      child: Theme(
                                        data: Theme.of(c).copyWith(
                                          colorScheme:
                                              const ColorScheme.light(
                                                  primary: Color(
                                                      0xFF6B4CE6)),
                                        ),
                                        child: MediaQuery(
                                          data: MediaQuery.of(c)
                                              .copyWith(
                                                  alwaysUse24HourFormat:
                                                      true),
                                          child: child!,
                                        ),
                                      ),
                                    ),
                                  );
                                  if (picked != null) {
                                    setStateBS(
                                        () => selectedTime = picked);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 15),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(0xFF6B4CE6),
                                        width: 2),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          formatTime(selectedTime),
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF6B4CE6)),
                                        ),
                                      ),
                                      const Icon(Icons.arrow_drop_down,
                                          color: Color(0xFF6B4CE6)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text('Durée :',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            '1 heure', '1h30', '2 heures', '2h30', '3 heures'
                          ]
                              .map((d) => ChoiceChip(
                                    label: Text(d),
                                    selected: duree == d,
                                    onSelected: (selected) {
                                      setStateBS(() => duree = d);
                                    },
                                    selectedColor:
                                        const Color(0xFF6B4CE6),
                                    backgroundColor:
                                        const Color(0xFFF4EFFF),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    labelStyle: TextStyle(
                                      color: duree == d
                                          ? Colors.white
                                          : Colors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 8),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        const Text('Rapport de séance :',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: rapportController,
                          maxLines: 7,
                          decoration: InputDecoration(
                            hintText:
                                'Rédigez ici le rapport de votre séance de cours...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: const BorderSide(
                                  color: Color(0xFF6B4CE6), width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: const BorderSide(
                                  color: Color(0xFF6B4CE6), width: 2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (rapportController.text.trim().isEmpty) {
                                SnackBarHelper.showError(ctx2,
                                    message:
                                        'Veuillez rédiger un rapport');
                                return;
                              }
                              try {
                                final profUid = FirebaseAuth
                                    .instance.currentUser?.uid;
                                final seanceDate = DateTime(
                                  selectedDate.year,
                                  selectedDate.month,
                                  selectedDate.day,
                                  selectedTime.hour,
                                  selectedTime.minute,
                                );
                                final dureeH =
                                    durationToHours(duree);
                                final batch = FirebaseFirestore
                                    .instance
                                    .batch();
                                final seanceRef = FirebaseFirestore
                                    .instance
                                    .collection('seances')
                                    .doc();
                                batch.set(seanceRef, {
                                  'missionId': missionId,
                                  'professeurId': profUid,
                                  'date': Timestamp.fromDate(seanceDate),
                                  'duree': duree,
                                  'dureeHeures': dureeH,
                                  'rapport': rapportController.text.trim(),
                                  'statut': 'en_attente',
                                  'createdAt':
                                      FieldValue.serverTimestamp(),
                                });
                                final missionRef = FirebaseFirestore
                                    .instance
                                    .collection('missions')
                                    .doc(missionId);
                                batch.update(missionRef, {
                                  'heuresEffectuees':
                                      FieldValue.increment(dureeH),
                                });
                                await batch.commit();
                                Navigator.pop(ctx2);
                                SnackBarHelper.showSuccess(
                                  context,
                                  message:
                                      'Séance déclarée pour $studentName',
                                );
                              } catch (e) {
                                SnackBarHelper.showError(ctx2,
                                    message: 'Erreur : $e');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6B4CE6),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(25)),
                            ),
                            child: const Text(
                              'Valider la déclaration',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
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

// ─── Carte dans le bottom sheet de sélection ────────────────────────────────

class _MissionSelectionCard extends StatelessWidget {
  final String missionId;
  final Map<String, dynamic> data;
  final Function(String, String, String, String) onTap;

  const _MissionSelectionCard({
    required this.missionId,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final eleveId = data['eleveId'] as String?;

    return FutureBuilder<DocumentSnapshot?>(
      future: eleveId != null
          ? FirebaseFirestore.instance
              .collection('eleves')
              .doc(eleveId)
              .get()
          : Future.value(null),
      builder: (context, snap) {
        String studentName = data['prenomEleve'] ?? '—';
        String level = data['niveauEleve'] ?? '';
        String subject = data['matiere'] ?? '';
        String? photoUrl;

        if (snap.hasData && snap.data != null && snap.data!.exists) {
          final e = snap.data!.data() as Map<String, dynamic>;
          studentName = e['prenom'] ?? studentName;
          level = e['niveau'] ?? level;
          photoUrl = e['photoUrl'];
        }

        return GestureDetector(
          onTap: () => onTap(missionId, studentName, subject, level),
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
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(18),
                    image: photoUrl != null
                        ? DecorationImage(
                            image: NetworkImage(photoUrl),
                            fit: BoxFit.cover)
                        : null,
                  ),
                  child: photoUrl == null
                      ? const Icon(Icons.person,
                          size: 24, color: Colors.grey)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            studentName,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            level,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subject,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B4CE6)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    color: Color(0xFF6B4CE6), size: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Nouvelles missions (cards horizontales) ─────────────────────────────────

class _NouvellesMissions extends StatelessWidget {
  final String uid;
  const _NouvellesMissions({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('missions')
          .where('professeurId', isEqualTo: uid)
          .where('statut', whereIn: ['en_cours', 'traitement'])
          .limit(3)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return const SizedBox(
            height: 120,
            child: Center(
                child: Text('Aucune mission',
                    style: TextStyle(color: Colors.grey))),
          );
        }

        final docs = snap.data!.docs;

        return Row(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final eleveId = data['eleveId'] as String?;

            return Expanded(
              child: FutureBuilder<DocumentSnapshot?>(
                future: eleveId != null
                    ? FirebaseFirestore.instance
                        .collection('eleves')
                        .doc(eleveId)
                        .get()
                    : Future.value(null),
                builder: (context, snap2) {
                  String prenom =
                      data['prenomEleve'] ?? '—';
                  String initials = '??';

                  if (snap2.hasData &&
                      snap2.data != null &&
                      snap2.data!.exists) {
                    final e = snap2.data!.data()
                        as Map<String, dynamic>;
                    prenom = e['prenom'] ?? prenom;
                  }

                  if (prenom.length >= 2) {
                    initials = prenom
                        .substring(0, 2)
                        .toUpperCase();
                  } else if (prenom.isNotEmpty) {
                    initials = prenom[0].toUpperCase();
                  }

                  // Label : statut simplifié
                  final statut = data['statut'] ?? '';
                  String label = statut == 'traitement'
                      ? 'Traitement'
                      : 'En cours';

                  return _buildMissionCard(
                    initials: initials,
                    label: label,
                    name: prenom,
                  );
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMissionCard({
    required String initials,
    required String label,
    required String name,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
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
                    color: Color(0xFF38B7FF),
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -6,
              right: -8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDE2525),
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
}

// ─── Prochaine séance ────────────────────────────────────────────────────────

class _ProchaineSeance extends StatelessWidget {
  final String uid;
  const _ProchaineSeance({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('seances')
          .where('professeurId', isEqualTo: uid)
          .where('statut', isEqualTo: 'validée')
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
          .orderBy('date')
          .limit(1)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Center(
              child: Text(
                'Aucune séance prochaine planifiée',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          );
        }

        final seanceDoc = snap.data!.docs.first;
        final seance = seanceDoc.data() as Map<String, dynamic>;
        final missionId = seance['missionId'] as String?;

        return FutureBuilder<DocumentSnapshot?>(
          future: missionId != null
              ? FirebaseFirestore.instance
                  .collection('missions')
                  .doc(missionId)
                  .get()
              : Future.value(null),
          builder: (context, mSnap) {
            String studentName = '—';
            String level = '';
            String subject = '';
            String lieu = seance['lieu'] ?? '';
            String creditStr = '';

            if (mSnap.hasData &&
                mSnap.data != null &&
                mSnap.data!.exists) {
              final m = mSnap.data!.data() as Map<String, dynamic>;
              studentName = m['prenomEleve'] ?? studentName;
              level = m['niveauEleve'] ?? '';
              subject = m['matiere'] ?? '';
              lieu = m['lieu'] ?? lieu;
              final credit = m['creditHeures'];
              if (credit != null) {
                creditStr = '${credit} hrs';
              }
            }

            // Date et heure depuis Timestamp
            final dateTs = seance['date'] as Timestamp?;
            String dateStr = '—';
            if (dateTs != null) {
              final d = dateTs.toDate();
              const jours = [
                'Lun.', 'Mar.', 'Mer.', 'Jeu.', 'Ven.', 'Sam.', 'Dim.'
              ];
              const mois = [
                'Jan.', 'Fév.', 'Mar.', 'Avr.', 'Mai', 'Juin',
                'Juil.', 'Août', 'Sep.', 'Oct.', 'Nov.', 'Déc.'
              ];
              dateStr =
                  '${jours[d.weekday - 1]} ${d.day} ${mois[d.month - 1]} ${d.year}, '
                  '${d.hour.toString().padLeft(2, '0')}h${d.minute.toString().padLeft(2, '0')}';
            }

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  studentName,
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF38B7FF)),
                                ),
                                if (level.isNotEmpty)
                                  Text(
                                    ', $level',
                                    style: const TextStyle(
                                        fontSize: 18,
                                        color: Color(0xFF38B7FF)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subject,
                              style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF38B7FF)),
                            ),
                          ],
                        ),
                      ),
                      if (creditStr.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Crédit restant',
                                style: TextStyle(
                                    fontSize: 16, color: Colors.red),
                              ),
                              Text(
                                creditStr,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  if (lieu.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Color(0xFF38B7FF), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          lieu,
                          style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF38B7FF),
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: Color(0xFF38B7FF), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dateStr,
                          style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF38B7FF),
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF38B7FF)
                                  .withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(25)),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Reprogrammer',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF38B7FF)),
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
                              final homeState = context
                                  .findAncestorStateOfType<
                                      _ProfHomeScreenState>();
                              homeState?.setState(() {
                                homeState._currentIndex = 2;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF38B7FF),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(25)),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Détails',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ─── Onglet Profil (IDENTIQUE à l'original) ──────────────────────────────────

class ProfilTab extends StatefulWidget {
  const ProfilTab({Key? key}) : super(key: key);

  @override
  State<ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<ProfilTab> {
  String _profileImageUrl = 'https://via.placeholder.com/150';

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
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Fonctionnalité de sélection d\'image à intégrer avec image_picker',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('Annuler', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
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
                    SnackBarHelper.showSuccess(context,
                        message: 'Photo de profil modifiée !');
                  }
                } catch (e) {
                  SnackBarHelper.showError(context, message: 'Erreur: $e');
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B4CE6)),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            final homeState =
                context.findAncestorStateOfType<_ProfHomeScreenState>();
            homeState?.setState(() {
              homeState._currentIndex = 0;
            });
          },
        ),
        title: StreamBuilder<DocumentSnapshot>(
          stream: uid != null
              ? FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .snapshots()
              : const Stream.empty(),
          builder: (context, snap) {
            final data = snap.hasData && snap.data!.exists
                ? snap.data!.data() as Map<String, dynamic>
                : {};
            final nom = '${data['prenom'] ?? ''} ${data['nom'] ?? ''}'.trim();
            return Text(
              nom.isNotEmpty ? nom : 'Mon profil',
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),
            );
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black),
            onPressed: () =>
                Navigator.pushNamed(context, '/prof/modifier-profil'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100.0),
        child: Column(
          children: [
            // Bloc profil
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 25),
                  padding: const EdgeInsets.only(
                      top: 50, left: 20, right: 20, bottom: 60),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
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
                          Positioned(
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF60A5FA),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Prof',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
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
                                child: const Icon(Icons.camera_alt,
                                    color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 50,
                  right: 50,
                  bottom: 0,
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const ProfilProfScreen()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B4CE6),
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25)),
                          ),
                          child: const Text('Mon profil',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Stats
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(
                  left: 12.0, right: 12.0, top: 16.0, bottom: 16.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: uid == null
                  ? const SizedBox()
                  : StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('missions')
                          .where('professeurId', isEqualTo: uid)
                          .snapshots(),
                      builder: (context, mSnap) {
                        final totalMissions =
                            mSnap.hasData ? mSnap.data!.docs.length : 0;
                        double totalHeures = 0;
                        if (mSnap.hasData) {
                          for (final doc in mSnap.data!.docs) {
                            final d =
                                doc.data() as Map<String, dynamic>;
                            totalHeures +=
                                (d['heuresEffectuees'] as num?)
                                        ?.toDouble() ??
                                    0;
                          }
                        }

                        return StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(uid)
                              .snapshots(),
                          builder: (context, uSnap) {
                            final uData = uSnap.hasData &&
                                    uSnap.data!.exists
                                ? uSnap.data!.data()
                                    as Map<String, dynamic>
                                : {};
                            final dateInscription =
                                uData['dateInscription'] as String? ??
                                    '—';

                            return StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('evaluations')
                                  .where('professeurId', isEqualTo: uid)
                                  .snapshots(),
                              builder: (context, eSnap) {
                                final totalEvals = eSnap.hasData
                                    ? eSnap.data!.docs.length
                                    : 0;

                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Depuis le $dateInscription',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => Navigator
                                                .pushNamed(context,
                                                    '/prof/notes-avis'),
                                            child: Container(
                                              height: 120,
                                              padding:
                                                  const EdgeInsets.all(14),
                                              decoration:
                                                  const BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.only(
                                                  topLeft:
                                                      Radius.circular(10),
                                                  topRight:
                                                      Radius.circular(10),
                                                  bottomLeft:
                                                      Radius.circular(40),
                                                  bottomRight:
                                                      Radius.circular(10),
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,
                                                children: [
                                                  const Row(
                                                    children: [
                                                      Icon(Icons.star,
                                                          color: Color(
                                                              0xFF6B4CE6),
                                                          size: 16),
                                                      Icon(Icons.star,
                                                          color: Color(
                                                              0xFF6B4CE6),
                                                          size: 16),
                                                      Icon(Icons.star,
                                                          color: Color(
                                                              0xFF6B4CE6),
                                                          size: 16),
                                                      Icon(Icons.star,
                                                          color: Color(
                                                              0xFF6B4CE6),
                                                          size: 16),
                                                      Icon(
                                                          Icons.star_border,
                                                          color: Color(
                                                              0xFF6B4CE6),
                                                          size: 16),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 8),
                                                  RichText(
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: '$totalEvals ',
                                                          style: const TextStyle(
                                                              color: Color(
                                                                  0xFF6B4CE6),
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
                                                        ),
                                                        const TextSpan(
                                                          text:
                                                              'Notes et\navis',
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .black,
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600),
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
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              final homeState = context
                                                  .findAncestorStateOfType<
                                                      _ProfHomeScreenState>();
                                              homeState?.setState(() {
                                                homeState._currentIndex =
                                                    1;
                                              });
                                            },
                                            child: Container(
                                              height: 120,
                                              padding:
                                                  const EdgeInsets.all(14),
                                              decoration:
                                                  BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .center,
                                                children: [
                                                  Text(
                                                    '$totalMissions',
                                                    style: const TextStyle(
                                                        fontSize: 28,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Colors.black),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  const Text(
                                                    'Missions',
                                                    textAlign:
                                                        TextAlign.center,
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            Colors.black),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () =>
                                                Navigator.pushNamed(
                                                    context,
                                                    '/prof/remuneration'),
                                            child: Container(
                                              height: 120,
                                              padding:
                                                  const EdgeInsets.all(14),
                                              decoration:
                                                  const BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.only(
                                                  topLeft:
                                                      Radius.circular(10),
                                                  topRight:
                                                      Radius.circular(10),
                                                  bottomLeft:
                                                      Radius.circular(10),
                                                  bottomRight:
                                                      Radius.circular(40),
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .center,
                                                children: [
                                                  Text(
                                                    totalHeures
                                                        .toStringAsFixed(1),
                                                    style: const TextStyle(
                                                        fontSize: 28,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Colors.black),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  const Text(
                                                    'Hrs de cours',
                                                    textAlign:
                                                        TextAlign.center,
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            Colors.black),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
            ),

            // Cartes d'actions
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 12.0),
              child: Column(
                children: [
                  _buildProfileActionCard(context, title: 'Ma paie',
                      onTap: () =>
                          Navigator.pushNamed(context, '/prof/ma-paie')),
                  const SizedBox(height: 14),
                  _buildProfileActionCard(context, title: 'Ressources',
                      onTap: () =>
                          Navigator.pushNamed(context, '/prof/ressources')),
                  const SizedBox(height: 14),
                  _buildProfileActionCard(
                    context,
                    title: 'Noter l\'application',
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          title: const Text('Noter l\'application'),
                          content: const Text(
                              'Merci de votre soutien ! La page d\'évaluation sera bientôt disponible.'),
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
                    onTap: () =>
                        Navigator.pushReplacementNamed(context, '/login'),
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

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              const Text('Mon profil',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildBottomSheetOption(context, 'Matières enseignées',
                  Icons.book, const Color(0xFF6B46C1), () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/prof/matieres');
              }),
              _buildBottomSheetOption(
                  context,
                  'Modifier mes informations',
                  Icons.edit,
                  const Color(0xFF3B82F6), () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/prof/modifier-profil');
              }),
              _buildBottomSheetOption(
                  context,
                  'Rémunération',
                  Icons.monetization_on,
                  const Color(0xFFF59E0B), () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/prof/remuneration');
              }),
              _buildBottomSheetOption(context, 'Notes et avis', Icons.star,
                  const Color(0xFFEC4899), () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/prof/notes-avis');
              }),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Se déconnecter',
                      style: TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetOption(BuildContext context, String title,
      IconData icon, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}