import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/snackbar_helper.dart';

// ============================================================================
// MODÈLES DE DONNÉES
// ============================================================================

enum EnfantStatus {
  enSelection,      // Prof en sélection
  paiement1erCours, // Paiement du 1er cours requis
  premierPaiement,  // Premier paiement effectué
  satisfaction,     // Demande de feedback
  enCours          // Cours en cours
}

class Enfant {
  final String id;
  final String nom;
  final String? photoUrl;
  final String classe;
  final String matiere;
  final int nombreMissions;
  final EnfantStatus status;
  final Prof? prof;
  final String? frequence;
  final DateTime? dateDebut;
  final double? estimationMensuelle;
  final double? creditRestant;
  final double? tarifHoraire;
  final Map<String, String>? horaires; // Jour -> horaire
  final CoursInfo? coursInfo;

  Enfant({
    required this.id,
    required this.nom,
    this.photoUrl,
    required this.classe,
    required this.matiere,
    this.nombreMissions = 1,
    required this.status,
    this.prof,
    this.frequence,
    this.dateDebut,
    this.estimationMensuelle,
    this.creditRestant,
    this.tarifHoraire,
    this.horaires,
    this.coursInfo,
  });
}

class Prof {
  final String nom;
  final String? photoUrl;
  final int age;

  Prof({
    required this.nom,
    this.photoUrl,
    required this.age,
  });
}

class CoursInfo {
  final DateTime date;
  final String heure;
  final int dureeHeures;
  final double prix;

  CoursInfo({
    required this.date,
    required this.heure,
    required this.dureeHeures,
    required this.prix,
  });
}

class Message {
  final String id;
  final String expediteur;
  final String role; // "prof" ou "support"
  final String? photoUrl;
  final String dernierMessage;
  final DateTime date;
  final bool nonLu;

  Message({
    required this.id,
    required this.expediteur,
    required this.role,
    this.photoUrl,
    required this.dernierMessage,
    required this.date,
    this.nonLu = false,
  });
}

// ============================================================================
// ÉCRAN 1 : LISTE DES ENFANTS (Image enfant1.png)
// ============================================================================

class MesEnfantsScreen extends StatelessWidget {
  const MesEnfantsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Données de test
    final List<Enfant> enfants = [
      Enfant(
        id: '1',
        nom: 'Herman',
        classe: 'Terminale C',
        matiere: 'Mathématiques',
        nombreMissions: 1,
        status: EnfantStatus.satisfaction,
        prof: Prof(nom: 'Daniel', age: 30),
        frequence: '2 séances d\'1h30 par semaine',
        dateDebut: DateTime(2025, 10, 13),
        estimationMensuelle: 20000,
      ),
      Enfant(
        id: '2',
        nom: 'Anaë',
        classe: '3ème',
        matiere: 'Mathématiques',
        nombreMissions: 2,
        status: EnfantStatus.enCours,
        prof: Prof(nom: 'Daniel', age: 30),
        creditRestant: 12.6,
        tarifHoraire: 2000,
        horaires: {
          'Lun.': '17h00-18h30',
          'Mer.': '16h-17h30',
          'Sam.': '9h00-11h00',
        },
      ),
      Enfant(
        id: '3',
        nom: 'Chloé',
        classe: '4ème',
        matiere: 'Anglais',
        nombreMissions: 1,
        status: EnfantStatus.enSelection,
      ),
      Enfant(
        id: '4',
        nom: 'Junior',
        classe: '3ème',
        matiere: 'Physique',
        nombreMissions: 1,
        status: EnfantStatus.paiement1erCours,
        prof: Prof(nom: 'Daniel', age: 30),
      ),
      Enfant(
        id: '5',
        nom: 'Brandon',
        classe: '2nde A',
        matiere: 'Français',
        nombreMissions: 1,
        status: EnfantStatus.premierPaiement,
        prof: Prof(nom: 'Daniel', age: 30),
        coursInfo: CoursInfo(
          date: DateTime(2025, 10, 13),
          heure: '15h00',
          dureeHeures: 2,
          prix: 2000,
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mes enfants',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: enfants.length,
        separatorBuilder: (context, index) => const SizedBox(height: 0),
        itemBuilder: (context, index) {
          final enfant = enfants[index];
          return _buildEnfantItem(context, enfant);
        },
      ),
      bottomNavigationBar: _buildBottomNavBar(context, 1), // Index 1 = Enfants
    );
  }

  Widget _buildEnfantItem(BuildContext context, Enfant enfant) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EnfantDetailScreen(enfant: enfant),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.grey[300],
              backgroundImage: enfant.photoUrl != null
                  ? NetworkImage(enfant.photoUrl!)
                  : null,
              child: enfant.photoUrl == null
                  ? const Icon(Icons.person, color: Colors.grey, size: 28)
                  : null,
            ),
            const SizedBox(width: 16),
            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enfant.nom,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    enfant.classe,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${enfant.nombreMissions} mission${enfant.nombreMissions > 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Flèche
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ÉCRAN 2-6 : DÉTAIL ENFANT (Images enfant2.png à enfant6.png)
// ============================================================================

class EnfantDetailScreen extends StatefulWidget {
  final Enfant enfant;

  const EnfantDetailScreen({Key? key, required this.enfant}) : super(key: key);

  @override
  State<EnfantDetailScreen> createState() => _EnfantDetailScreenState();
}

class _EnfantDetailScreenState extends State<EnfantDetailScreen> {
  bool showSatisfactionDialog = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.enfant.nom,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge de statut et estimation
            _buildStatusBadge(),
            const SizedBox(height: 20),

            // Infos de base
            _buildBasicInfo(),
            const SizedBox(height: 20),

            // Contenu selon le statut
            _buildStatusContent(),

            const SizedBox(height: 24),

            // Steps
            _buildSteps(),

            const SizedBox(height: 24),

            // Bouton d'action selon le statut
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    String badgeText = '';
    Color badgeColor = Colors.blue;

    switch (widget.enfant.status) {
      case EnfantStatus.enSelection:
      case EnfantStatus.paiement1erCours:
      case EnfantStatus.premierPaiement:
      case EnfantStatus.satisfaction:
        badgeText = 'En cours de traitement';
        badgeColor = const Color(0xFF00B4D8);
        break;
      case EnfantStatus.enCours:
        badgeText = 'En cours';
        badgeColor = const Color(0xFF10B981);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            badgeText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.enfant.estimationMensuelle != null) ...[
            const SizedBox(width: 40),
            Text(
              'Estimation\nmensuelle\n${widget.enfant.estimationMensuelle!.toStringAsFixed(0)} FCFA',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.enfant.nom,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              widget.enfant.classe,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const Text(
              ', ',
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
            Text(
              widget.enfant.matiere,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFFFF1493),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        if (widget.enfant.frequence != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.enfant.frequence!,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
        ],
        if (widget.enfant.horaires != null) ...[
          const SizedBox(height: 8),
          ...widget.enfant.horaires!.entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '📅 ${entry.key} ${entry.value}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )),
        ],
        if (widget.enfant.dateDebut != null) ...[
          const SizedBox(height: 8),
          Text(
            'Début souhaité : ${DateFormat('dd MMMM yyyy', 'fr_FR').format(widget.enfant.dateDebut!)}',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusContent() {
    switch (widget.enfant.status) {
      case EnfantStatus.enSelection:
        return _buildProfEnSelection();

      case EnfantStatus.paiement1erCours:
        return _buildPaiement1erCours();

      case EnfantStatus.premierPaiement:
        return _buildPremierPaiement();

      case EnfantStatus.satisfaction:
        return _buildSatisfaction();

      case EnfantStatus.enCours:
        return _buildEnCours();
    }
  }

  Widget _buildProfEnSelection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, color: Colors.grey, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Prof',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'En sélection',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaiement1erCours() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prof
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.person, color: Colors.grey, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Prof',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${widget.enfant.prof!.nom} - ${widget.enfant.prof!.age} ans',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Carte de paiement
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE5F0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFF1493), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Paiement 1er cours\n2 hrs : 20000 FCFA',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF1493),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Paiement!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Temps restant : 43h\nVous devez confirmer que le prof, en vous n\'êtes pas satisfait, le premier cours, le traitement en autre et tous serez plus le payer',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPremierPaiement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prof
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.person, color: Colors.grey, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Prof',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${widget.enfant.prof!.nom} - ${widget.enfant.prof!.age} ans',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Carte paiement effectué
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF00B4D8), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Premier paiement\n2000 FCFA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '1er cours - 2 heures',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '13 oct. 2025',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
              Text(
                '15h00',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.grey[300],
                    child: const Icon(Icons.person, color: Colors.grey, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prof',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${widget.enfant.prof!.nom} - ${widget.enfant.prof!.age} ans',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MessagesParentScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Écrire',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSatisfaction() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPremierPaiement(),
        const SizedBox(height: 16),

        // Section satisfaction
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bien le cours',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Satisfait du prof ?',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF7C3AED)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Non',
                        style: TextStyle(
                          color: Color(0xFF7C3AED),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Confirmer et passer à l'état "En cours"
                        SnackBarHelper.showInfo(
            context,
            message: 'Prof confirmé ! Cours en cours.',
          );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Oui, Confirmer',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnCours() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prof
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.person, color: Colors.grey, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Prof',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${widget.enfant.prof!.nom} - ${widget.enfant.prof!.age} ans',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Crédit restant
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2FE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Crédit restant',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.enfant.creditRestant} heures',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00B4D8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.enfant.tarifHoraire} FCFA/heure',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  // Navigation vers recharge
                  SnackBarHelper.showInfo(
            context,
            message: 'Redirection vers recharge...',
          );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Recharger',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSteps() {
    final List<Map<String, dynamic>> steps = [
      {
        'title': 'Premier paiement',
        'active': widget.enfant.status == EnfantStatus.paiement1erCours ||
            widget.enfant.status == EnfantStatus.premierPaiement ||
            widget.enfant.status == EnfantStatus.satisfaction ||
            widget.enfant.status == EnfantStatus.enCours,
      },
      {
        'title': 'Premier cours',
        'active': widget.enfant.status == EnfantStatus.premierPaiement ||
            widget.enfant.status == EnfantStatus.satisfaction ||
            widget.enfant.status == EnfantStatus.enCours,
      },
      {
        'title': 'Confirmation cours',
        'active': widget.enfant.status == EnfantStatus.satisfaction ||
            widget.enfant.status == EnfantStatus.enCours,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            _buildStepItem(
              steps[i]['title'],
              steps[i]['active'],
            ),
            if (i < steps.length - 1) _buildStepDivider(),
          ],
        ],
      ),
    );
  }

  Widget _buildStepItem(String title, bool isActive) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF7C3AED) : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: isActive ? Colors.black87 : Colors.grey,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider() {
    return Container(
      margin: const EdgeInsets.only(left: 16, top: 4, bottom: 4),
      width: 2,
      height: 20,
      color: Colors.grey[300],
    );
  }

  Widget _buildActionButton() {
    if (widget.enfant.status == EnfantStatus.enCours) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MessagesParentScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF7C3AED), width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Écrire au prof',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Navigation vers rapports de cours
                SnackBarHelper.showInfo(
            context,
            message: 'Rapports de cours à venir...',
          );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Rapports de cours',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Pour les autres statuts, bouton "Annuler cette demande"
    return Center(
      child: TextButton(
        onPressed: () {
          _showCancelDialog();
        },
        child: const Text(
          'Annuler cette demande',
          style: TextStyle(
            color: Color(0xFF7C3AED),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la demande'),
        content: const Text(
          'Êtes-vous sûr de vouloir annuler cette demande ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ÉCRAN 7 : LISTE DES MESSAGES (Image message_parent.png)
// ============================================================================

class MessagesParentScreen extends StatelessWidget {
  const MessagesParentScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Données de test
    final List<Message> professeurs = [
      Message(
        id: '1',
        expediteur: 'Daniel TOUKEA',
        role: 'prof',
        dernierMessage: 'Prof. Anaé',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        nonLu: true,
      ),
      Message(
        id: '2',
        expediteur: 'Elysée DJELE',
        role: 'prof',
        dernierMessage: 'Prof. Junior, Brandon',
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Message(
        id: '3',
        expediteur: 'Carmen KANMEGNE',
        role: 'prof',
        dernierMessage: 'Prof. Chloé',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    final List<Message> support = [
      Message(
        id: '4',
        expediteur: 'Dominique FOTSING',
        role: 'support',
        dernierMessage: 'Conseiller(e) pédagogique',
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Message(
        id: '5',
        expediteur: 'Celine BELINGA',
        role: 'support',
        dernierMessage: 'Chef d\'agence',
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: ListView(
        padding: const EdgeInsets.only(top: 60, bottom: 20), // ✅ Padding réduit car pas de bottom nav ici
        children: [
          // Section Professeurs
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'Professeurs',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          ...professeurs.map((message) => _buildMessageItem(context, message)),

          // Section Support
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Support',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          ...support.map((message) => _buildMessageItem(context, message)),
        ],
      ),
      // ✅ Pas de bottomNavigationBar ici car géré par parent_main_navigation
    );
  }

  Widget _buildMessageItem(BuildContext context, Message message) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatParentScreen(message: message),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1),
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: message.photoUrl != null
                      ? NetworkImage(message.photoUrl!)
                      : null,
                  child: message.photoUrl == null
                      ? const Icon(Icons.person, color: Colors.grey, size: 28)
                      : null,
                ),
                if (message.nonLu)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.expediteur,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          message.nonLu ? FontWeight.bold : FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.dernierMessage,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Flèche
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ÉCRAN 8 : CHAT INDIVIDUEL (Image messp.png)
// ============================================================================

class ChatParentScreen extends StatefulWidget {
  final Message message;

  const ChatParentScreen({Key? key, required this.message}) : super(key: key);

  @override
  State<ChatParentScreen> createState() => _ChatParentScreenState();
}

class _ChatParentScreenState extends State<ChatParentScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;
  
  String? _conversationId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeConversation();
  }

  Future<void> _initializeConversation() async {
    if (_currentUserId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      // Chercher une conversation existante entre le parent et le prof
      final conversationsQuery = await _firestore
          .collection('conversations')
          .where('participants', arrayContains: _currentUserId)
          .get();

      for (var doc in conversationsQuery.docs) {
        final data = doc.data();
        final participants = List<String>.from(data['participants'] ?? []);
        
        // Si la conversation contient le prof (on utilise le nom pour l'instant)
        // TODO: Améliorer en utilisant l'ID du prof
        if (participants.length == 2) {
          _conversationId = doc.id;
          break;
        }
      }

      // Si aucune conversation n'existe, en créer une
      if (_conversationId == null) {
        final newConv = await _firestore.collection('conversations').add({
          'participants': [_currentUserId, 'prof_id'], // TODO: Utiliser le vrai ID du prof
          'participantNames': {
            _currentUserId!: FirebaseAuth.instance.currentUser?.email ?? 'Parent',
            'prof_id': widget.message.expediteur,
          },
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        _conversationId = newConv.id;
      }

      setState(() => _isLoading = false);
    } catch (e) {
      print('❌ Erreur initialisation conversation: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _conversationId == null || _currentUserId == null) {
      return;
    }

    final messageText = _messageController.text.trim();
    _messageController.clear();

    try {
      // Ajouter le message à Firestore
      await _firestore
          .collection('conversations')
          .doc(_conversationId)
          .collection('messages')
          .add({
        'text': messageText,
        'senderId': _currentUserId,
        'senderName': FirebaseAuth.instance.currentUser?.email ?? 'Parent',
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

      // Mettre à jour la dernière activité de la conversation
      await _firestore.collection('conversations').doc(_conversationId).update({
        'lastMessage': messageText,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });

      // Scroller vers le bas
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      print('❌ Erreur envoi message: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'envoi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUserId == null) {
      return Scaffold(
        body: const Center(
          child: Text('Vous devez être connecté pour accéder aux messages'),
        ),
      );
    }

    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.message.expediteur,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF6B46C1)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFF6B46C1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.message.expediteur[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.message.expediteur,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    widget.message.role == 'prof' ? 'Professeur' : 'Support',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _conversationId == null
                ? const Center(child: Text('Impossible de charger la conversation'))
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('conversations')
                        .doc(_conversationId)
                        .collection('messages')
                        .orderBy('timestamp', descending: false)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Color(0xFF6B46C1)),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Erreur: ${snapshot.error}'),
                        );
                      }

                      final messages = snapshot.data?.docs ?? [];

                      if (messages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Aucun message',
                                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Commencez la conversation',
                                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final messageDoc = messages[index];
                          final messageData = messageDoc.data() as Map<String, dynamic>;
                          final isMe = messageData['senderId'] == _currentUserId;
                          final text = messageData['text'] ?? '';
                          final timestamp = messageData['timestamp'] as Timestamp?;

                          return _buildMessageBubble(
                            text: text,
                            isMe: isMe,
                            timestamp: timestamp?.toDate() ?? DateTime.now(),
                          );
                        },
                      );
                    },
                  ),
          ),
          
          // Bouton de réponse rapide (optionnel)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ElevatedButton(
              onPressed: () {
                _messageController.text = 'Bien reçu Monsieur ${widget.message.expediteur.split(' ')[0]}';
                _sendMessage();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Bien reçu Monsieur ${widget.message.expediteur.split(' ')[0]}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          
          // Zone de saisie
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Ecrire un message',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: Color(0xFF6B46C1)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF6B46C1),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required String text,
    required bool isMe,
    required DateTime timestamp,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF6B46C1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.message.expediteur[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isMe
                        ? const Color(0xFF6B46C1)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(timestamp),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}min';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

// ============================================================================
// BOTTOM NAVIGATION BAR (Commune à tous les écrans)
// ============================================================================

Widget _buildBottomNavBar(BuildContext context, int currentIndex) {
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFF7C3AED),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context,
              icon: Icons.home,
              index: 0,
              currentIndex: currentIndex,
              onTap: () {
                // Navigation vers accueil parent
                Navigator.pushReplacementNamed(context, '/parent');
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.people,
              index: 1,
              currentIndex: currentIndex,
              onTap: () {
                // Navigation vers liste enfants
                if (currentIndex != 1) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MesEnfantsScreen(),
                    ),
                  );
                }
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.chat_bubble_outline,
              index: 2,
              currentIndex: currentIndex,
              onTap: () {
                // Navigation vers messages
                if (currentIndex != 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MessagesParentScreen(),
                    ),
                  );
                }
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.person,
              index: 3,
              currentIndex: currentIndex,
              onTap: () {
                // Navigation vers profil
                SnackBarHelper.showInfo(
            context,
            message: 'Profil à venir...',
          );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildNavItem(
  BuildContext context, {
  required IconData icon,
  required int index,
  required int currentIndex,
  required VoidCallback onTap,
}) {
  final isSelected = index == currentIndex;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: isSelected ? 28 : 24,
      ),
    ),
  );
}