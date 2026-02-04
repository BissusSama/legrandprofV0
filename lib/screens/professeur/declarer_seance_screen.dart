import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class DeclarerSeanceScreen extends StatefulWidget {
  const DeclarerSeanceScreen({Key? key}) : super(key: key);

  @override
  State<DeclarerSeanceScreen> createState() => _DeclarerSeanceScreenState();
}

class _DeclarerSeanceScreenState extends State<DeclarerSeanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rapportController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedDuration = '1 heure 30 minutes';
  
  final List<String> _durations = [
    '30 minutes',
    '1 heure',
    '1 heure 30 minutes',
    '2 heures',
    '2 heures 30 minutes',
    '3 heures',
  ];

  @override
  void dispose() {
    _rapportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Rapport de séance',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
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
              // Sélection de la date
              const Text(
                'Séance du :',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Jour
                  Expanded(
                    child: _buildDateButton(
                      '${_selectedDate.day}',
                      () => _selectDate(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Mois
                  Expanded(
                    child: _buildDateButton(
                      _getMonthName(_selectedDate.month),
                      () => _selectDate(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Année
                  Expanded(
                    child: _buildDateButton(
                      '${_selectedDate.year}',
                      () => _selectDate(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Heure
                  Expanded(
                    child: _buildDateButton(
                      '${_selectedTime.hour}',
                      () => _selectTime(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Minutes
                  Expanded(
                    child: _buildDateButton(
                      '${_selectedTime.minute.toString().padLeft(2, '0')}',
                      () => _selectTime(),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Durée de la séance
              const Text(
                'Durée de la séance :',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDuration,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                    items: _durations.map((String duration) {
                      return DropdownMenuItem<String>(
                        value: duration,
                        child: Text(
                          duration,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedDuration = newValue;
                        });
                      }
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Rapport de séance
              const Text(
                'Rapport de séance :',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _rapportController,
                maxLines: 10,
                decoration: InputDecoration(
                  hintText: 'Rédigez ici le rapport de votre séance de cours. Dites-nous ce que vous avez fait pendant la séance, et décrivez la progression de l\'élève. Vous pourriez aussi faire mention de ce que vous n\'avez pas fait, cours de classe manquants, ...) Précisez aussi l\'intérêt et/ou les progrès...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textLight,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez rédiger un rapport';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Bouton joindre fichier
              OutlinedButton.icon(
                onPressed: () {
                  // Action pour joindre un fichier
                },
                icon: const Icon(Icons.attach_file),
                label: const Text('Joindre un fichier (optionnel)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Bouton confirmer
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirmer',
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

  Widget _buildDateButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
    ];
    return months[month - 1];
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Confirmation',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Voulez-vous enregistrer ce rapport de séance ?',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Ferme le dialog
                Navigator.pop(context); // Retour à l'écran précédent
                SnackBarHelper.showSuccess(
            context,
            message: 'Rapport de séance enregistré avec succès',
          );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Confirmer'),
            ),
          ],
        ),
      );
    }
  }
}