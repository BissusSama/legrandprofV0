import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/eleve_service.dart';
import '../../services/famille_service.dart';
import 'recharge_screen.dart';
import 'course_reports_screen.dart';
import 'parent_teacher_profile_screen.dart';
import 'parent_chat_screen.dart';

// ============================================================================
// ÉCRAN PROFIL PARENT - LISTE DES ENFANTS AVEC MISSIONS
// ============================================================================
class ParentProfileCompleteScreen extends StatelessWidget {
  const ParentProfileCompleteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FamilleService familleService = FamilleService();
    final EleveService eleveService = EleveService();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mon profil',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {
              Navigator.pushNamed(context, '/parent/profil');
            },
          ),
        ],
      ),
      body: StreamBuilder<Famille?>(
        stream: familleService.getCurrentFamille(),
        builder: (context, familleSnapshot) {
          if (familleSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final famille = familleSnapshot.data;

          if (famille == null) {
            return const Center(child: Text('Famille non trouvée'));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                
                // Informations parent
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      // Avatar parent
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey[200]!, width: 2),
                          color: const Color(0xFF6B46C1).withOpacity(0.1),
                        ),
                        child: famille.photoUrl.isNotEmpty
                            ? ClipOval(
                                child: Image.network(
                                  famille.photoUrl,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Center(
                                child: Text(
                                  famille.prenomParent.isNotEmpty
                                      ? famille.prenomParent[0].toUpperCase()
                                      : 'P',
                                  style: const TextStyle(
                                    color: Color(0xFF6B46C1),
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              famille.nomCompletParent,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Text(
                                  famille.telephone,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${famille.quartier}, ${famille.ville}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Titre "Mes enfants"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Mes enfants',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/parent/mes-enfants');
                        },
                        child: const Text(
                          'Voir tout',
                          style: TextStyle(
                            color: Color(0xFF6B46C1),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Liste des enfants avec leurs missions
                StreamBuilder<List<Eleve>>(
                  stream: eleveService.getElevesByFamille(),
                  builder: (context, elevesSnapshot) {
                    if (elevesSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (elevesSnapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text('Erreur: ${elevesSnapshot.error}'),
                        ),
                      );
                    }

                    final eleves = elevesSnapshot.data ?? [];

                    if (eleves.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(Icons.child_care, size: 64, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              const Text(
                                'Aucun enfant enregistré',
                                style: TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/parent/mes-enfants');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6B46C1),
                                ),
                                child: const Text('Ajouter un enfant'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: eleves.length,
                      itemBuilder: (context, index) {
                        final eleve = eleves[index];
                        return _EleveCardWithMissions(eleve: eleve);
                      },
                    );
                  },
                ),
                
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// CARTE ENFANT AVEC SES MISSIONS
// ============================================================================
class _EleveCardWithMissions extends StatelessWidget {
  final Eleve eleve;

  const _EleveCardWithMissions({required this.eleve});

  Color _getAvatarColor(int index) {
    final colors = [
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFF6B46C1),
      const Color(0xFFEF4444),
      const Color(0xFF10B981),
    ];
    return colors[index % colors.length];
  }

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'active':
        return 'En cours';
      case 'en_attente_paiement':
        return 'En attente paiement';
      case 'terminee':
        return 'Terminée';
      case 'annulee':
        return 'Annulée';
      default:
        return 'Nouveau';
    }
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'active':
        return const Color(0xFF10B981);
      case 'en_attente_paiement':
        return const Color(0xFFF59E0B);
      case 'terminee':
        return const Color(0xFF6B7280);
      case 'annulee':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('missions')
          .where('eleveId', isEqualTo: eleve.eleveId)
          .where('statut', whereIn: ['active', 'en_attente_paiement'])
          .snapshots(),
      builder: (context, missionsSnapshot) {
        // Mission active (s'il y en a une)
        Map<String, dynamic>? missionActive;
        
        if (missionsSnapshot.hasData && missionsSnapshot.data!.docs.isNotEmpty) {
          missionActive = missionsSnapshot.data!.docs.first.data() as Map<String, dynamic>;
          missionActive['missionId'] = missionsSnapshot.data!.docs.first.id;
        }

        final statut = missionActive != null ? missionActive['statut'] : 'nouveau';
        final statutLabel = _getStatutLabel(statut);
        final statutColor = _getStatutColor(statut);

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChildDetailScreen(
                      eleve: eleve,
                      mission: missionActive,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête
                    Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getAvatarColor(eleve.eleveId.hashCode),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              eleve.prenom[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                eleve.nomComplet,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${eleve.classeName} - ${eleve.age} ans',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statutColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statutLabel,
                            style: TextStyle(
                              color: statutColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (missionActive != null) ...[
                      const SizedBox(height: 16),

                      // Professeur assigné
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                // Navigation vers profil prof
                              },
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF6B46C1),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    (missionActive['professeurSnapshot']?['prenom'] ?? 'P')[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${missionActive['professeurSnapshot']?['prenom'] ?? ''} ${missionActive['professeurSnapshot']?['nom'] ?? 'Professeur'}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    missionActive['matiereSnapshot']?['nom'] ?? 'Matière',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF6B46C1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.message, color: Colors.white, size: 18),
                                onPressed: () {
                                  // Navigation vers chat
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Heures de cours
                      Row(
                        children: [
                          Expanded(
                            child: _buildHoursInfo(
                              label: 'Heures effectuées',
                              value: '${missionActive['heuresEffectuees'] ?? 0}h',
                              icon: Icons.check_circle,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildHoursInfo(
                              label: 'Heures restantes',
                              value: '${(missionActive['nombreHeures'] ?? 0) - (missionActive['heuresEffectuees'] ?? 0)}h',
                              icon: Icons.schedule,
                              color: const Color(0xFF3B82F6),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Aucune mission active',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHoursInfo({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ÉCRAN DÉTAIL ENFANT (Simplifié pour cet exemple)
// ============================================================================
class ChildDetailScreen extends StatelessWidget {
  final Eleve eleve;
  final Map<String, dynamic>? mission;

  const ChildDetailScreen({
    Key? key,
    required this.eleve,
    this.mission,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(eleve.nomComplet),
      ),
      body: Center(
        child: Text('Détails de ${eleve.nomComplet}'),
      ),
    );
  }
}