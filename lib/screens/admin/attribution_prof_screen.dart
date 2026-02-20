// 📍 Emplacement : lib/screens/admin/attribution_prof_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class AttributionProfScreen extends StatefulWidget {
  final Map<String, dynamic> demande;

  const AttributionProfScreen({Key? key, required this.demande}) : super(key: key);

  @override
  State<AttributionProfScreen> createState() => _AttributionProfScreenState();
}

class _AttributionProfScreenState extends State<AttributionProfScreen> {
  String? _selectedProfId;
  String _sortBy = 'Distance';
  bool _isLoading = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ═══════════════════════════════════════════════════════════════
  // STREAM FIREBASE : récupérer les professeurs réels
  // ═══════════════════════════════════════════════════════════════

  Stream<List<Map<String, dynamic>>> _getProfsStream() {
    return _firestore
        .collection('professeurs')
        .snapshots()
        .map((snapshot) {
      List<Map<String, dynamic>> profs = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // Nom complet
        final nom = '${data['nom'] ?? ''} ${data['prenom'] ?? ''}'.trim();
        if (nom.isEmpty) continue;

        // Note moyenne
        double note = (data['noteMoyenne'] ?? data['note'] ?? 0).toDouble();
        int nbAvis = (data['nbAvis'] ?? data['nombreAvis'] ?? 0).toInt();

        // Missions et heures
        int nbMissions = (data['nbMissions'] ?? data['nombreMissions'] ?? 0).toInt();
        double heures = (data['totalHeures'] ?? data['heures'] ?? 0).toDouble();

        // Matières enseignées
        List<String> matieres = [];
        if (data['matieres'] != null) {
          matieres = List<String>.from(data['matieres']);
        } else if (data['matieresEnseignees'] != null) {
          final rawMatieres = data['matieresEnseignees'] as List<dynamic>;
          matieres = rawMatieres
              .map((m) => m is String ? m : (m as Map<String, dynamic>)['nom']?.toString() ?? '')
              .where((m) => m.isNotEmpty)
              .toList();
        }

        // Diplôme
        String diplome = data['diplome'] ?? data['niveauEtudes'] ?? '';

        // Score test
        int testScore = (data['scoreTest'] ?? data['testScore'] ?? 0).toInt();

        // Disponibilité
        bool disponible = data['disponible'] ?? data['isDisponible'] ?? true;
        if (data['statut'] != null && data['statut'] == 'suspendu') {
          disponible = false;
        }

        // Ville
        String ville = data['ville'] ?? '';

        // Age
        int age = (data['age'] ?? 0).toInt();

        profs.add({
          'id': doc.id,
          'nom': nom,
          'age': age,
          'note': note,
          'nbAvis': nbAvis,
          'nbMissions': nbMissions,
          'heures': heures,
          'distance': ville.isNotEmpty ? ville : '—',
          'disponible': disponible,
          'matieres': matieres,
          'diplome': diplome,
          'testScore': testScore,
          'ville': ville,
        });
      }

      // Tri
      switch (_sortBy) {
        case 'Note':
          profs.sort((a, b) => (b['note'] as double).compareTo(a['note'] as double));
          break;
        case 'Expérience':
          profs.sort((a, b) => (b['nbMissions'] as int).compareTo(a['nbMissions'] as int));
          break;
        case 'Test':
          profs.sort((a, b) => (b['testScore'] as int).compareTo(a['testScore'] as int));
          break;
        default: // Distance : profs disponibles d'abord
          profs.sort((a, b) {
            if (a['disponible'] == b['disponible']) return 0;
            return a['disponible'] ? -1 : 1;
          });
      }

      return profs;
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // ACTION : Attribuer le professeur
  // ═══════════════════════════════════════════════════════════════

  Future<void> _handleAttribution(Map<String, dynamic> prof) async {
    if (_selectedProfId == null) return;

    setState(() => _isLoading = true);

    try {
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? 'admin';
      final demandeId = widget.demande['id'];

      // Batch write atomique
      final batch = _firestore.batch();

      // 1. Créer la mission
      final missionRef = _firestore.collection('missions').doc();
      batch.set(missionRef, {
        'familleId': widget.demande['parentId'] ?? '',
        'eleveId': widget.demande['eleveId'] ?? '',
        'eleveNom': widget.demande['eleve'] ?? '',
        'eleveClasse': widget.demande['classe'] ?? '',
        'matiere': widget.demande['matiere'] ?? '',
        'lieu': widget.demande['lieu'] ?? '',
        'frequence': widget.demande['frequence'] ?? '',
        'profId': _selectedProfId,
        'profNom': prof['nom'],
        'demandeId': demandeId,
        'tarifHoraire': 0,
        'nbHeuresRestantes': 0,
        'totalHeuresDeclared': 0,
        'totalHeuresValidated': 0,
        'totalMontantAPayer': 0,
        'totalMontantVerseProf': 0,
        'commissionPlateforme': 0,
        'statut': 'active',
        'attributionBy': adminId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 2. Mettre à jour la demande dans 'demandes' avec professeurNom
      batch.update(_firestore.collection('demandes').doc(demandeId), {
        'statut': 'attribuee',
        'professeurId': _selectedProfId,
        'professeurNom': prof['nom'],
        'missionId': missionRef.id,
        'attributedBy': adminId,
        'attributedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 3. Notifier la famille
      if ((widget.demande['parentId'] ?? '').isNotEmpty) {
        batch.set(_firestore.collection('notifications').doc(), {
          'userId': widget.demande['parentId'],
          'title': 'Demande acceptée !',
          'body': 'Un professeur a été attribué pour ${widget.demande['eleve']} : ${prof['nom']}',
          'type': 'demande_acceptee',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // 4. Notifier le professeur
      batch.set(_firestore.collection('notifications').doc(), {
        'userId': _selectedProfId,
        'title': 'Nouvelle mission !',
        'body': 'Vous avez été attribué à une mission pour ${widget.demande['eleve']}',
        'type': 'nouvelle_mission',
        'missionId': missionRef.id,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      setState(() => _isLoading = false);

      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
        SnackBarHelper.showSuccess(
          context,
          message: 'Mission attribuée à ${prof['nom']}',
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        SnackBarHelper.showError(context, message: 'Erreur : $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Attribution du professeur',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _getProfsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final profs = snapshot.data ?? [];

          return Column(
            children: [
              // Infos demande — DESIGN IDENTIQUE
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.assignment, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.demande['matiere']} - ${widget.demande['classe']}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Famille ${widget.demande['famille']} - ${widget.demande['lieu']}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Critères de tri — DESIGN IDENTIQUE
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    const Text(
                      'Trier par:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildSortChip('Distance', _sortBy == 'Distance'),
                            _buildSortChip('Note', _sortBy == 'Note'),
                            _buildSortChip('Expérience', _sortBy == 'Expérience'),
                            _buildSortChip('Test', _sortBy == 'Test'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Liste des profs
              Expanded(
                child: profs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_search, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              'Aucun professeur disponible',
                              style: TextStyle(color: Colors.grey[500], fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: profs.length,
                        itemBuilder: (context, index) {
                          return _buildProfCard(profs[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _selectedProfId != null
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () {
                          // Récupérer le prof sélectionné depuis le stream
                          _firestore
                              .collection('professeurs')
                              .doc(_selectedProfId)
                              .get()
                              .then((doc) {
                            if (doc.exists) {
                              final data = doc.data()!;
                              final nom = '${data['nom'] ?? ''} ${data['prenom'] ?? ''}'.trim();
                              _showConfirmationDialog({'id': doc.id, 'nom': nom});
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Attribuer ce professeur',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
              ),
            )
          : null,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // WIDGETS — DESIGN 100% IDENTIQUE À L'ORIGINAL
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSortChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() => _sortBy = label);
          }
        },
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontSize: 13,
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildProfCard(Map<String, dynamic> prof) {
    final isSelected = _selectedProfId == prof['id'];
    final isAvailable = prof['disponible'] as bool;

    return GestureDetector(
      onTap: isAvailable
          ? () => setState(() => _selectedProfId = isSelected ? null : prof['id'])
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Avatar avec check si sélectionné
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: Text(
                              prof['nom'].toString().isNotEmpty
                                  ? prof['nom'].toString()[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check, size: 16, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prof['nom'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                ...List.generate(5, (index) {
                                  double note = (prof['note'] as double);
                                  return Icon(
                                    index < note.floor()
                                        ? Icons.star
                                        : (index < note
                                            ? Icons.star_half
                                            : Icons.star_border),
                                    size: 16,
                                    color: Colors.amber,
                                  );
                                }),
                                const SizedBox(width: 4),
                                Text(
                                  '${prof['note']} (${prof['nbAvis']})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (!isAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Indisponible',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(prof['nbMissions'].toString(), 'Missions'),
                      _buildStatItem('${prof['heures'].toStringAsFixed(0)}h', 'Heures'),
                      _buildStatItem(prof['distance'], 'Ville'),
                      _buildStatItem(
                        prof['testScore'] > 0 ? '${prof['testScore']}/20' : '—',
                        'Test',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Matières
                  if ((prof['matieres'] as List).isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (prof['matieres'] as List<String>).map((matiere) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            matiere,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  if (prof['diplome'].toString().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.school, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          prof['diplome'],
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Actions
            if (isAvailable)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                        child: const Text('Voir profil'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: const Text('Message'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  void _showConfirmationDialog(Map<String, dynamic> prof) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer l\'attribution'),
        content: Text('Voulez-vous attribuer cette mission à ${prof['nom']} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleAttribution(prof);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}