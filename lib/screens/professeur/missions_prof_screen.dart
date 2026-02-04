import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import 'mission_detail_screen.dart';

class MissionsProfScreen extends StatefulWidget {
  const MissionsProfScreen({Key? key}) : super(key: key);

  @override
  State<MissionsProfScreen> createState() => _MissionsProfScreenState();
}

class _MissionsProfScreenState extends State<MissionsProfScreen> {
  // Données de test - à remplacer par vraies données Firebase
  final List<Mission> missions = [
    Mission(
      id: '1',
      studentName: 'Anaë',
      family: 'DJOU',
      subject: 'Mathématiques',
      level: '3ème',
      status: MissionStatus.enCours,
      schedule: 'Lun. 17h00-18h30 ; Mer. 16h-17h30 ; Sam. 9h00-11h00',
      location: 'Biyem-assi Lac, Yaoundé',
      rate: 1800,
      profileInfo: ProfileInfo(
        lastNote: 'Dernière note obtenue en Mathématique : 8/20',
        lastEval: 'Moyenne générale à la dernière évaluation : 9/20',
        motivation: 'Motivation face à l\'apprentissage : Elève motivée',
        workStyle: 'Raisonnement dans le travail : Besoin constant d\'être guidé',
      ),
      availability: {
        'Mercredi': '15h00 à 20h00',
        'Vendredi': '15h00 à 20h00',
        'Samedi': '10h00 à 20h00',
        'Dimanche': '10h00 à 20h00',
      },
    ),
    Mission(
      id: '2',
      studentName: 'Thomas',
      family: 'MBIDA',
      subject: 'Physique-Chimie',
      level: '1ère',
      status: MissionStatus.traitement,
      schedule: '2 séances d\'1h30 par semaine',
      location: 'Bastos, Yaoundé',
      rate: 2000,
      availability: {
        'Mercredi': '15h00 à 20h00',
        'Vendredi': '15h00 à 20h00',
        'Samedi': '10h00 à 20h00',
      },
    ),
    Mission(
      id: '3',
      studentName: 'Marie',
      family: 'FOSSO',
      subject: 'Français',
      level: '2nde',
      status: MissionStatus.enAttente,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Trier: Traitement d'abord, puis En cours
    final sortedMissions = List<Mission>.from(missions)
      ..sort((a, b) {
        if (a.status == MissionStatus.traitement && b.status != MissionStatus.traitement) {
          return -1;
        } else if (a.status != MissionStatus.traitement && b.status == MissionStatus.traitement) {
          return 1;
        }
        return 0;
      });

    return Scaffold(
      backgroundColor: const Color(0xFFE8E5F5),
      appBar: AppBar(
        title: const Text(
          'Mes missions',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFE8E5F5),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: sortedMissions.length,
          itemBuilder: (context, index) {
            final mission = sortedMissions[index];
            return _buildMissionCard(context, mission);
          },
        ),
      ),
    );
  }

  Widget _buildMissionCard(BuildContext context, Mission mission) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MissionDetailScreen(mission: mission),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                // Photo de l'élève - Carrée 65x65px avec border radius 16
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.person, size: 24, color: Colors.grey),
                ),
                const SizedBox(width: 16),
                
                // Informations
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Prénom et classe sur la même ligne
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: mission.studentName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: ', ${mission.level}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontStyle: FontStyle.italic,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Famille : ${mission.family}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mission.subject,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B46C1),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            // Statut en top right
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(mission.status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getStatusText(mission.status),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _getStatusTextColor(mission.status),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(MissionStatus status) {
    switch (status) {
      case MissionStatus.enCours:
        return const Color(0xFFD1FAE5);
      case MissionStatus.traitement:
        return const Color(0xFFFFEDD5);
      case MissionStatus.enAttente:
        return const Color(0xFFE5E7EB);
    }
  }

  Color _getStatusTextColor(MissionStatus status) {
    switch (status) {
      case MissionStatus.enCours:
        return const Color(0xFF059669);
      case MissionStatus.traitement:
        return const Color(0xFFEA580C);
      case MissionStatus.enAttente:
        return const Color(0xFF6B7280);
    }
  }

  String _getStatusText(MissionStatus status) {
    switch (status) {
      case MissionStatus.enCours:
        return 'En cours';
      case MissionStatus.traitement:
        return 'Traitement';
      case MissionStatus.enAttente:
        return 'En attente';
    }
  }
}

// Modèles de données
enum MissionStatus { enCours, traitement, enAttente }

class Mission {
  final String id;
  final String studentName;
  final String family;
  final String subject;
  final String level;
  final MissionStatus status;
  final String? schedule;
  final String? location;
  final double? rate;
  final ProfileInfo? profileInfo;
  final Map<String, String>? availability;
  final String? firstCourseDate;

  Mission({
    required this.id,
    required this.studentName,
    required this.family,
    required this.subject,
    required this.level,
    required this.status,
    this.schedule,
    this.location,
    this.rate,
    this.profileInfo,
    this.availability,
    this.firstCourseDate,
  });
}

class ProfileInfo {
  final String lastNote;
  final String lastEval;
  final String motivation;
  final String workStyle;

  ProfileInfo({
    required this.lastNote,
    required this.lastEval,
    required this.motivation,
    required this.workStyle,
  });
}