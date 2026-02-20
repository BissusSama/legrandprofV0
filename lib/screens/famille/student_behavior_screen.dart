import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/matiere_selection.dart';
import '../../widgets/assistance_bottom_sheet.dart';

class StudentBehaviorScreen extends StatefulWidget {
  final String studentName;
  final String studentClass;
  final String subject;
  final List<MatiereSelection>? selectedSubjects;
  final String? eleveId; // ✅ Ajout de l'eleveId
  final int? eleveAge; // ✅ Ajout de l'eleveAge

  const StudentBehaviorScreen({
    Key? key,
    required this.studentName,
    required this.studentClass,
    required this.subject,
    this.selectedSubjects,
    this.eleveId, // ✅ Paramètre optionnel
    this.eleveAge, // ✅ Paramètre optionnel
  }) : super(key: key);

  @override
  State<StudentBehaviorScreen> createState() => _StudentBehaviorScreenState();
}

class _StudentBehaviorScreenState extends State<StudentBehaviorScreen> {
  final TextEditingController _difficultiesController = TextEditingController();
  final TextEditingController _moyenneGeneraleController = TextEditingController();
  final Map<String, TextEditingController> _notesControllers = {};

  String? _motivation;
  String? _autonomy;
  String? _confidence;
  String? _attention;

  @override
  void initState() {
    super.initState();
    // Créer un controller pour chaque matière
    if (widget.selectedSubjects != null) {
      for (var matiere in widget.selectedSubjects!) {
        _notesControllers[matiere.nom] = TextEditingController();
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
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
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
            // Titre principal
            Text(
              'Besoin de connaître un peu\nplus ${widget.studentName}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'pour lui offrir une pédagogie adaptée',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B46C1),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // Section Notes académiques
            if (widget.selectedSubjects != null && widget.selectedSubjects!.isNotEmpty) ...[
              const Text(
                'Notes à la dernière évaluation',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Entrez les notes obtenues (sur 20)',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 16),
              
              // Notes par matière (style minimaliste)
              ...widget.selectedSubjects!.map((matiere) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          matiere.nom,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: _notesControllers[matiere.nom],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            hintText: '13',
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Text(
                        '/ 20',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black38,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              
              // Moyenne générale (style cadre violet)
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Moyenne générale',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE7F6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF6B46C1),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 50,
                          child: TextField(
                            controller: _moyenneGeneraleController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              hintText: '14',
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B46C1),
                            ),
                          ),
                        ),
                        const Text(
                          '/ 20',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],

            // Section comportements
            Text(
              'Choisis les comportements qui décrivent\nle mieux ${widget.studentName}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 20),

            // Motivation face à l'apprentissage
            const Text(
              'Motivation face à l\'apprentissage',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildChoiceButton(
                    'Motivé et\ncurieux',
                    _motivation == 'motivated',
                    () => setState(() => _motivation = 'motivated'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildChoiceButton(
                    'Désintérêt et\ndémotivation',
                    _motivation == 'demotivated',
                    () => setState(() => _motivation = 'demotivated'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Autonomie dans le travail
            const Text(
              'Autonomie dans le travail',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildChoiceButton(
                    'Travaille seul\navec méthode',
                    _autonomy == 'autonomous',
                    () => setState(() => _autonomy = 'autonomous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildChoiceButton(
                    'Besoin d\'être\nconstamment guidé',
                    _autonomy == 'needs_guidance',
                    () => setState(() => _autonomy = 'needs_guidance'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Confiance en soi
            const Text(
              'Confiance en soi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildChoiceButton(
                    'Sur de ses\ncapacités',
                    _confidence == 'confident',
                    () => setState(() => _confidence = 'confident'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildChoiceButton(
                    'Se dévalorise\nfacilement',
                    _confidence == 'low_confidence',
                    () => setState(() => _confidence = 'low_confidence'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Capacité d'attention / concentration
            const Text(
              'Capacité d\'attention / concentration',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildChoiceButton(
                    'Attentif et\nconcentré',
                    _attention == 'attentive',
                    () => setState(() => _attention = 'attentive'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildChoiceButton(
                    'Dispersé ou\nassez distrait',
                    _attention == 'distracted',
                    () => setState(() => _attention = 'distracted'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Difficultés particulières
            Text(
              'Difficultés particulières à signaler\n(comportement, santé, méthodologie, etc.)',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _difficultiesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Décrivez ici...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 32),

            // Bouton Confirmer
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _canConfirm()
                    ? () {
                        // Navigation vers l'écran de disponibilités
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AvailabilitySelectionScreen(
                              studentName: widget.studentName,
                              nombreMatieres: widget.selectedSubjects?.length ?? 1,
                              eleveId: widget.eleveId, // ✅ Transmettre l'eleveId
                              eleveClasse: widget.studentClass, // ✅ Transmettre la classe
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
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
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildChoiceButton(String text, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEDE7F6) : Colors.grey[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? const Color(0xFF6B46C1) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? const Color(0xFF6B46C1) : Colors.black87,
            height: 1.3,
          ),
        ),
      ),
    );
  }

  bool _canConfirm() {
    return _motivation != null &&
        _autonomy != null &&
        _confidence != null &&
        _attention != null;
  }

  @override
  void dispose() {
    _difficultiesController.dispose();
    _moyenneGeneraleController.dispose();
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

// Import nécessaire pour l'écran suivant
class AvailabilitySelectionScreen extends StatefulWidget {
  final String studentName;
  final int nombreMatieres;
  final String? eleveId; // ✅ Ajout de l'eleveId
  final String? eleveClasse; // ✅ Ajout de la classe

  const AvailabilitySelectionScreen({
    Key? key,
    required this.studentName,
    this.nombreMatieres = 1,
    this.eleveId, // ✅ Paramètre optionnel
    this.eleveClasse, // ✅ Paramètre optionnel
  }) : super(key: key);

  @override
  State<AvailabilitySelectionScreen> createState() =>
      _AvailabilitySelectionScreenState();
}

class _AvailabilitySelectionScreenState
    extends State<AvailabilitySelectionScreen> {
  final Map<String, bool> _selectedDays = {
    'Lundi': false,
    'Mardi': false,
    'Mercredi': false,
    'Jeudi': false,
    'Vendredi': false,
    'Samedi': false,
    'Dimanche': false,
  };

  final Map<String, Map<String, String>> _timeSlots = {
    'Lundi': {'start': '15h00', 'end': '20h00'},
    'Mardi': {'start': '15h00', 'end': '20h00'},
    'Mercredi': {'start': '19h00', 'end': '20h00'},
    'Jeudi': {'start': '15h00', 'end': '20h00'},
    'Vendredi': {'start': '15h00', 'end': '20h00'},
    'Samedi': {'start': '10h00', 'end': '20h00'},
    'Dimanche': {'start': '10h00', 'end': '20h00'},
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            Text(
              'Quels sont les disponibilités de\n${widget.studentName} pour les cours ?',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vous devez définir au minimum ${widget.nombreMatieres} jour${widget.nombreMatieres > 1 ? 's' : ''} de disponibilité pour ${widget.nombreMatieres == 1 ? 'la' : 'les'} ${widget.nombreMatieres} matière${widget.nombreMatieres > 1 ? 's' : ''} choisie${widget.nombreMatieres > 1 ? 's' : ''}.',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),

            // Liste des jours
            ..._selectedDays.keys.map((day) => _buildDaySelector(day)).toList(),

            const SizedBox(height: 32),

            // Bouton Confirmer
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _getSelectedDaysCount() >= widget.nombreMatieres
                    ? () {
                        // Navigation vers confirmation
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RequestConfirmationScreen(
                              parentName: 'Carmen',
                              studentName: widget.studentName,
                              eleveId: widget.eleveId, // ✅ Transmettre l'eleveId
                              eleveClasse: widget.eleveClasse, // ✅ Transmettre la classe
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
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
    );
  }

  Future<void> _selectTime(String day, String type) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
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
        final hour = picked.hour.toString().padLeft(2, '0');
        final minute = picked.minute.toString().padLeft(2, '0');
        _timeSlots[day]![type] = '$hour:$minute';
      });
    }
  }

  Widget _buildDaySelector(String day) {
    final isSelected = _selectedDays[day] ?? false;
    final timeSlot = _timeSlots[day]!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              // Bouton + jour
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedDays[day] = !isSelected;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF6B46C1) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF6B46C1) : Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add,
                        size: 20,
                        color: isSelected ? Colors.white : Colors.black54,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        day,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // Sélecteurs d'heures (en dessous)
          if (isSelected) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  const Text(
                    'de',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _selectTime(day, 'start'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF6B46C1).withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timeSlot['start']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.access_time, size: 14, color: Color(0xFF6B46C1)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'à',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => _selectTime(day, 'end'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF6B46C1).withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timeSlot['end']!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.access_time, size: 14, color: Color(0xFF6B46C1)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _getSelectedDaysCount() {
    return _selectedDays.values.where((selected) => selected).length;
  }
}

// Écran de confirmation
class RequestConfirmationScreen extends StatelessWidget {
  final String parentName;
  final String studentName;
  final String? eleveId;
  final String? eleveClasse;
  final String? matiere;
  final String? frequence;
  final String? dateDebut;
  final String? lieu;
  final int? montant;
  final Map<String, dynamic>? disponibilites;

  const RequestConfirmationScreen({
    Key? key,
    required this.parentName,
    required this.studentName,
    this.eleveId,
    this.eleveClasse,
    this.matiere,
    this.frequence,
    this.dateDebut,
    this.lieu,
    this.montant,
    this.disponibilites,
  }) : super(key: key);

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
        title: const Text(
          'Recherche',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text(
              '$parentName, votre demande a\nété bien reçu',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Nous la traitons rapidement',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF6B46C1),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'Nous sélectionnons le meilleur prof pour\n$studentName.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Vous serez notifié au plus tard dans 24h.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            InkWell(
              onTap: () {
                // Ouvrir page méthode
              },
              child: Row(
                children: const [
                  Text(
                    'Tout savoir sur notre méthode',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B46C1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: Color(0xFF6B46C1),
                  ),
                ],
              ),
            ),
            
            // Résumé de la demande
            if (matiere != null || frequence != null || dateDebut != null) ...[
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Résumé de votre demande',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    if (matiere != null && matiere!.isNotEmpty)
                      _buildSummaryRow('Matière', matiere!),
                    
                    if (frequence != null && frequence!.isNotEmpty)
                      _buildSummaryRow('Fréquence', frequence!),
                    
                    if (dateDebut != null && dateDebut!.isNotEmpty)
                      _buildSummaryRow('Début', dateDebut!),
                    
                    if (lieu != null && lieu!.isNotEmpty)
                      _buildSummaryRow('Lieu', lieu!),
                  ],
                ),
              ),
            ],
            
            const Spacer(),

            // Boutons
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () => _validerDemande(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Valider ma demande',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: () {
                  // Retour aux enfants
                  Navigator.popUntil(context, (route) => route.isFirst);
                  Navigator.pushNamed(context, '/parent/mes-enfants');
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF6B46C1), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Suivre ma demande',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B46C1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _validerDemande(BuildContext context) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur: utilisateur non connecté'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Afficher un indicateur de chargement
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6B46C1),
          ),
        ),
      );

      // Enregistrer la demande dans Firestore
      print('📝 Création de la demande avec eleveId: $eleveId');
      
      await FirebaseFirestore.instance.collection('demandes').add({
        'parentId': userId,
        'eleveId': eleveId ?? '', // ✅ Utiliser eleveId directement (pas widget.)
        'eleveNom': studentName, // ✅ Utiliser studentName directement
        'eleveClasse': eleveClasse ?? '', // ✅ Utiliser eleveClasse directement
        'matiere': matiere ?? '', // ✅ Utiliser matiere directement
        'professeurNom': 'Prof. En sélection',
        'professeurId': '',
        'montant': montant ?? 0,
        'frequence': frequence ?? '',
        'dateDebut': dateDebut ?? '',
        'lieu': lieu ?? '',
        'disponibilites': disponibilites ?? {},
        'statut': 'en_attente', // en_attente, en_cours, acceptee, refusee
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Demande créée avec succès pour eleveId: $eleveId');

      // Fermer le dialog de chargement
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Afficher un message de succès
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Demande validée avec succès !'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Attendre un peu pour que l'utilisateur voie le message
      await Future.delayed(const Duration(milliseconds: 800));

      // Rediriger vers l'écran de l'enfant
      if (context.mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
        Navigator.pushNamed(context, '/parent/mes-enfants');
      }
    } catch (e) {
      // Fermer le dialog de chargement si toujours ouvert
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Afficher l'erreur
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}