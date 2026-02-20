import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/snackbar_helper.dart';
import '../../utils/cameroon_education.dart';
import '../../models/matiere_selection.dart';
import '../../widgets/assistance_bottom_sheet.dart';
import 'student_behavior_screen.dart';

class TeacherSearchScreen extends StatefulWidget {
  const TeacherSearchScreen({Key? key}) : super(key: key);

  @override
  State<TeacherSearchScreen> createState() => _TeacherSearchScreenState();
}

class _TeacherSearchScreenState extends State<TeacherSearchScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _childNameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  
  DateTime? _selectedDate;
  String? _classeSelectionnee;
  final double _pricePerHour = 2000;
  
  // Matières sélectionnées avec heures et séances
  List<MatiereSelection> _matieresSelectionnees = [];
  
  // Arguments reçus de la navigation
  String? _eleveId;
  String? _eleveNom;
  String? _eleveClasse;
  int? _eleveAge;
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Récupérer les arguments passés lors de la navigation
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _eleveId = args['eleveId'] as String?;
      _eleveNom = args['eleveNom'] as String?;
      _eleveClasse = args['eleveClasse'] as String?;
      _eleveAge = args['eleveAge'] as int?;
      
      // Pré-remplir les champs si les données sont disponibles
      if (_eleveNom != null && _childNameController.text.isEmpty) {
        _childNameController.text = _eleveNom!;
      }
      if (_eleveClasse != null && _classeSelectionnee == null) {
        setState(() {
          _classeSelectionnee = _eleveClasse;
        });
      }
      
      print('🎯 Arguments reçus dans TeacherSearchScreen:');
      print('   - eleveId: $_eleveId');
      print('   - eleveNom: $_eleveNom');
      print('   - eleveClasse: $_eleveClasse');
      print('   - eleveAge: $_eleveAge');
    }
  }
  
  @override
  void dispose() {
    _childNameController.dispose();
    _dateController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  double get _estimatedPrice {
    if (_matieresSelectionnees.isEmpty) return 0;
    
    double tarifHoraire = _pricePerHour;
    if (_classeSelectionnee != null &&
        (_classeSelectionnee!.contains('Terminale') ||
         _classeSelectionnee!.contains('1ère'))) {
      tarifHoraire += 500;
    }
    
    double heuresParSemaine = 0;
    for (var matiere in _matieresSelectionnees) {
      heuresParSemaine += matiere.heuresParSemaine;
    }
    
    return tarifHoraire * heuresParSemaine * 4;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6B46C1),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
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
                          _matieresSelectionnees.add(
                            MatiereSelection(nom: matiere),
                          );
                        });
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
          'Recherche',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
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
                'Le prof qu\'il vous faut est\nchez nous',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Il suffit de demander...',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B46C1),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),

              // Container blanc pour les champs
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prénom de l'élève
                    _buildSimpleTextField(
                      controller: _childNameController,
                      hintText: 'Prénom de l\'élève',
                    ),
                    const SizedBox(height: 16),

                    // Date de début
                    InkWell(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _dateController.text.isEmpty ? 'Date de début' : _dateController.text,
                              style: TextStyle(
                                fontSize: 16,
                                color: _dateController.text.isEmpty ? Colors.grey : Colors.black87,
                              ),
                            ),
                            const Icon(Icons.calendar_today, color: Colors.grey, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Classe avec dropdown
                    _buildSimpleDropdown(),
                    const SizedBox(height: 16),

                    // Matières (chips violets)
                    if (_matieresSelectionnees.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _matieresSelectionnees.map((matiere) {
                          return Chip(
                            label: Text(
                              matiere.nom,
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: const Color(0xFF6B46C1),
                            deleteIcon: const Icon(Icons.close, color: Colors.white, size: 18),
                            onDeleted: () {
                              setState(() {
                                _matieresSelectionnees.remove(matiere);
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                    ],
                    
                    // Bouton ajouter matière (dropdown icon)
                    InkWell(
                      onTap: _classeSelectionnee == null ? null : _showMatiereSelectionDialog,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _matieresSelectionnees.isEmpty ? 'Sélectionner une matière' : 'Ajouter une matière',
                              style: TextStyle(
                                fontSize: 16,
                                color: _classeSelectionnee == null ? Colors.grey : Colors.black87,
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: _classeSelectionnee == null ? Colors.grey : Colors.black54,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Lieu
                    _buildSimpleTextField(
                      controller: _locationController,
                      hintText: 'Lieu (quartier)',
                    ),
                    const SizedBox(height: 16),

                    // Fréquence par matière
                    if (_matieresSelectionnees.isNotEmpty) ...[
                      const Divider(height: 32),
                      const Text(
                        'Fréquence par matière',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Minimum 1 séance par matière',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._matieresSelectionnees.asMap().entries.map((entry) {
                        final index = entry.key;
                        final matiere = entry.value;
                        return _buildMatiereFrequence(matiere, index);
                      }).toList(),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Prix estimé (style bleu arrondi)
              if (_estimatedPrice > 0) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A5F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Prix estimé à :',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_estimatedPrice.toStringAsFixed(0)} FCFA/mois',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Soit ${_pricePerHour.toStringAsFixed(0)} FCFA/heure',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Ce prix est donné à titre estimatif et est\nsusceptible de légèrement varier',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Bouton violet
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B46C1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Trouver le meilleur prof',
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

  Widget _buildSimpleTextField({
    required TextEditingController controller,
    required String hintText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.black87),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildSimpleDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0)),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _classeSelectionnee,
          hint: const Text('Classe', style: TextStyle(color: Colors.grey)),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.black54),
          items: CameroonEducation.toutesLesClasses.map((classe) {
            return DropdownMenuItem(
              value: classe,
              child: Text(classe),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _classeSelectionnee = value;
              _matieresSelectionnees.clear();
            });
          },
        ),
      ),
    );
  }

  Widget _buildMatiereFrequence(MatiereSelection matiere, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            matiere.nom,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B46C1),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Séances/sem.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF6B46C1)),
                          onPressed: () {
                            if (matiere.nombreSeances > 1) {
                              setState(() {
                                _matieresSelectionnees[index] = matiere.copyWith(
                                  nombreSeances: matiere.nombreSeances - 1,
                                );
                              });
                            }
                          },
                        ),
                        Text(
                          '${matiere.nombreSeances}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF6B46C1)),
                          onPressed: () {
                            setState(() {
                              _matieresSelectionnees[index] = matiere.copyWith(
                                nombreSeances: matiere.nombreSeances + 1,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Durée/séance',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF6B46C1)),
                          onPressed: () {
                            if (matiere.nombreHeures > 1) {
                              setState(() {
                                _matieresSelectionnees[index] = matiere.copyWith(
                                  nombreHeures: matiere.nombreHeures - 1,
                                );
                              });
                            }
                          },
                        ),
                        Text(
                          '${matiere.nombreHeures}h30',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF6B46C1)),
                          onPressed: () {
                            setState(() {
                              _matieresSelectionnees[index] = matiere.copyWith(
                                nombreHeures: matiere.nombreHeures + 1,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleContinue() {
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

    final premiereMatiere = _matieresSelectionnees.isNotEmpty 
        ? _matieresSelectionnees.first.nom 
        : 'Matière';
    
    print('🚀 Navigation vers StudentBehaviorScreen avec eleveId: $_eleveId');
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentBehaviorScreen(
          studentName: _childNameController.text,
          studentClass: _classeSelectionnee ?? 'Classe',
          subject: premiereMatiere,
          selectedSubjects: _matieresSelectionnees,
          eleveId: _eleveId, // ✅ Transmettre l'eleveId
          eleveAge: _eleveAge,
        ),
      ),
    );
  }
}
