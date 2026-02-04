import 'package:flutter/material.dart';
import 'package:legrandprof/screens/famille/parent_find_teacher_flow_new.dart';
import 'package:legrandprof/widgets/assistance_bottom_sheet.dart';
import 'package:legrandprof/utils/cameroon_education.dart';

/// Écran de test pour vérifier toutes les nouvelles fonctionnalités
class TestNewFlowScreen extends StatelessWidget {
  const TestNewFlowScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Test des nouvelles fonctionnalités',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [
          AssistanceIconButton(),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tests des modifications',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cliquez sur les boutons pour tester chaque fonctionnalité',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 32),

            // Test 1: Nouveau flux de recherche
            _buildTestCard(
              context,
              title: '1. Nouveau flux de recherche',
              description: 'Flux complet avec sélection multiple de matières',
              icon: Icons.search,
              color: const Color(0xFF7C3AED),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SearchTeacherScreenNew(),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Test 2: Bottom sheet d'assistance
            _buildTestCard(
              context,
              title: '2. Bottom sheet d\'assistance',
              description: 'Affiche les informations de contact et horaires',
              icon: Icons.headset_mic,
              color: const Color(0xFF00BCD4),
              onTap: () {
                AssistanceBottomSheet.show(context);
              },
            ),

            const SizedBox(height: 16),

            // Test 3: Classes du Cameroun
            _buildTestCard(
              context,
              title: '3. Classes du Cameroun',
              description: 'Affiche toutes les classes disponibles',
              icon: Icons.school,
              color: const Color(0xFF10B981),
              onTap: () {
                _showClassesDialog(context);
              },
            ),

            const SizedBox(height: 16),

            // Test 4: Matières par classe
            _buildTestCard(
              context,
              title: '4. Matières par classe',
              description: 'Affiche les matières selon la classe sélectionnée',
              icon: Icons.book,
              color: const Color(0xFFF59E0B),
              onTap: () {
                _showMatieresDialog(context);
              },
            ),

            const SizedBox(height: 32),

            // Résumé des modifications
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
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: Color(0xFF10B981)),
                      SizedBox(width: 8),
                      Text(
                        'Modifications implémentées',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCheckItem('Suppression du champ "Nom de l\'élève"'),
                  _buildCheckItem('Message de disponibilité dynamique'),
                  _buildCheckItem('Bottom sheet d\'assistance réutilisable'),
                  _buildCheckItem('Sélection multiple de matières'),
                  _buildCheckItem('Heures et séances par matière'),
                  _buildCheckItem('Menu déroulant des classes'),
                  _buildCheckItem('Page de confirmation avec retour'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check,
            size: 16,
            color: Color(0xFF10B981),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClassesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Classes disponibles'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text(
                'Premier cycle:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...CameroonEducation.premierCycle.map((c) => ListTile(
                    dense: true,
                    title: Text(c),
                    leading: const Icon(Icons.circle, size: 8),
                  )),
              const SizedBox(height: 16),
              const Text(
                'Second cycle:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...CameroonEducation.secondCycleGeneral.map((c) => ListTile(
                    dense: true,
                    title: Text(c),
                    leading: const Icon(Icons.circle, size: 8),
                  )),
            ],
          ),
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

  void _showMatieresDialog(BuildContext context) {
    String? selectedClasse;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Matières par classe'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: selectedClasse,
                    hint: const Text('Sélectionner une classe'),
                    isExpanded: true,
                    items: CameroonEducation.toutesLesClasses
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedClasse = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  if (selectedClasse != null) ...[
                    const Divider(),
                    const SizedBox(height: 8),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: CameroonEducation.getMatieresPourClasse(
                          selectedClasse!,
                        ).map((m) => ListTile(
                              dense: true,
                              title: Text(m),
                              leading: const Icon(Icons.book, size: 16),
                            )).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer'),
              ),
            ],
          );
        },
      ),
    );
  }
}
