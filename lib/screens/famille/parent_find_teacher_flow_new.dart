import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';
import '../../utils/cameroon_education.dart';
import '../../models/matiere_selection.dart';
import '../../widgets/assistance_bottom_sheet.dart';
import '../../screens/famille/disponibilites_screen.dart';
// ============================================================================
// ÉCRAN DE RECHERCHE DE PROFESSEUR - VERSION MISE À JOUR AVEC SAUVEGARDE
// ============================================================================

class SearchTeacherScreenNew extends StatefulWidget {
  final String? eleveId;
  final String? eleveNom;
  final String? elevePrenom;
  final int? eleveAge;
  final String? classeId;
  final String? classeName;
  final String? cycleId;
  
  const SearchTeacherScreenNew({
    Key? key,
    this.eleveId,
    this.eleveNom,
    this.elevePrenom,
    this.eleveAge,
    this.classeId,
    this.classeName,
    this.cycleId,
  }) : super(key: key);

  @override
  State<SearchTeacherScreenNew> createState() => _SearchTeacherScreenNewState();
}

class _SearchTeacherScreenNewState extends State<SearchTeacherScreenNew> {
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
    
    // Pré-remplir si on vient d'un enfant existant
    if (widget.elevePrenom != null) {
      _prenomController.text = widget.elevePrenom!;
    }
    if (widget.classeName != null) {
      _classeSelectionnee = widget.classeName;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre
              const Text(
                'Trouvez le meilleur professeur',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Rapide et facile',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF7C3AED),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),

              // Prénom de l'élève
              _buildTextField(
                controller: _prenomController,
                label: 'Prénom de l\'élève',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer le prénom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Classe avec menu déroulant
              _buildDropdown(
                label: 'Classe',
                icon: Icons.school,
                value: _classeSelectionnee,
                items: CameroonEducation.toutesLesClasses,
                onChanged: (value) {
                  setState(() {
                    _classeSelectionnee = value;
                    _matieresSelectionnees.clear();
                  });
                  _calculerPrixEstime();
                },
              ),
              const SizedBox(height: 16),

              // Sélection des matières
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
                      const Icon(Icons.attach_money, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Prix estimé par mois',
                              style: TextStyle(color: Colors.white, fontSize: 13),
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
          borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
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
          borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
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
              style: TextStyle(fontSize: 13, color: Colors.grey),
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
        border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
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
                      style: TextStyle(fontSize: 12, color: Colors.black54),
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
                            .map((h) => DropdownMenuItem(value: h, child: Text('$h h')))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _matieresSelectionnees[index] = matiere.copyWith(nombreHeures: value);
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
                      style: TextStyle(fontSize: 12, color: Colors.black54),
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
                            .map((s) => DropdownMenuItem(value: s, child: Text('$s')))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _matieresSelectionnees[index] = matiere.copyWith(nombreSeances: value);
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
                          _matieresSelectionnees.add(MatiereSelection(nom: matiere));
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

  void _handleContinue() {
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

    // Navigation vers DisponibilitesScreenWithSave avec tous les paramètres
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DisponibilitesScreenWithSave(
          eleveId: widget.eleveId ?? '',
          eleveNom: widget.eleveNom ?? _prenomController.text.split(' ').last,
          elevePrenom: widget.elevePrenom ?? _prenomController.text.split(' ').first,
          eleveAge: widget.eleveAge ?? 10,
          classeId: widget.classeId ?? '',
          classeName: _classeSelectionnee ?? '',
          cycleId: widget.cycleId ?? '',
          matieresSelectionnees: _matieresSelectionnees,
          prixEstime: _prixEstime,
        ),
      ),
    );
  }
}