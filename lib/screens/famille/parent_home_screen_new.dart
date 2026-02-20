import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ============================================================================
// PAGE D'ACCUEIL PARENT - DESIGN ORIGINAL + DONNÉES RÉELLES
// ✅ Garde le design exact mais remplace les données mockées par Firestore
// ============================================================================

class ParentHomeScreenRealData extends StatelessWidget {
  const ParentHomeScreenRealData({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const ParentHomeContent();
  }
}

class ParentHomeContent extends StatefulWidget {
  const ParentHomeContent({Key? key}) : super(key: key);

  @override
  State<ParentHomeContent> createState() => _ParentHomeContentState();
}

class _ParentHomeContentState extends State<ParentHomeContent> {
  final currentUserId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    if (currentUserId == null) {
      return Scaffold(
        body: Center(child: Text('Non connecté')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildWelcomeCard(),
                    const SizedBox(height: 24),
                    _buildStatsCards(),
                    const SizedBox(height: 24),
                    _buildNewRequestButton(),
                    const SizedBox(height: 32),
                    _buildCoursAVenirSection(),
                    const SizedBox(height: 32),
                    _buildDerniersRapportsSection(),
                    const SizedBox(height: 32),
                    _buildSoldesRestantsSection(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Text(
            'Besoin d\'aide ?',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.headset_mic_outlined,
              size: 20,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('familles')
          .doc(currentUserId)
          .snapshots(),
      builder: (context, snapshot) {
        final familleData = snapshot.data?.data() as Map<String, dynamic>?;
        final parentName = familleData?['prenomParent'] ?? 'Parent';

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Bonjour, $parentName',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(
                            Icons.notifications,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 160,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D2D),
                  borderRadius: BorderRadius.circular(20),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/Image1.jpg'),
                    fit: BoxFit.cover,
                    opacity: 0.4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Le conseil de la semaine',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ce qui se passe quand les parents apprécient\nles efforts des enfants.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.95),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Séances à confirmer
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('demandes')
                  .where('familleId', isEqualTo: currentUserId)
                  .where('statut', isEqualTo: 'en_attente')
                  .snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.data?.docs.length ?? 0;
                return _buildStatCard(
                  value: count.toString(),
                  label: 'séances à\nconfirmer',
                  color: const Color(0xFFEF4444),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          // Missions en cours
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('demandes')
                  .where('familleId', isEqualTo: currentUserId)
                  .where('statut', isEqualTo: 'accepte')
                  .snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.data?.docs.length ?? 0;
                return _buildStatCard(
                  value: count.toString(),
                  label: 'Missions en\ncours',
                  color: Colors.black,
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          // Enfants suivis
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('eleves')
                  .where('familleId', isEqualTo: currentUserId)
                  .snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.data?.docs.length ?? 0;
                return _buildStatCard(
                  value: count.toString(),
                  label: 'Enfants\nsuivis',
                  color: Colors.black,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewRequestButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/teacher-search');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF42A5F5),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Faire une nouvelle demande',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoursAVenirSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Cours à venir',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('demandes')
              .where('familleId', isEqualTo: currentUserId)
              .where('statut', isEqualTo: 'accepte')
              .limit(5)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              // Afficher un placeholder si pas de cours
              return _buildEmptyCoursPlaceholder();
            }

            final demandes = snapshot.data!.docs;
            final List<Map<String, dynamic>> coursAVenir = demandes.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return {
                'childName': data['eleveNom'] ?? 'Élève',
                'class': data['eleveClasse'] ?? '',
                'subject': data['matiere'] ?? 'Matière',
                'teacherName': data['profNom'] ?? 'Professeur',
                'teacherAge': '30 ans',
                'teacherPhoto': '',
                'credit': '2 hrs',
                'date': 'À définir',
                'time': 'À définir',
                'color': const Color(0xFF42A5F5),
              };
            }).toList();

            return SizedBox(
              height: 270,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: coursAVenir.length,
                itemBuilder: (context, index) {
                  final cours = coursAVenir[index];
                  return Padding(
                    padding: EdgeInsets.only(right: index < coursAVenir.length - 1 ? 16 : 0),
                    child: _buildCoursCard(cours),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyCoursPlaceholder() {
    // Carte placeholder avec le même design
    final cours = {
      'childName': 'Aucun cours',
      'class': '',
      'subject': 'Faites une demande pour commencer',
      'teacherName': 'En attente',
      'teacherAge': '',
      'teacherPhoto': '',
      'credit': '0 hrs',
      'date': '',
      'time': '',
      'color': Colors.grey[400],
    };

    return SizedBox(
      height: 270,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _buildCoursCard(cours),
      ),
    );
  }

  Widget _buildCoursCard(Map<String, dynamic> cours) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cours['color'],
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cours['class'].isEmpty
                ? cours['childName']
                : '${cours['childName']}, ${cours['class']}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            cours['subject'],
            style: TextStyle(
              fontSize: 17,
              color: Colors.white.withOpacity(0.95),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage('assets/images/Image2.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Prof',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF42A5F5),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          cours['teacherAge'].isEmpty
                              ? cours['teacherName']
                              : '${cours['teacherName']} - ${cours['teacherAge']}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Crédit',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      cours['credit'],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          if (cours['date'].isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Text(
                  cours['date'],
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Text(
                  cours['time'],
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDerniersRapportsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Derniers rapports',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('rapports')
              .where('parentId', isEqualTo: currentUserId)
              .orderBy('createdAt', descending: true)
              .limit(3)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptyRapportsPlaceholder();
            }

            final rapports = snapshot.data!.docs;
            final List<Map<String, dynamic>> derniersRapports = rapports.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final createdAt = data['createdAt'] as Timestamp?;
              return {
                'childName': data['eleveNom'] ?? 'Élève',
                'class': data['eleveClasse'] ?? '',
                'subject': data['matiere'] ?? 'Matière',
                'date': createdAt != null ? _formatDate(createdAt.toDate()) : 'Date',
                'time': createdAt != null ? _formatTime(createdAt.toDate()) : '',
                'duration': data['duree'] ?? '1hr',
                'teacherName': data['profNom'] ?? 'Professeur',
                'content': data['contenu'] ?? 'Rapport de séance...',
                'fullReport': data['contenu'] ?? '',
                'color': const Color(0xFF7C3AED),
              };
            }).toList();

            return Column(
              children: derniersRapports.map((rapport) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildRapportCard(rapport),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyRapportsPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'Aucun rapport disponible',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRapportCard(Map<String, dynamic> rapport) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => _showRapportDetails(rapport),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: rapport['color'],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rapport['childName']}, ${rapport['class']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          rapport['subject'],
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        rapport['date'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      Text(
                        rapport['time'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                rapport['content'],
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.95),
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Text(
                'Par ${rapport['teacherName']}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.8),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRapportDetails(Map<String, dynamic> rapport) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${rapport['childName']} - ${rapport['subject']}'),
        content: SingleChildScrollView(
          child: Text(rapport['fullReport']),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildSoldesRestantsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Soldes restants',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('wallets')
              .where('parentId', isEqualTo: currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildEmptySoldesPlaceholder();
            }

            final wallets = snapshot.data!.docs;
            final List<Map<String, dynamic>> soldesRestants = wallets.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final heures = (data['heuresDisponibles'] ?? 0).toDouble();
              return {
                'childName': data['eleveNom'] ?? 'Élève',
                'class': '',
                'subject': '',
                'heuresRestantes': '${heures.toStringAsFixed(1)} Heures',
                'color': heures <= 2 ? const Color(0xFFEF4444) : const Color(0xFF42A5F5),
                'pricePerHour': 2000,
              };
            }).toList();

            return Column(
              children: soldesRestants.map((solde) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildSoldeCard(solde),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptySoldesPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Text(
            'Aucun solde disponible',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSoldeCard(Map<String, dynamic> solde) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: solde['color'],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    solde['childName'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    solde['heuresRestantes'],
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/parent/payments');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: solde['color'],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                'Recharger',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return '${days[date.weekday - 1]}. ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour}h${date.minute.toString().padLeft(2, '0')}';
  }
}