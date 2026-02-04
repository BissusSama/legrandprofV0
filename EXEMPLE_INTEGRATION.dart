// EXEMPLE D'INTÉGRATION COMPLÈTE
// Ce fichier montre comment intégrer toutes les nouvelles fonctionnalités

import 'package:flutter/material.dart';

// Imports des nouvelles fonctionnalités
import 'package:legrandprof/screens/famille/parent_find_teacher_flow_new.dart';
import 'package:legrandprof/screens/famille/test_new_flow_screen.dart';
import 'package:legrandprof/widgets/assistance_bottom_sheet.dart';
import 'package:legrandprof/utils/cameroon_education.dart';
import 'package:legrandprof/models/matiere_selection.dart';

// ============================================================================
// EXEMPLE 1: Page d'accueil parent avec toutes les fonctionnalités
// ============================================================================

class ExemplePageAccueilParent extends StatelessWidget {
  const ExemplePageAccueilParent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'LeGrandProf',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          // ✅ Icône d'assistance disponible partout
          AssistanceIconButton(),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre de bienvenue
            const Text(
              'Bienvenue !',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Trouvez le professeur idéal pour votre enfant',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // ✅ Bouton principal - Nouveau flux de recherche
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SearchTeacherScreenNew(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Trouver un professeur',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Bouton secondaire - Écran de test
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TestNewFlowScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7C3AED),
                  side: const BorderSide(
                    color: Color(0xFF7C3AED),
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tester les nouvelles fonctionnalités',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Section d'information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Color(0xFF7C3AED),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Nouvelles fonctionnalités',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureItem(
                    '✅ Sélection multiple de matières',
                    'Choisissez plusieurs matières en une seule demande',
                  ),
                  _buildFeatureItem(
                    '✅ Configuration détaillée',
                    'Définissez les heures et séances pour chaque matière',
                  ),
                  _buildFeatureItem(
                    '✅ Assistance rapide',
                    'Contactez nos conseillers en un clic',
                  ),
                  _buildFeatureItem(
                    '✅ Prix transparent',
                    'Estimation automatique du coût mensuel',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFF10B981),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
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

// ============================================================================
// EXEMPLE 2: Utilisation des classes et matières
// ============================================================================

class ExempleUtilisationClasses extends StatefulWidget {
  const ExempleUtilisationClasses({Key? key}) : super(key: key);

  @override
  State<ExempleUtilisationClasses> createState() => _ExempleUtilisationClassesState();
}

class _ExempleUtilisationClassesState extends State<ExempleUtilisationClasses> {
  String? _classeSelectionnee;
  List<String> _matieresDisponibles = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exemple Classes et Matières'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sélectionnez une classe',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            // ✅ Utilisation du menu déroulant des classes
            DropdownButtonFormField<String>(
              value: _classeSelectionnee,
              decoration: InputDecoration(
                hintText: 'Choisir une classe',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: CameroonEducation.toutesLesClasses.map((classe) {
                return DropdownMenuItem(
                  value: classe,
                  child: Text(classe),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _classeSelectionnee = value;
                  // ✅ Récupération automatique des matières
                  _matieresDisponibles = value != null
                      ? CameroonEducation.getMatieresPourClasse(value)
                      : [];
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            // Affichage des matières disponibles
            if (_matieresDisponibles.isNotEmpty) ...[
              const Text(
                'Matières disponibles:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _matieresDisponibles.length,
                  itemBuilder: (context, index) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.book),
                        title: Text(_matieresDisponibles[index]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EXEMPLE 3: Utilisation du modèle MatiereSelection
// ============================================================================

class ExempleGestionMatieres extends StatefulWidget {
  const ExempleGestionMatieres({Key? key}) : super(key: key);

  @override
  State<ExempleGestionMatieres> createState() => _ExempleGestionMatieresState();
}

class _ExempleGestionMatieresState extends State<ExempleGestionMatieres> {
  final List<MatiereSelection> _matieres = [];

  void _ajouterMatiere() {
    setState(() {
      _matieres.add(
        MatiereSelection(
          nom: 'Nouvelle matière',
          nombreHeures: 1,
          nombreSeances: 1,
        ),
      );
    });
  }

  double _calculerTotalHeures() {
    double total = 0;
    for (var matiere in _matieres) {
      total += matiere.heuresParSemaine;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des matières'),
      ),
      body: Column(
        children: [
          // Résumé
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF7C3AED).withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '${_matieres.length}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Matières'),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '${_calculerTotalHeures()}h',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Par semaine'),
                  ],
                ),
              ],
            ),
          ),
          
          // Liste des matières
          Expanded(
            child: ListView.builder(
              itemCount: _matieres.length,
              itemBuilder: (context, index) {
                final matiere = _matieres[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(matiere.nom),
                    subtitle: Text(
                      '${matiere.nombreHeures}h × ${matiere.nombreSeances} séances = ${matiere.heuresParSemaine}h/semaine',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          _matieres.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _ajouterMatiere,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ============================================================================
// EXEMPLE 4: Affichage du bottom sheet d'assistance
// ============================================================================

class ExempleAssistance extends StatelessWidget {
  const ExempleAssistance({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exemple Assistance'),
        actions: const [
          // ✅ Méthode 1: Utiliser le widget bouton
          AssistanceIconButton(),
          SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✅ Méthode 2: Bouton personnalisé
            ElevatedButton.icon(
              onPressed: () => AssistanceBottomSheet.show(context),
              icon: const Icon(Icons.headset_mic),
              label: const Text('Besoin d\'aide ?'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // ✅ Méthode 3: Card cliquable
            InkWell(
              onTap: () => AssistanceBottomSheet.show(context),
              child: Card(
                margin: const EdgeInsets.all(20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.support_agent,
                        size: 48,
                        color: Color(0xFF00BCD4),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Contactez nos conseillers',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Disponibles du lundi au samedi',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// MAIN - Pour tester les exemples
// ============================================================================

void main() {
  runApp(const ExempleApp());
}

class ExempleApp extends StatelessWidget {
  const ExempleApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exemples d\'intégration',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      home: const ExemplePageAccueilParent(),
      routes: {
        '/classes': (context) => const ExempleUtilisationClasses(),
        '/matieres': (context) => const ExempleGestionMatieres(),
        '/assistance': (context) => const ExempleAssistance(),
      },
    );
  }
}
