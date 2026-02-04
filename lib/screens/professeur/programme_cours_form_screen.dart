import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';

class ProgrammeCoursFormScreen extends StatefulWidget {
  const ProgrammeCoursFormScreen({Key? key}) : super(key: key);

  @override
  State<ProgrammeCoursFormScreen> createState() => _ProgrammeCoursFormScreenState();
}

class _ProgrammeCoursFormScreenState extends State<ProgrammeCoursFormScreen> {
  final Map<String, Map<String, dynamic>> _joursProgramme = {
    'Lundi': {'selected': false, 'heureDebut': '15h00', 'heureFin': '16h30'},
    'Mardi': {'selected': false, 'heureDebut': '15h00', 'heureFin': '16h30'},
    'Mercredi': {'selected': true, 'heureDebut': '15h00', 'heureFin': '16h30'},
    'Jeudi': {'selected': false, 'heureDebut': '15h00', 'heureFin': '16h30'},
    'Vendredi': {'selected': false, 'heureDebut': '15h00', 'heureFin': '16h30'},
    'Samedi': {'selected': true, 'heureDebut': '17h00', 'heureFin': '18h30'},
    'Dimanche': {'selected': false, 'heureDebut': '15h00', 'heureFin': '16h30'},
  };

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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            const Center(
              child: Text(
                'Programme de cours',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B4CE6),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Texte explicatif
            const Text(
              'Définissez ici le programme de cours selon que vous avez convenu avec le parent et l\'élève.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 30),

            // Liste des jours
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: _joursProgramme.keys.map((jour) {
                  return _buildJourItem(jour);
                }).toList(),
              ),
            ),

            const SizedBox(height: 30),

            // Bouton Confirmer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _confirmerProgramme();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B4CE6),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  'Confirmer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourItem(String jour) {
    final isSelected = _joursProgramme[jour]!['selected'] as bool;
    final heureDebut = _joursProgramme[jour]!['heureDebut'] as String;
    final heureFin = _joursProgramme[jour]!['heureFin'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          // Bouton + ou -
          GestureDetector(
            onTap: () {
              setState(() {
                _joursProgramme[jour]!['selected'] = !isSelected;
              });
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF6B4CE6) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF6B4CE6),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.add,
                color: isSelected ? Colors.white : const Color(0xFF6B4CE6),
                size: 20,
              ),
            ),
          ),

          const SizedBox(width: 15),

          // Nom du jour
          Expanded(
            child: Text(
              jour,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),

          // Heures (si sélectionné)
          if (isSelected) ...[
            const Text(
              'de',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _showHeurePicker(jour, 'debut'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  heureDebut,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'à',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _showHeurePicker(jour, 'fin'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  heureFin,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showHeurePicker(String jour, String type) {
    final heures = [
      '06h00', '07h00', '08h00', '09h00', '10h00', '11h00',
      '12h00', '13h00', '14h00', '15h00', '16h00', '17h00',
      '18h00', '19h00', '20h00', '21h00', '22h00',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Sélectionner l\'heure ${type == 'debut' ? 'de début' : 'de fin'}'),
          content: SizedBox(
            height: 300,
            width: 200,
            child: ListView.builder(
              itemCount: heures.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(heures[index]),
                  onTap: () {
                    setState(() {
                      if (type == 'debut') {
                        _joursProgramme[jour]!['heureDebut'] = heures[index];
                      } else {
                        _joursProgramme[jour]!['heureFin'] = heures[index];
                      }
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _confirmerProgramme() {
    final joursSelectionnes = _joursProgramme.entries
        .where((entry) => entry.value['selected'] as bool)
        .map((entry) => entry.key)
        .toList();

    if (joursSelectionnes.isEmpty) {
      SnackBarHelper.showError(
            context,
            message: 'Veuillez sélectionner au moins un jour',
          );
      return;
    }

    SnackBarHelper.showSuccess(
      context,
      message: 'Programme confirmé pour ${joursSelectionnes.join(', ')}',
    );
    Navigator.pop(context);
  }
}