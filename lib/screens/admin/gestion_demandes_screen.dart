// 📍 Emplacement : lib/screens/admin/gestion_demandes_screen.dart
// Page de gestion des demandes de cours

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';
import 'attribution_prof_screen.dart';

class GestionDemandesScreen extends StatefulWidget {
  const GestionDemandesScreen({Key? key}) : super(key: key);

  @override
  State<GestionDemandesScreen> createState() => _GestionDemandesScreenState();
}

class _GestionDemandesScreenState extends State<GestionDemandesScreen> {
  String _selectedStatut = 'Toutes';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  final List<Map<String, dynamic>> _allDemandes = [
    {
      'id': 'DEM001',
      'famille': 'TEDONFACK',
      'eleve': 'Herman',
      'classe': 'Terminale C',
      'matiere': 'Mathématiques',
      'lieu': 'Biyem-assi Lac',
      'ville': 'Yaoundé',
      'frequence': '2 séances/semaine',
      'statut': 'en_attente',
      'nbProfsInteresses': 5,
      'dateCreation': '13/10/2025',
      'dateDebut': '20/10/2025',
      'budget': '24,000 FCFA/mois',
    },
    {
      'id': 'DEM002',
      'famille': 'FOUDA',
      'eleve': 'Anaë',
      'classe': '3ème',
      'matiere': 'Français, Anglais',
      'lieu': 'Obili',
      'ville': 'Yaoundé',
      'frequence': '2 séances/semaine',
      'statut': 'en_attente',
      'nbProfsInteresses': 3,
      'dateCreation': '12/10/2025',
      'dateDebut': '18/10/2025',
      'budget': '18,000 FCFA/mois',
    },
    {
      'id': 'DEM003',
      'famille': 'KOUODJIP',
      'eleve': 'Chloé',
      'classe': '1ère D',
      'matiere': 'Mathématiques, Physiques, Chimie',
      'lieu': 'Fokou Mendong',
      'ville': 'Yaoundé',
      'frequence': '3 séances/semaine',
      'statut': 'attribuee',
      'profAttribue': 'Daniel TOUKEA',
      'dateCreation': '08/10/2025',
      'dateDebut': '15/10/2025',
      'budget': '36,000 FCFA/mois',
    },
    {
      'id': 'DEM004',
      'famille': 'MBIDA',
      'eleve': 'Sarah',
      'classe': '2nde A',
      'matiere': 'Anglais',
      'lieu': 'Centre-ville',
      'ville': 'Bafoussam',
      'frequence': '1 séance/semaine',
      'statut': 'annulee',
      'dateCreation': '05/10/2025',
      'dateDebut': '10/10/2025',
      'budget': '12,000 FCFA/mois',
    },
  ];

  List<Map<String, dynamic>> get _filteredDemandes {
    return _allDemandes.where((demande) {
      // Filtre par statut
      if (_selectedStatut != 'Toutes') {
        String statutFilter = _selectedStatut == 'En attente' 
            ? 'en_attente' 
            : _selectedStatut == 'Attribuées'
                ? 'attribuee'
                : 'annulee';
        if (demande['statut'] != statutFilter) return false;
      }
      
      // Filtre par recherche
      if (_searchQuery.isNotEmpty) {
        final famille = demande['famille'].toString().toLowerCase();
        final eleve = demande['eleve'].toString().toLowerCase();
        final matiere = demande['matiere'].toString().toLowerCase();
        if (!famille.contains(_searchQuery) && 
            !eleve.contains(_searchQuery) && 
            !matiere.contains(_searchQuery)) {
          return false;
        }
      }
      
      return true;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demandes = _filteredDemandes;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Gestion des demandes',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Statistiques en haut
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    _allDemandes.length.toString(),
                    const Color(0xFF6B46C1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'En attente',
                    _allDemandes.where((d) => d['statut'] == 'en_attente').length.toString(),
                    const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Attribuées',
                    _allDemandes.where((d) => d['statut'] == 'attribuee').length.toString(),
                    const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          
          // Barre de recherche et filtre statut
          Container(
            decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(50),
                          bottomRight: Radius.circular(50),
                        ),
                  ),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                // Filtre Statut
                GestureDetector(
                  onTap: () async {
                    if (_selectedStatut == 'Toutes') {
                      final statut = await _showStatutBottomSheet();
                      if (statut != null) {
                        setState(() {
                          _selectedStatut = statut;
                        });
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _selectedStatut != 'Toutes' ? const Color(0xFF6B46C1) : Colors.white,
                      border: Border.all(
                        color: _selectedStatut != 'Toutes' ? const Color(0xFF6B46C1) : AppColors.greyMedium,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_selectedStatut != 'Toutes') ...[
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedStatut = 'Toutes';
                              });
                            },
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          _selectedStatut == 'Toutes' ? 'Statut' : _selectedStatut,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: _selectedStatut != 'Toutes' ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Champ de recherche
                Expanded(
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.greyMedium),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Rechercher',
                        hintStyle: TextStyle(
                          fontSize: 16,
                          color: AppColors.textLight,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.textLight,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Nombre de résultats
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Text(
                  '${demandes.length} demande${demandes.length > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des demandes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: demandes.length,
              itemBuilder: (context, index) {
                return _buildDemandeCard(demandes[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<String?> _showStatutBottomSheet() async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _StatutSelectionBottomSheet(
        selectedStatut: _selectedStatut,
      ),
    );
  }

  Widget _buildDemandeCard(Map<String, dynamic> demande) {
    Color statutColor;
    String statutLabel;
    
    switch (demande['statut']) {
      case 'en_attente':
        statutColor = const Color(0xFFF59E0B);
        statutLabel = 'En attente';
        break;
      case 'attribuee':
        statutColor = const Color(0xFF10B981);
        statutLabel = 'Attribuée';
        break;
      case 'annulee':
        statutColor = const Color(0xFFEF4444);
        statutLabel = 'Annulée';
        break;
      default:
        statutColor = AppColors.greyMedium;
        statutLabel = 'Inconnu';
    }
    
    return GestureDetector(
      onTap: () {
        SnackBarHelper.showInfo(
          context,
          message: 'Détails de la demande ${demande['id']}',
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne 1 : Colonne (Adresse, Ville, Famille+Élève) + Badge statut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Adresse
                      Text(
                        demande['lieu'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Ville
                      Text(
                        demande['ville'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Famille + Élève
                      RichText(
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Famille ',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textLight,
                              ),
                            ),
                            TextSpan(
                              text: demande['famille'],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const TextSpan(
                              text: ' • ',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textLight,
                              ),
                            ),
                            TextSpan(
                              text: demande['eleve'],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Badge statut + ID
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statutColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statutLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: statutColor,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // ID de la demande sous le statut
                    Text(
                      demande['id'],
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textLight,
                      ),
                    ),
                    // Pastille professeurs intéressés (si en attente)
                    if (demande['statut'] == 'en_attente' && demande['nbProfsInteresses'] != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38B7FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.people,
                              color: Colors.white,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${demande['nbProfsInteresses']}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Matière en violet
            Text(
              demande['matiere'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4CE6),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Classe
            Row(
              children: [
                const Icon(
                  Icons.school,
                  size: 16,
                  color: AppColors.textLight,
                ),
                const SizedBox(width: 6),
                Text(
                  demande['classe'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 6),
            
            // Début souhaité
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.textLight,
                ),
                const SizedBox(width: 6),
                Text(
                  'Début : ${demande['dateDebut']}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 6),
            
            // Fréquence
            Row(
              children: [
                const Icon(
                  Icons.repeat,
                  size: 16,
                  color: AppColors.textLight,
                ),
                const SizedBox(width: 6),
                Text(
                  demande['frequence'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            
            // Actions (uniquement pour les demandes en attente)
            if (demande['statut'] == 'en_attente') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => _handleReject(demande),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFEF4444),
                          side: const BorderSide(color: Color(0xFFEF4444), width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Rejeter',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AttributionProfScreen(demande: demande),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B46C1),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Attribuer',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _handleReject(Map<String, dynamic> demande) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Rejeter la demande',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Êtes-vous sûr de vouloir rejeter la demande de la famille ${demande['famille']} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Annuler',
              style: TextStyle(
                color: AppColors.textLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                demande['statut'] = 'annulee';
              });
              SnackBarHelper.showSuccess(
                context,
                message: 'Demande rejetée avec succès',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Rejeter',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Bottom Sheet pour la sélection du statut
class _StatutSelectionBottomSheet extends StatefulWidget {
  final String selectedStatut;

  const _StatutSelectionBottomSheet({
    required this.selectedStatut,
  });

  @override
  State<_StatutSelectionBottomSheet> createState() => _StatutSelectionBottomSheetState();
}

class _StatutSelectionBottomSheetState extends State<_StatutSelectionBottomSheet> {
  late String _selectedStatut;

  final List<String> _statuts = [
    'Toutes',
    'En attente',
    'Attribuées',
    'Annulées',
  ];

  @override
  void initState() {
    super.initState();
    _selectedStatut = widget.selectedStatut;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Filtrer par statut',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ),

          // Liste des statuts
          Expanded(
            child: ListView.builder(
              itemCount: _statuts.length,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (context, index) {
                final statut = _statuts[index];
                final isSelected = _selectedStatut == statut;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedStatut = statut;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6B46C1).withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            statut,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? const Color(0xFF6B46C1)
                                  : AppColors.textDark,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF6B46C1),
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bouton de confirmation
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _selectedStatut);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Appliquer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
