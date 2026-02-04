import 'package:flutter/material.dart';
import 'missions_prof_screen.dart';
import '../../utils/snackbar_helper.dart';

class ProgrammeCoursScreen extends StatefulWidget {
  final Mission mission;

  const ProgrammeCoursScreen({Key? key, required this.mission}) : super(key: key);

  @override
  State<ProgrammeCoursScreen> createState() => _ProgrammeCoursScreenState();
}

class _ProgrammeCoursScreenState extends State<ProgrammeCoursScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final TextEditingController _frequencyController = TextEditingController();
  final TextEditingController _availabilityController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _remunerationController = TextEditingController();

  bool _showExpandedFields = false;

  @override
  void initState() {
    super.initState();
    // Pré-remplir avec les données de la mission
    _frequencyController.text = widget.mission.schedule ?? '2 séances d\'1h30 par semaine';
    _locationController.text = widget.mission.location ?? '';
    _remunerationController.text = 'La prochaine heure soit environ 21.600/mois';
    
    if (widget.mission.availability != null) {
      _availabilityController.text = widget.mission.availability!.entries
          .map((e) => '${e.key} de ${e.value}')
          .join('\n');
    }
  }

  @override
  void dispose() {
    _frequencyController.dispose();
    _availabilityController.dispose();
    _locationController.dispose();
    _remunerationController.dispose();
    super.dispose();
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
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final TimeOfDay? timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF6B46C1),
              ),
            ),
            child: child!,
          );
        },
      );

      if (timePicked != null) {
        setState(() {
          selectedDate = picked;
          selectedTime = timePicked;
          _showExpandedFields = true;
        });
      }
    }
  }

  String _formatDateTime() {
    if (selectedDate == null || selectedTime == null) return '';
    
    final day = selectedDate!.day.toString().padLeft(2, '0');
    final month = selectedDate!.month.toString().padLeft(2, '0');
    final year = selectedDate!.year;
    final hour = selectedTime!.hour.toString().padLeft(2, '0');
    final minute = selectedTime!.minute.toString().padLeft(2, '0');
    
    return '$day/$month/$year à $hour:$minute';
  }

  void _saveProgramme() {
    if (selectedDate == null || selectedTime == null) {
      SnackBarHelper.showError(
            context,
            message: 'Veuillez sélectionner une date',
          );
      return;
    }

    // Afficher message de succès
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Color(0xFF059669),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Succès !',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Le 1er cours a bien été programmé',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        );
      },
    );

    // Fermer automatiquement après 2 secondes
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pop(); // Fermer le dialog
      Navigator.of(context).pop(); // Retourner à l'écran précédent
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.mission.studentName,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Famille
              Text(
                'Famille : ${widget.mission.family}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),

              // Photo élève
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.person, size: 50, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),

              // Badge niveau
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF60A5FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.mission.level,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Matière
              Text(
                widget.mission.subject,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B46C1),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),

              // Bouton principal
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Ce bouton n'est plus fonctionnel ici, on définit tout en dessous
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B46C1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Définir le programme',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section Traitement
              _buildSectionHeader(),
              const SizedBox(height: 16),

              // Date 1er cours
              _buildDateSelector(),
              
              if (_showExpandedFields) ...[
                const SizedBox(height: 16),
                _buildTextField(
                  'Fréquence',
                  _frequencyController,
                  Icons.access_time,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  'Disponibilité de l\'élève',
                  _availabilityController,
                  Icons.access_time,
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  'Lieu',
                  _locationController,
                  Icons.location_on,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  'Rémunération',
                  _remunerationController,
                  Icons.attach_money,
                ),
                const SizedBox(height: 16),
                _buildContactRow(),
              ],
              
              const SizedBox(height: 24),

              // Boutons d'action
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Navigation vers Messages
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFF6B46C1), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Écrire au parent',
                        style: TextStyle(
                          color: Color(0xFF6B46C1),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveProgramme,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B46C1),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Programme',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  Widget _buildSectionHeader() {
    return Row(
      children: [
        const Icon(Icons.circle, size: 12, color: Colors.orange),
        const SizedBox(width: 12),
        const Text(
          'Traitement',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selectedDate != null ? const Color(0xFF6B46C1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 20,
              color: selectedDate != null ? Colors.white : const Color(0xFF6B46C1),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedDate != null ? _formatDateTime() : 'Date 1er cours',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: selectedDate != null ? Colors.white : Colors.black,
                ),
              ),
            ),
            if (selectedDate != null)
              TextButton(
                onPressed: _selectDate,
                child: const Text(
                  'Modifier',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildContactRow() {
    return Row(
      children: [
        const Icon(Icons.phone, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        const Text(
          'Contact',
          style: TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}