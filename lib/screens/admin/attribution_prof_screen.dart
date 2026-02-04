import 'package:flutter/material.dart';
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
  
  final List<Map<String, dynamic>> _profs = [
    {
      'id': 'PROF001',
      'nom': 'Daniel TOUKEA DJOU',
      'age': 30,
      'note': 4.5,
      'nbAvis': 56,
      'nbMissions': 16,
      'heures': 422.5,
      'distance': '2.3 km',
      'disponible': true,
      'matieres': ['Mathématiques', 'Physiques'],
      'diplome': 'Licence Physiques',
      'testScore': 18,
    },
    {
      'id': 'PROF002',
      'nom': 'Carmen KANMEGNE GOU',
      'age': 28,
      'note': 4.8,
      'nbAvis': 89,
      'nbMissions': 24,
      'heures': 687.0,
      'distance': '3.1 km',
      'disponible': true,
      'matieres': ['Français', 'Anglais'],
      'diplome': 'Master Lettres',
      'testScore': 19,
    },
    {
      'id': 'PROF003',
      'nom': 'Elysée Gabriel DJIELE',
      'age': 32,
      'note': 4.3,
      'nbAvis': 45,
      'nbMissions': 13,
      'heures': 345.5,
      'distance': '5.2 km',
      'disponible': true,
      'matieres': ['Français', 'Histoire'],
      'diplome': 'Licence Lettres',
      'testScore': 16,
    },
    {
      'id': 'PROF004',
      'nom': 'Joseph FOMEKONG',
      'age': 35,
      'note': 4.6,
      'nbAvis': 67,
      'nbMissions': 19,
      'heures': 523.0,
      'distance': '1.8 km',
      'disponible': false,
      'matieres': ['Mathématiques', 'Informatique'],
      'diplome': 'Master Informatique',
      'testScore': 17,
    },
  ];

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
      body: Column(
        children: [
          // Infos demande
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
          
          // Critères de tri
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
                        _buildSortChip('Distance', true),
                        _buildSortChip('Note', false),
                        _buildSortChip('Expérience', false),
                        _buildSortChip('Test', false),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des profs
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _profs.length,
              itemBuilder: (context, index) {
                return _buildProfCard(_profs[index]);
              },
            ),
          ),
        ],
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
                child: ElevatedButton(
                  onPressed: _handleAttribution,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Attribuer ce professeur',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildSortChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          // Implémenter le tri
        },
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontSize: 13,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildProfCard(Map<String, dynamic> prof) {
    final bool isSelected = _selectedProfId == prof['id'];
    final bool isAvailable = prof['disponible'] as bool;
    
    return GestureDetector(
      onTap: isAvailable
          ? () {
              setState(() {
                _selectedProfId = isSelected ? null : prof['id'];
              });
            }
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
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header
                  Row(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.border,
                            child: const Icon(Icons.person, size: 30, color: AppColors.textSecondary),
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
                                child: const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                ),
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
                                  return Icon(
                                    index < prof['note'].floor()
                                        ? Icons.star
                                        : (index < prof['note']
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
                      _buildStatItem('${prof['heures']}h', 'Heures'),
                      _buildStatItem(prof['distance'], 'Distance'),
                      _buildStatItem('${prof['testScore']}/20', 'Test'),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Matières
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
                  
                  const SizedBox(height: 12),
                  
                  // Diplôme
                  Row(
                    children: [
                      const Icon(Icons.school, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        prof['diplome'],
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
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
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _handleAttribution() {
    if (_selectedProfId == null) return;
    
    final prof = _profs.firstWhere((p) => p['id'] == _selectedProfId);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer l\'attribution'),
        content: Text(
          'Voulez-vous attribuer cette mission à ${prof['nom']} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Ferme le dialog
              Navigator.pop(context); // Retour à la liste
              SnackBarHelper.showSuccess(
                context,
                message: 'Mission attribuée à ${prof['nom']}',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}