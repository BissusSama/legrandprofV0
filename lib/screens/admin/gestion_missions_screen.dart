import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class GestionMissionsScreen extends StatefulWidget {
  const GestionMissionsScreen({Key? key}) : super(key: key);

  @override
  State<GestionMissionsScreen> createState() => _GestionMissionsScreenState();
}

class _GestionMissionsScreenState extends State<GestionMissionsScreen> {
  String _selectedStatut = 'Toutes';
  
  final List<Map<String, dynamic>> _missions = [
    {
      'id': 'MIS001',
      'famille': 'TEDONFACK',
      'eleve': 'Herman',
      'prof': 'Daniel TOUKEA',
      'matiere': 'Mathématiques',
      'classe': 'Terminale C',
      'statut': 'active',
      'heuresRestantes': 12.5,
      'heuresValidees': 24.0,
      'dateDebut': '13/10/2025',
      'tarifHoraire': 2000,
    },
    {
      'id': 'MIS002',
      'famille': 'FOUDA',
      'eleve': 'Anaë',
      'prof': 'Carmen KANMEGNE',
      'matiere': 'Français',
      'classe': '3ème',
      'statut': 'active',
      'heuresRestantes': 8.0,
      'heuresValidees': 16.5,
      'dateDebut': '10/10/2025',
      'tarifHoraire': 1800,
    },
    {
      'id': 'MIS003',
      'famille': 'KOUODJIP',
      'eleve': 'Chloé',
      'prof': 'Elysée DJIELE',
      'matiere': 'Mathématiques, Physiques',
      'classe': '1ère D',
      'statut': 'suspendue',
      'heuresRestantes': 0,
      'heuresValidees': 12.0,
      'dateDebut': '08/10/2025',
      'tarifHoraire': 2200,
    },
    {
      'id': 'MIS004',
      'famille': 'MBIDA',
      'eleve': 'Junior',
      'prof': 'Joseph FOMEKONG',
      'matiere': 'Anglais',
      'classe': '3ème',
      'statut': 'terminee',
      'heuresRestantes': 0,
      'heuresValidees': 30.0,
      'dateDebut': '15/09/2025',
      'tarifHoraire': 1800,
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
          'Gestion des missions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres rapides
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Toutes', true),
                  _buildFilterChip('Actives', false),
                  _buildFilterChip('Suspendues', false),
                  _buildFilterChip('Terminées', false),
                ],
              ),
            ),
          ),
          
          // Statistiques rapides
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildQuickStat('321', 'Actives', AppColors.success),
                _buildQuickStat('45', 'Suspendues', AppColors.warning),
                _buildQuickStat('156', 'Terminées', AppColors.textSecondary),
              ],
            ),
          ),
          
          // Liste des missions
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _missions.length,
              itemBuilder: (context, index) {
                return _buildMissionCard(_missions[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedStatut = label;
          });
        },
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildQuickStat(String value, String label, Color color) {
    return Column(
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
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMissionCard(Map<String, dynamic> mission) {
    Color statutColor;
    String statutLabel;
    
    switch (mission['statut']) {
      case 'active':
        statutColor = AppColors.success;
        statutLabel = 'Active';
        break;
      case 'suspendue':
        statutColor = AppColors.warning;
        statutLabel = 'Suspendue';
        break;
      case 'terminee':
        statutColor = AppColors.textSecondary;
        statutLabel = 'Terminée';
        break;
      default:
        statutColor = AppColors.textSecondary;
        statutLabel = 'Inconnue';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: statutColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mission ${mission['id']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${mission['eleve']} (${mission['classe']})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statutColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statutLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Détails
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(Icons.people_outline, 'Famille', mission['famille']),
                          _buildInfoRow(Icons.school_outlined, 'Professeur', mission['prof']),
                          _buildInfoRow(Icons.book_outlined, 'Matière', mission['matiere']),
                          _buildInfoRow(Icons.access_time, 'Heures restantes', '${mission['heuresRestantes']}h'),
                          _buildInfoRow(Icons.check_circle_outline, 'Heures validées', '${mission['heuresValidees']}h'),
                          _buildInfoRow(Icons.attach_money, 'Tarif', '${mission['tarifHoraire']} FCFA/h'),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Actions
                Row(
                  children: [
                    if (mission['statut'] == 'active') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _handleSuspend(mission),
                          icon: const Icon(Icons.pause_circle_outline, size: 18),
                          label: const Text('Suspendre'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.warning,
                            side: const BorderSide(color: AppColors.warning),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (mission['statut'] == 'suspendue') ...[
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _handleReactivate(mission),
                          icon: const Icon(Icons.play_circle_outline, size: 18),
                          label: const Text('Réactiver'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showMissionDetails(mission),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: const Text('Détails'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtres avancés'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            // Ajoutez vos filtres ici
            Text('Filtres à implémenter'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }

  void _handleSuspend(Map<String, dynamic> mission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suspendre la mission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Êtes-vous sûr de vouloir suspendre cette mission ?'),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Raison (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                mission['statut'] = 'suspendue';
              });
              SnackBarHelper.showSuccess(
                context,
                message: 'Mission suspendue',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            child: const Text('Suspendre'),
          ),
        ],
      ),
    );
  }

  void _handleReactivate(Map<String, dynamic> mission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réactiver la mission'),
        content: const Text('Voulez-vous réactiver cette mission ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                mission['statut'] = 'active';
              });
              SnackBarHelper.showSuccess(
                context,
                message: 'Mission réactivée',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('Réactiver'),
          ),
        ],
      ),
    );
  }

  void _showMissionDetails(Map<String, dynamic> mission) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Détails de la mission ${mission['id']}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              // Afficher tous les détails ici
              Text('Informations complètes sur la mission...'),
            ],
          ),
        ),
      ),
    );
  }
}