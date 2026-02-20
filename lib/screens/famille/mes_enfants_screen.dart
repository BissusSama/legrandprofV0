import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'debug_demandes_screen.dart';

// ============================================================================
// ÉCRAN MES ENFANTS - LISTE DES ENFANTS DU PARENT
// ============================================================================

class MesEnfantsScreen extends StatefulWidget {
  const MesEnfantsScreen({Key? key}) : super(key: key);

  @override
  State<MesEnfantsScreen> createState() => _MesEnfantsScreenState();
}

class _MesEnfantsScreenState extends State<MesEnfantsScreen> {
  @override
  Widget build(BuildContext context) {
    final String? parentId = FirebaseAuth.instance.currentUser?.uid;

    if (parentId == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F7),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Mes Enfants',
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: const Center(
          child: Text('Vous devez être connecté pour voir vos enfants'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mes Enfants',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF6B46C1)),
            onPressed: () => _showAddChildDialog(context),
            tooltip: 'Ajouter un enfant',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('eleves')
            .where('parentId', isEqualTo: parentId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6B46C1),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun enfant enregistré',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Appuyez sur + pour ajouter un enfant',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          final eleves = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Eleve.fromMap(data, doc.id);
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: eleves.length,
            itemBuilder: (context, index) {
              final eleve = eleves[index];
              return _buildEnfantCard(context, eleve);
            },
          );
        },
      ),
    );
  }

  Widget _buildEnfantCard(BuildContext context, Eleve eleve) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToEnfantDetail(context, eleve),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6B46C1), Color(0xFF9D7BE8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: Text(
                      eleve.nomComplet.isNotEmpty 
                          ? eleve.nomComplet[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Infos
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eleve.nomComplet,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${eleve.classeName} • ${eleve.age} ans',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                // Flèche
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToEnfantDetail(BuildContext context, Eleve eleve) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EnfantDetailScreenFirestore(
          eleve: eleve,
        ),
      ),
    );
  }

  void _showAddChildDialog(BuildContext context) {
    final nomController = TextEditingController();
    final prenomController = TextEditingController();
    final ageController = TextEditingController();
    String? selectedClasse;
    
    final classes = [
      'Maternelle',
      'SIL', 'CP', 'CE1', 'CE2', 'CM1', 'CM2',
      '6ème', '5ème', '4ème', '3ème',
      '2nde', '1ère', 'Tle',
    ];

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Ajouter un enfant',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B46C1),
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom
                    const Text(
                      'Nom',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nomController,
                      decoration: InputDecoration(
                        hintText: 'Ex: Dupont',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Prénom
                    const Text(
                      'Prénom',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: prenomController,
                      decoration: InputDecoration(
                        hintText: 'Ex: Jean',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Âge
                    const Text(
                      'Âge',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Ex: 12',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Classe
                    const Text(
                      'Classe',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedClasse,
                      decoration: InputDecoration(
                        hintText: 'Sélectionner une classe',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: classes.map((classe) {
                        return DropdownMenuItem(
                          value: classe,
                          child: Text(classe),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedClasse = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    nomController.dispose();
                    prenomController.dispose();
                    ageController.dispose();
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text(
                    'Annuler',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Validation
                    if (nomController.text.trim().isEmpty ||
                        prenomController.text.trim().isEmpty ||
                        ageController.text.trim().isEmpty ||
                        selectedClasse == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Veuillez remplir tous les champs'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final age = int.tryParse(ageController.text.trim());
                    if (age == null || age < 3 || age > 25) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Âge invalide (3-25 ans)'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Récupérer l'ID du parent connecté
                    final parentId = FirebaseAuth.instance.currentUser?.uid;
                    if (parentId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Erreur : utilisateur non connecté'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    try {
                      // Créer le nom complet
                      final nomComplet = '${prenomController.text.trim()} ${nomController.text.trim()}';
                      
                      // Ajouter l'enfant à Firestore
                      final eleveRef = await FirebaseFirestore.instance.collection('eleves').add({
                        'nomComplet': nomComplet,
                        'nom': nomController.text.trim(),
                        'prenom': prenomController.text.trim(),
                        'age': age,
                        'classeName': selectedClasse,
                        'classeId': selectedClasse?.toLowerCase().replaceAll(' ', '_') ?? '',
                        'parentId': parentId,
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      // Fermer le dialog
                      nomController.dispose();
                      prenomController.dispose();
                      ageController.dispose();
                      Navigator.of(dialogContext).pop();

                      // Afficher un message de succès et rediriger vers la recherche de prof
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$nomComplet ajouté avec succès'),
                            backgroundColor: const Color(0xFF6B46C1),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        
                        // Redirection vers le flow de recherche de professeur
                        await Future.delayed(const Duration(milliseconds: 500));
                        
                        if (context.mounted) {
                          Navigator.pushNamed(
                            context,
                            '/parent/recherche-prof',
                            arguments: {
                              'eleveId': eleveRef.id,
                              'eleveNom': nomComplet,
                              'eleveClasse': selectedClasse,
                              'eleveAge': age,
                            },
                          );
                        }
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Erreur : $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B46C1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Ajouter',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// MODÈLE ELEVE (si non défini ailleurs)
// ============================================================================

class Eleve {
  final String id;
  final String nomComplet;
  final String classeName;
  final int age;
  final String classeId;
  final String parentId;

  Eleve({
    required this.id,
    required this.nomComplet,
    required this.classeName,
    required this.age,
    required this.classeId,
    required this.parentId,
  });

  factory Eleve.fromMap(Map<String, dynamic> data, String id) {
    return Eleve(
      id: id,
      nomComplet: data['nomComplet'] ?? '',
      classeName: data['classeName'] ?? '',
      age: data['age'] ?? 0,
      classeId: data['classeId'] ?? '',
      parentId: data['parentId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nomComplet': nomComplet,
      'classeName': classeName,
      'age': age,
      'classeId': classeId,
      'parentId': parentId,
    };
  }
}

// ============================================================================
// ÉCRAN DÉTAIL ENFANT - AVEC SES DEMANDES DE COURS
// ============================================================================

class EnfantDetailScreenFirestore extends StatelessWidget {
  final Eleve eleve;

  const EnfantDetailScreenFirestore({
    Key? key,
    required this.eleve,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          eleve.nomComplet,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // Bouton Debug
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.orange),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DebugDemandesScreen(),
                ),
              );
            },
            tooltip: 'Debug',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black),
            onPressed: () {
              // TODO: Options (modifier, supprimer)
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('demandes')
            .where('parentId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            // .where('eleveId', isEqualTo: eleve.id)  // Temporairement désactivé
            // .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          print('🔍 Recherche demandes pour parent: ${FirebaseAuth.instance.currentUser?.uid}');
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6B46C1),
              ),
            );
          }

          if (snapshot.hasError) {
            print('❌ Erreur Firestore: ${snapshot.error}');
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${snapshot.error}'),
                ],
              ),
            );
          }

          final demandes = snapshot.data?.docs ?? [];
          print('📊 Nombre de demandes trouvées: ${demandes.length}');
          
          // Afficher toutes les demandes pour debug
          for (var doc in demandes) {
            final data = doc.data() as Map<String, dynamic>;
            print('   📄 Demande ${doc.id}:');
            print('      - parentId: ${data['parentId']}');
            print('      - eleveId: ${data['eleveId']}');
            print('      - eleveNom: ${data['eleveNom']}');
            print('      - matiere: ${data['matiere']}');
          }
          
          print('🎯 Élève actuel:');
          print('   - id: ${eleve.id}');
          print('   - nomComplet: ${eleve.nomComplet}');
          
          // Filtrer côté client pour cet élève
          final demandesEleve = demandes.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final demandeEleveId = data['eleveId'] ?? '';
            final demandeEleveNom = data['eleveNom'] ?? '';
            print('   🔍 Comparaison: eleveId="$demandeEleveId" vs "${eleve.id}" | eleveNom="$demandeEleveNom" vs "${eleve.nomComplet}"');
            // Accepter si eleveId correspond OU si eleveNom correspond
            return demandeEleveId == eleve.id || 
                   demandeEleveNom == eleve.nomComplet;
          }).toList();
          
          print('✅ Demandes filtrées pour ${eleve.nomComplet}: ${demandesEleve.length}');

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Carte info élève
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6B46C1), Color(0xFF9D7BE8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: Center(
                          child: Text(
                            eleve.nomComplet.isNotEmpty
                                ? eleve.nomComplet[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        eleve.nomComplet,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${eleve.classeName} • ${eleve.age} ans',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Section Demandes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Demandes de cours',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/parent/recherche-prof',
                            arguments: {
                              'eleveId': eleve.id,
                              'eleveNom': eleve.nomComplet,
                              'eleveClasse': eleve.classeName,
                              'eleveAge': eleve.age,
                            },
                          );
                        },
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Color(0xFF6B46C1),
                        ),
                        label: const Text(
                          'Nouvelle demande',
                          style: TextStyle(
                            color: Color(0xFF6B46C1),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Liste des demandes
                if (demandesEleve.isEmpty)
                  Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 60,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune demande de cours',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Créez une demande pour trouver un professeur',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: demandesEleve.length,
                    itemBuilder: (context, index) {
                      final demande = demandesEleve[index].data() as Map<String, dynamic>;
                      final demandeId = demandesEleve[index].id;
                      return _buildDemandeCard(context, demande, demandeId);
                    },
                  ),

                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/parent/recherche-prof',
            arguments: {
              'eleveId': eleve.id,
              'eleveNom': eleve.nomComplet,
              'eleveClasse': eleve.classeName,
              'eleveAge': eleve.age,
            },
          );
        },
        backgroundColor: const Color(0xFF6B46C1),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nouvelle demande',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildDemandeCard(BuildContext context, Map<String, dynamic> demande, String demandeId) {
    final statut = demande['statut'] ?? 'en_attente';
    final matiere = demande['matiere'] ?? 'Matière non spécifiée';
    final professeurNom = demande['professeurNom'] ?? 'Prof. En sélection';
    final montant = demande['montant'] ?? 0;
    final frequence = demande['frequence'] ?? '';
    final dateDebut = demande['dateDebut'] ?? '';

    Color statutColor;
    String statutText;
    IconData statutIcon;

    switch (statut) {
      case 'acceptee':
        statutColor = const Color(0xFF10B981);
        statutText = 'Acceptée';
        statutIcon = Icons.check_circle;
        break;
      case 'en_cours':
        statutColor = const Color(0xFF3B82F6);
        statutText = 'En cours de traitement';
        statutIcon = Icons.hourglass_empty;
        break;
      case 'refusee':
        statutColor = const Color(0xFFEF4444);
        statutText = 'Refusée';
        statutIcon = Icons.cancel;
        break;
      default:
        statutColor = const Color(0xFFF59E0B);
        statutText = 'En attente';
        statutIcon = Icons.pending;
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
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigation vers détail de la demande
            Navigator.pushNamed(
              context,
              '/parent/demande-detail',
              arguments: {'demandeId': demandeId},
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête avec statut
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statutColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statutIcon, size: 16, color: statutColor),
                          const SizedBox(width: 6),
                          Text(
                            statutText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statutColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (montant > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$montant FCFA',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Professeur et matière
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Color(0xFF6B46C1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            professeurNom,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            matiere,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (frequence.isNotEmpty || dateDebut.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  
                  // Informations supplémentaires
                  if (dateDebut.isNotEmpty)
                    _buildInfoRow(Icons.calendar_today, 'Début souhaité', dateDebut),
                  
                  if (frequence.isNotEmpty)
                    _buildInfoRow(Icons.schedule, 'Fréquence', frequence),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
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
}