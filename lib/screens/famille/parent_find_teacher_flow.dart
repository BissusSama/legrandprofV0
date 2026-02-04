import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// IMPORTANT: Importer le système enfants et messages pour la bottom nav
import 'parent_enfants_messages_system.dart';
import '../../utils/snackbar_helper.dart';
import '../../utils/cameroon_education.dart';
import '../../models/matiere_selection.dart';
import '../../widgets/assistance_bottom_sheet.dart';

// ============================================================================
// PAGE D'ACCUEIL PARENT - Avec Bottom Nav Violette
// ============================================================================

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({Key? key}) : super(key: key);

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header avec logo et notifications
              _buildHeader(context),
              
              const SizedBox(height: 24),
              
              // Barre de recherche
              _buildSearchBar(context),
              
              const SizedBox(height: 32),
              
              // Section Top 8 matières
              _buildTopMatieres(context),
              
              const SizedBox(height: 32),
              
              // Section Offres spéciales
              _buildOffresSpeciales(context),
              
              const SizedBox(height: 100), // Espace pour la bottom nav
            ],
          ),
        ),
      ),
      // BOTTOM NAV VIOLETTE (conforme à vos maquettes)
      bottomNavigationBar: _buildBottomNavBar(context, 0), // Index 0 = Accueil
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.school,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'LeGrandProf',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          
          // Notifications
          IconButton(
            icon: Stack(
              children: [
                const Icon(
                  Icons.notifications_outlined,
                  color: Colors.black87,
                  size: 28,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {
              // TODO: Ouvrir notifications
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () {
          // Navigation vers le formulaire de recherche complet
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SearchTeacherScreen(),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
          child: Row(
            children: [
              const Icon(
                Icons.search,
                color: Colors.grey,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Rechercher un professeur...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopMatieres(BuildContext context) {
    final List<Map<String, dynamic>> matieres = [
      {'nom': 'Maths', 'icon': Icons.calculate, 'color': const Color(0xFF7C3AED)},
      {'nom': 'Français', 'icon': Icons.menu_book, 'color': const Color(0xFF10B981)},
      {'nom': 'Anglais', 'icon': Icons.language, 'color': const Color(0xFFEF4444)},
      {'nom': 'Physique', 'icon': Icons.science, 'color': const Color(0xFF3B82F6)},
      {'nom': 'Chimie', 'icon': Icons.biotech, 'color': const Color(0xFFF59E0B)},
      {'nom': 'SVT', 'icon': Icons.eco, 'color': const Color(0xFF10B981)},
      {'nom': 'Histoire', 'icon': Icons.history_edu, 'color': const Color(0xFF8B5CF6)},
      {'nom': 'Géo', 'icon': Icons.public, 'color': const Color(0xFF06B6D4)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Top 8 matières',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: matieres.length,
            itemBuilder: (context, index) {
              final matiere = matieres[index];
              return _buildMatiereCard(
                context,
                matiere['nom'],
                matiere['icon'],
                matiere['color'],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMatiereCard(
    BuildContext context,
    String nom,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 90,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        onTap: () {
          // Navigation vers recherche avec matière pré-sélectionnée
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SearchTeacherScreen(
                preselectedMatiere: nom,
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                nom,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOffresSpeciales(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Offres spéciales',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildOffreCard(
                'Premier cours gratuit',
                'Pour tout nouvel élève',
                const Color(0xFF7C3AED),
                Icons.card_giftcard,
              ),
              const SizedBox(width: 12),
              _buildOffreCard(
                '-20% sur les packs',
                'Pack de 10 heures',
                const Color(0xFF10B981),
                Icons.local_offer,
              ),
              const SizedBox(width: 12),
              _buildOffreCard(
                'Profs certifiés',
                'Tous niveaux',
                const Color(0xFF3B82F6),
                Icons.verified,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOffreCard(
    String titre,
    String description,
    Color color,
    IconData icon,
  ) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            titre,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ÉCRAN DE RECHERCHE DE PROFESSEUR (Point d'entrée du flux)
// ============================================================================

class SearchTeacherScreen extends StatefulWidget {
  final String? preselectedMatiere;
  
  const SearchTeacherScreen({
    Key? key,
    this.preselectedMatiere,
  }) : super(key: key);

  @override
  State<SearchTeacherScreen> createState() => _SearchTeacherScreenState();
}

class _SearchTeacherScreenState extends State<SearchTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _prenomController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  
  // Sélections
  String? _classeSelectionnee;
  List<MatiereSelection> _matieresSelectionnees = [];
  
  // Prix estimé
  double? _prixEstime;
  
  @override
  void initState() {
    super.initState();
    if (widget.preselectedMatiere != null) {
      _matieresSelectionnees.add(
        MatiereSelection(nom: widget.preselectedMatiere!),
      );
    }
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }

  void _calculerPrixEstime() {
    if (_matieresSelectionnees.isEmpty) {
      setState(() {
        _prixEstime = null;
      });
      return;
    }

    // Calcul du prix basé sur les heures totales
    double tarifHoraire = 2000; // Prix de base
    
    // Ajustement selon la classe
    if (_classeSelectionnee != null) {
      if (_classeSelectionnee!.contains('Terminale') ||
          _classeSelectionnee!.contains('1ère')) {
        tarifHoraire += 500;
      }
    }
    
    // Calcul du total d'heures par semaine
    double heuresParSemaine = 0;
    for (var matiere in _matieresSelectionnees) {
      heuresParSemaine += matiere.heuresParSemaine;
    }
    
    // Prix mensuel (4 semaines)
    setState(() {
      _prixEstime = tarifHoraire * heuresParSemaine * 4;
    });
  }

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
        title: const Text(
          'Recherche de professeur',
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
        child: Form(
          key: _formKey,
          onChanged: _calculerPrixEstime,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre
              const Text(
                'Informations de l\'élève',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              // Prénom
              _buildTextField(
                controller: _prenomController,
                label: 'Prénom de l\'élève',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer le prénom';
                  }
                  if (value.trim().contains(RegExp(r'\s{2,}'))) {
                    return 'Pas d\'espaces multiples';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Classe (menu déroulant)
              _buildDropdown(
                label: 'Classe',
                icon: Icons.school,
                value: _classeSelectionnee,
                items: CameroonEducation.toutesLesClasses,
                onChanged: (value) {
                  setState(() {
                    _classeSelectionnee = value;
                    // Réinitialiser les matières si la classe change
                    _matieresSelectionnees.clear();
                  });
                  _calculerPrixEstime();
                },
              ),
              const SizedBox(height: 16),

              // Section Matières avec sélection multiple
              _buildMatieresSection(),
              
              const SizedBox(height: 16),

              // Téléphone
              _buildTextField(
                controller: _telephoneController,
                label: 'Numéro de téléphone',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer le téléphone';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Adresse
              _buildTextField(
                controller: _adresseController,
                label: 'Adresse (quartier)',
                icon: Icons.location_on,
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer l\'adresse';
                  }
                  return null;
                },
              ),

              // Prix estimé
              if (_prixEstime != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7C3AED).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.attach_money,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Prix estimé par mois',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_prixEstime!.toStringAsFixed(0)} FCFA',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Bouton Continuer
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    if (_matieresSelectionnees.isEmpty) {
                      SnackBarHelper.showError(
                        context,
                        message: 'Veuillez sélectionner au moins une matière',
                      );
                      return;
                    }

                    // Vérifier que toutes les matières ont au moins 1 séance
                    final matieresInvalides = _matieresSelectionnees
                        .where((m) => m.nombreSeances < 1)
                        .toList();

                    if (matieresInvalides.isNotEmpty) {
                      SnackBarHelper.showError(
                        context,
                        message: 'Chaque matière doit avoir au moins 1 séance par semaine',
                      );
                      return;
                    }

                    // Navigation vers le profil comportemental avec les matières
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfilComportementalScreen(
                          prenomEleve: _prenomController.text,
                          matieres: _matieresSelectionnees,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continuer',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatieresSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Matières',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              TextButton.icon(
                onPressed: _classeSelectionnee == null
                    ? null
                    : () => _showMatiereSelectionDialog(),
                icon: const Icon(Icons.add_circle_outline, size: 20),
                label: const Text('Ajouter'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF7C3AED),
                ),
              ),
            ],
          ),
          
          if (_classeSelectionnee == null) ...[
            const SizedBox(height: 8),
            const Text(
              'Veuillez d\'abord sélectionner une classe',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          
          if (_matieresSelectionnees.isEmpty && _classeSelectionnee != null) ...[
            const SizedBox(height: 8),
            const Text(
              'Aucune matière sélectionnée',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
          
          if (_matieresSelectionnees.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._matieresSelectionnees.asMap().entries.map((entry) {
              final index = entry.key;
              final matiere = entry.value;
              return _buildMatiereCard(matiere, index);
            }).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildMatiereCard(MatiereSelection matiere, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF7C3AED).withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF7C3AED).withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  matiere.nom,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                color: Colors.red,
                onPressed: () {
                  setState(() {
                    _matieresSelectionnees.removeAt(index);
                  });
                  _calculerPrixEstime();
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Heures par séance',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<int>(
                        value: matiere.nombreHeures,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: List.generate(5, (i) => i + 1)
                            .map((h) => DropdownMenuItem(
                                  value: h,
                                  child: Text('$h h'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _matieresSelectionnees[index] = matiere.copyWith(
                              nombreHeures: value,
                            );
                          });
                          _calculerPrixEstime();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Séances/semaine',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<int>(
                        value: matiere.nombreSeances,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: List.generate(7, (i) => i + 1)
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text('$s'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _matieresSelectionnees[index] = matiere.copyWith(
                              nombreSeances: value,
                            );
                          });
                          _calculerPrixEstime();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Total: ${matiere.heuresParSemaine} h/semaine',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF7C3AED),
            ),
          ),
        ],
      ),
    );
  }

  void _showMatiereSelectionDialog() {
    final matieresDisponibles = _classeSelectionnee != null
        ? CameroonEducation.getMatieresPourClasse(_classeSelectionnee!)
        : [];

    // Filtrer les matières déjà sélectionnées
    final matieresNonSelectionnees = matieresDisponibles
        .where((m) => !_matieresSelectionnees.any((ms) => ms.nom == m))
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sélectionner une matière'),
        content: SizedBox(
          width: double.maxFinite,
          child: matieresNonSelectionnees.isEmpty
              ? const Text('Toutes les matières ont été sélectionnées')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: matieresNonSelectionnees.length,
                  itemBuilder: (context, index) {
                    final matiere = matieresNonSelectionnees[index];
                    return ListTile(
                      title: Text(matiere),
                      onTap: () {
                        setState(() {
                          _matieresSelectionnees.add(
                            MatiereSelection(nom: matiere),
                          );
                        });
                        _calculerPrixEstime();
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF7C3AED)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF7C3AED),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF7C3AED)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF7C3AED),
            width: 2,
          ),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez sélectionner $label';
        }
        return null;
      },
    );
  }
}

// ============================================================================
// ÉCRAN PROFIL COMPORTEMENTAL - Avec notes par matière
// ============================================================================

class ProfilComportementalScreen extends StatefulWidget {
  final String prenomEleve;
  final List<MatiereSelection> matieres;

  const ProfilComportementalScreen({
    Key? key,
    required this.prenomEleve,
    required this.matieres,
  }) : super(key: key);

  @override
  State<ProfilComportementalScreen> createState() => _ProfilComportementalScreenState();
}

class _ProfilComportementalScreenState extends State<ProfilComportementalScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _notesControllers = {};
  final TextEditingController _moyenneGeneraleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Créer un controller pour chaque matière
    for (var matiere in widget.matieres) {
      _notesControllers[matiere.nom] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    _moyenneGeneraleController.dispose();
    super.dispose();
  }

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
          'Profil de ${widget.prenomEleve}',
          style: const TextStyle(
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre
              const Text(
                'Informations académiques',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Notes de ${widget.prenomEleve} par matière',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Section des notes par matière
              Container(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C3AED).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.grade,
                            color: Color(0xFF7C3AED),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Notes par matière',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Entrez la dernière note obtenue (sur 20)',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Liste des matières avec champ de note
                    ...widget.matieres.map((matiere) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildNoteField(matiere.nom),
                      );
                    }).toList(),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Moyenne générale
              Container(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.analytics,
                            color: Color(0xFF10B981),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Moyenne générale',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Dernière moyenne générale (sur 20)',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _moyenneGeneraleController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Moyenne générale',
                        hintText: 'Ex: 14.5',
                        prefixIcon: const Icon(
                          Icons.star,
                          color: Color(0xFF10B981),
                        ),
                        suffixText: '/ 20',
                        filled: true,
                        fillColor: const Color(0xFFF5F5F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF10B981),
                            width: 2,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.red),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez entrer la moyenne générale';
                        }
                        final note = double.tryParse(value.trim().replaceAll(',', '.'));
                        if (note == null) {
                          return 'Veuillez entrer un nombre valide';
                        }
                        if (note < 0 || note > 20) {
                          return 'La note doit être entre 0 et 20';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Bouton Continuer
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continuer',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteField(String matiere) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          matiere,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _notesControllers[matiere],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Ex: 15.5',
            suffixText: '/ 20',
            filled: true,
            fillColor: const Color(0xFFF5F5F7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF7C3AED),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Veuillez entrer la note';
            }
            final note = double.tryParse(value.trim().replaceAll(',', '.'));
            if (note == null) {
              return 'Nombre invalide';
            }
            if (note < 0 || note > 20) {
              return 'Note entre 0 et 20';
            }
            return null;
          },
        ),
      ],
    );
  }

  void _handleContinue() {
    if (_formKey.currentState!.validate()) {
      // Récupérer toutes les notes
      final Map<String, double> notes = {};
      for (var entry in _notesControllers.entries) {
        final note = double.tryParse(entry.value.text.trim().replaceAll(',', '.'));
        if (note != null) {
          notes[entry.key] = note;
        }
      }
      
      final moyenneGenerale = double.tryParse(
        _moyenneGeneraleController.text.trim().replaceAll(',', '.')
      );
      
      // Afficher un message de succès
      SnackBarHelper.showSuccess(
        context,
        message: 'Profil académique enregistré avec succès !',
      );
      
      // Navigation vers la suite du flux (disponibilités, etc.)
      // Pour l'instant, retour à l'accueil
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/parent',
        (route) => false,
      );
    }
  }
}

// ============================================================================
// BOTTOM NAVIGATION BAR (Commune à tous les écrans parent)
// ============================================================================

Widget _buildBottomNavBar(BuildContext context, int currentIndex) {
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFF7C3AED),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 10,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context,
              icon: Icons.home,
              index: 0,
              currentIndex: currentIndex,
              onTap: () {
                if (currentIndex != 0) {
                  Navigator.pushReplacementNamed(context, '/parent');
                }
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.people,
              index: 1,
              currentIndex: currentIndex,
              onTap: () {
                if (currentIndex != 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MesEnfantsScreen(),
                    ),
                  );
                }
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.chat_bubble_outline,
              index: 2,
              currentIndex: currentIndex,
              onTap: () {
                if (currentIndex != 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MessagesParentScreen(),
                    ),
                  );
                }
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.person,
              index: 3,
              currentIndex: currentIndex,
              onTap: () {
                SnackBarHelper.showInfo(
            context,
            message: 'Profil à venir...',
          );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildNavItem(
  BuildContext context, {
  required IconData icon,
  required int index,
  required int currentIndex,
  required VoidCallback onTap,
}) {
  final isSelected = index == currentIndex;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: isSelected ? 28 : 24,
      ),
    ),
  );
}