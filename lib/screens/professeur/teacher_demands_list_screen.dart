import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../utils/app_colors.dart';
import '../../utils/snackbar_helper.dart';

class TeacherDemandsListScreen extends StatefulWidget {
  const TeacherDemandsListScreen({super.key});

  @override
  State<TeacherDemandsListScreen> createState() =>
      _TeacherDemandsListScreenState();
}

class _TeacherDemandsListScreenState extends State<TeacherDemandsListScreen> {
  // Données de démo
  final List<CourseDemand> _demands = [
    CourseDemand(
      id: '1',
      child: Child(
        id: 'c1',
        firstName: 'Sophie',
        lastName: 'Martin',
        classe: '4ème',
        age: 13,
      ),
      subjectName: 'Mathématiques',
      currentLevel: 'Intermédiaire',
      motivation:
          'Ma fille a des difficultés avec les équations et souhaite améliorer ses notes.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      status: DemandStatus.pending,
    ),
    CourseDemand(
      id: '2',
      child: Child(
        id: 'c2',
        firstName: 'Thomas',
        lastName: 'Bernard',
        classe: 'Terminale',
        age: 17,
      ),
      subjectName: 'Physique',
      currentLevel: 'Avancé',
      motivation:
          'Préparation au baccalauréat, besoin de renforcement en mécanique.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      status: DemandStatus.pending,
    ),
    CourseDemand(
      id: '3',
      child: Child(
        id: 'c3',
        firstName: 'Emma',
        lastName: 'Durand',
        classe: '2nde',
        age: 15,
      ),
      subjectName: 'Français',
      currentLevel: 'Débutant',
      motivation: 'Améliorer l\'expression écrite et la méthodologie.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      status: DemandStatus.pending,
    ),
  ];

  void _acceptDemand(CourseDemand demand) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: AppColors.success, size: 60),
        title: const Text('Accepter la demande'),
        content: Text(
          'Accepter la demande de ${demand.subjectName} pour ${demand.child?.fullName} ?',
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
                demand = CourseDemand(
                  id: demand.id,
                  child: demand.child,
                  subjectName: demand.subjectName,
                  currentLevel: demand.currentLevel,
                  motivation: demand.motivation,
                  createdAt: demand.createdAt,
                  status: DemandStatus.accepted,
                );
                _demands.removeWhere((d) => d.id == demand.id);
              });
              SnackBarHelper.showSuccess(
            context,
            message: 'Demande acceptée avec succès',
          );
            },
            child: const Text('Accepter'),
          ),
        ],
      ),
    );
  }

  void _rejectDemand(CourseDemand demand) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.cancel, color: AppColors.error, size: 60),
        title: const Text('Refuser la demande'),
        content: Text(
          'Êtes-vous sûr de vouloir refuser la demande de ${demand.subjectName} pour ${demand.child?.fullName} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _demands.removeWhere((d) => d.id == demand.id);
              });
              SnackBarHelper.showError(
            context,
            message: 'Demande refusée',
          );
            },
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
  }

  void _showDemandDetails(CourseDemand demand) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        'Demande de ${demand.child?.fullName}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _DetailRow(
                        icon: Icons.book,
                        label: 'Matière',
                        value: demand.subjectName ?? '',
                      ),
                      _DetailRow(
                        icon: Icons.school,
                        label: 'Classe',
                        value: demand.child?.classe ?? '',
                      ),
                      _DetailRow(
                        icon: Icons.trending_up,
                        label: 'Niveau actuel',
                        value: demand.currentLevel ?? '',
                      ),
                      _DetailRow(
                        icon: Icons.calendar_today,
                        label: 'Date de demande',
                        value: _formatDate(demand.safeCreatedAt),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Motivation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          demand.motivation ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                _rejectDemand(demand);
                              },
                              child: const Text('Refuser'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                _acceptDemand(demand);
                              },
                              child: const Text('Accepter'),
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
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours}h';
    } else {
      return 'Il y a ${difference.inDays}j';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes des parents'),
      ),
      body: _demands.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox,
                      size: 100, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune nouvelle demande',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: _demands.length,
              itemBuilder: (context, index) {
                final demand = _demands[index];
                return _DemandCard(
                  demand: demand,
                  onTap: () => _showDemandDetails(demand),
                  onAccept: () => _acceptDemand(demand),
                  onReject: () => _rejectDemand(demand),
                );
              },
            ),
    );
  }
}

class _DemandCard extends StatelessWidget {
  final CourseDemand demand;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _DemandCard({
    required this.demand,
    required this.onTap,
    required this.onAccept,
    required this.onReject,
  });

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours}h';
    } else {
      return 'Il y a ${difference.inDays}j';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      demand.child?.firstName[0] ?? '?',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          demand.child?.fullName ?? '',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Classe: ${demand.child?.classe}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatDate(demand.safeCreatedAt),
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.book,
                    label: demand.subjectName ?? '',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.trending_up,
                    label: demand.currentLevel ?? '',
                    color: AppColors.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                demand.motivation ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Refuser'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      onPressed: onReject,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Accepter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                      ),
                      onPressed: onAccept,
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
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}