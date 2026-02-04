import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/eleve_service.dart';
import '../../utils/snackbar_helper.dart';

class AddEleveScreen extends StatefulWidget {
  const AddEleveScreen({Key? key}) : super(key: key);

  @override
  State<AddEleveScreen> createState() => _AddEleveScreenState();
}

class _AddEleveScreenState extends State<AddEleveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final EleveService _eleveService = EleveService();
  
  DateTime? _dateNaissance;
  String? _selectedClasseId;
  String? _selectedClasseName;
  String? _selectedCycleId;
  
  bool _isLoading = false;
  List<Map<String, dynamic>> _classes = [];

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('classes')
          .orderBy('ordre')
          .get();
      
      setState(() {
        _classes = snapshot.docs.map((doc) {
          return {
            'classeId': doc.id,
            'nom': doc.data()['nom'],
            'cycleId': doc.data()['cycleId'],
            'cycleName': doc.data()['cycleName'],
          };
        }).toList();
      });
    } catch (e) {
      SnackBarHelper.showError(context, message: 'Erreur chargement classes: $e');
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _dateNaissance = picked;
      });
    }
  }

  Future<void> _createEleve() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_dateNaissance == null) {
      SnackBarHelper.showError(context, message: 'Veuillez sélectionner une date de naissance');
      return;
    }

    if (_selectedClasseId == null) {
      SnackBarHelper.showError(context, message: 'Veuillez sélectionner une classe');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final eleveId = await _eleveService.createEleve(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        dateNaissance: _dateNaissance!,
        classeId: _selectedClasseId!,
        classeName: _selectedClasseName!,
        cycleId: _selectedCycleId!,
      );

      if (mounted) {
        SnackBarHelper.showSuccess(
          context,
          message: 'Élève ajouté avec succès !',
        );
        
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(
          context,
          message: 'Erreur: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ajouter un enfant',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informations de l\'enfant',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Prénom
              TextFormField(
                controller: _prenomController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Prénom',
                  hintText: 'Ex: Jean',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le prénom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nom
              TextFormField(
                controller: _nomController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Nom',
                  hintText: 'Ex: Dupont',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date de naissance
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date de naissance',
                    prefixIcon: const Icon(Icons.cake_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  child: Text(
                    _dateNaissance != null
                        ? '${_dateNaissance!.day}/${_dateNaissance!.month}/${_dateNaissance!.year}'
                        : 'Sélectionner la date',
                    style: TextStyle(
                      color: _dateNaissance != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Classe
              DropdownButtonFormField<String>(
                value: _selectedClasseId,
                decoration: InputDecoration(
                  labelText: 'Classe',
                  prefixIcon: const Icon(Icons.school_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                items: _classes.map((classe) {
                  return DropdownMenuItem<String>(
                    value: classe['classeId'],
                    child: Text('${classe['nom']} (${classe['cycleName']})'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedClasseId = value;
                    final classe = _classes.firstWhere((c) => c['classeId'] == value);
                    _selectedClasseName = classe['nom'];
                    _selectedCycleId = classe['cycleId'];
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner une classe';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Bouton Ajouter
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createEleve,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Ajouter l\'enfant',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Note informative
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF7C3AED),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Vous pourrez compléter le profil comportemental et les disponibilités plus tard.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}