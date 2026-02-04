import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../utils/app_colors.dart';
import '../../utils/snackbar_helper.dart';

class AcceptedDemandsScreen extends StatefulWidget {
  const AcceptedDemandsScreen({super.key});

  @override
  State<AcceptedDemandsScreen> createState() => _AcceptedDemandsScreenState();
}

class _AcceptedDemandsScreenState extends State<AcceptedDemandsScreen> {
  // Données de démo
  final List<CourseDemand> _acceptedDemands = [
    CourseDemand(
      id: '1',
      child: Child(
        id: 'c1',
        firstName: 'Lucas',
        lastName: 'Petit',
        classe: '5ème',
        age: 12,
      ),
      subjectName: 'Mathématiques',
      currentLevel: 'Intermédiaire',
      motivation: 'Améliorer les notes et la compréhension des cours.',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      status: DemandStatus.accepted,
    ),
    CourseDemand(
      id: '2',
      child: Child(
        id: 'c2',
        firstName: 'Léa',
        lastName: 'Moreau',
        classe: '3ème',
        age: 14,
      ),
      subjectName: 'Physique',
      currentLevel: 'Avancé',
      motivation: 'Préparation aux examens et approfondissement.',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      status: DemandStatus.accepted,
    ),
    CourseDemand(
      id: '3',
      child: Child(
        id: 'c3',
        firstName: 'Hugo',
        lastName: 'Rousseau',
        classe: '1ère',
        age: 16,
      ),
      subjectName: 'Mathématiques',
      currentLevel: 'Avancé',
      motivation: 'Préparation concours grandes écoles.',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      status: DemandStatus.accepted,
    ),
  ];

  void _programmeDemand(CourseDemand demand) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Programmer la mission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Voulez-vous confirmer la programmation du cours pour ${demand.child?.fullName} ?',
            ),
            const SizedBox(height: 16),
            const Text(
              'Modalités de la mission :',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            _ModalityItem(
              icon: Icons.person,
              label: 'Élève',
              value: demand.child?.fullName ?? '',
            ),
            _ModalityItem(
              icon: Icons.book,
              label: 'Matière',
              value: demand.subjectName ?? '',
            ),
            _ModalityItem(
              icon: Icons.trending_up,
              label: 'Niveau',
              value: demand.currentLevel ?? '',
            ),
            _ModalityItem(
              icon: Icons.calendar_today,
              label: 'Durée estimée',
              value: '20 séances',
            ),
            _ModalityItem(
              icon: Icons.schedule,
              label: 'Fréquence',
              value: '2 fois par semaine',
            ),
            _ModalityItem(
              icon: Icons.euro,
              label: 'Tarif',
              value: '25€/heure',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Plus intéressé'),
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
                  status: DemandStatus.inProgress,
                );
                _acceptedDemands.removeWhere((d) => d.id == demand.id);
              });
              SnackBarHelper.showSuccess(
            context,
            message: 'Mission programmée avec succès',
          );
            },
            child: const Text('Accepter'),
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
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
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
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: Text(
                              demand.child?.firstName[0] ?? '?',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  demand.child?.fullName ?? '',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Classe: ${demand.child?.classe}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _DetailSection(
                        title: 'Informations',
                        icon: Icons.info,
                        children: [
                          _DetailRow(
                            label: 'Matière',
                            value: demand.subjectName ?? '',
                            icon: Icons.book,
                          ),
                          _DetailRow(
                            label: 'Niveau actuel',
                            value: demand.currentLevel ?? '',
                            icon: Icons.trending_up,
                          ),
                          _DetailRow(
                            label: 'Accepté le',
                            value: _formatDate(demand.safeCreatedAt),
                            icon: Icons.calendar_today,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _DetailSection(
                        title: 'Motivation et objectifs',
                        icon: Icons.flag,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              demand.motivation ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle),
                          label: const Text(
                            'Programmer la mission',
                            style: TextStyle(fontSize: 18),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            _programmeDemand(demand);
                          },
                        ),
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
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes acceptées'),
      ),
      body: _acceptedDemands.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_turned_in,
                      size: 100, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune demande acceptée',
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
              itemCount: _acceptedDemands.length,
              itemBuilder: (context, index) {
                final demand = _acceptedDemands[index];
                return _AcceptedDemandCard(
                  demand: demand,
                  onTap: () => _showDemandDetails(demand),
                  onProgramme: () => _programmeDemand(demand),
                );
              },
            ),
    );
  }
}

class _AcceptedDemandCard extends StatelessWidget {
  final CourseDemand demand;
  final VoidCallback onTap;
  final VoidCallback onProgramme;

  const _AcceptedDemandCard({
    required this.demand,
    required this.onTap,
    required this.onProgramme,
  });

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
                    backgroundColor: AppColors.success.withOpacity(0.1),
                    child: Text(
                      demand.child?.firstName[0] ?? '?',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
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
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.check_circle,
                            size: 16, color: AppColors.success),
                        SizedBox(width: 4),
                        Text(
                          'Acceptée',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.event_available, size: 18),
                  label: const Text('Programmer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  onPressed: onProgramme,
                ),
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

class _ModalityItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ModalityItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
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
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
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

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}