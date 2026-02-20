import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class DeclarerSeanceScreen extends StatefulWidget {
  // Paramètres optionnels — peuvent être passés depuis prof_home_screen
  // ou depuis mission_detail_screen
  final String? missionId;
  final String? studentName;
  final String? subject;
  final String? level;

  const DeclarerSeanceScreen({
    Key? key,
    this.missionId,
    this.studentName,
    this.subject,
    this.level,
  }) : super(key: key);

  @override
  State<DeclarerSeanceScreen> createState() => _DeclarerSeanceScreenState();
}

class _DeclarerSeanceScreenState extends State<DeclarerSeanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rapportController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedDuration = '1 heure 30 minutes';
  bool _isLoading = false;

  String? _selectedMissionId;
  String? _selectedStudentName;
  String? _selectedSubject;
  String? _selectedLevel;

  final List<String> _durations = [
    '30 minutes',
    '1 heure',
    '1 heure 30 minutes',
    '2 heures',
    '2 heures 30 minutes',
    '3 heures',
  ];

  @override
  void initState() {
    super.initState();
    _selectedMissionId = widget.missionId;
    _selectedStudentName = widget.studentName;
    _selectedSubject = widget.subject;
    _selectedLevel = widget.level;
  }

  @override
  void dispose() {
    _rapportController.dispose();
    super.dispose();
  }

  double _durationToHours(String d) {
    switch (d) {
      case '30 minutes': return 0.5;
      case '1 heure': return 1.0;
      case '1 heure 30 minutes': return 1.5;
      case '2 heures': return 2.0;
      case '2 heures 30 minutes': return 2.5;
      case '3 heures': return 3.0;
      default: return 1.0;
    }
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

              // ── Sélection de la mission si non passée en paramètre ────────
              if (_selectedMissionId == null) ...[
                const Text(
                  'Mission :',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _MissionSelector(
                  onSelected: (missionId, studentName, subject, level) {
                    setState(() {
                      _selectedMissionId = missionId;
                      _selectedStudentName = studentName;
                      _selectedSubject = subject;
                      _selectedLevel = level;
                    });
                  },
                ),
                const SizedBox(height: 24),
              ],

              // ── Affiche la mission sélectionnée ───────────────────────────
              if (_selectedStudentName != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4EFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${_selectedStudentName ?? ''}'
                          '${_selectedLevel != null ? ', $_selectedLevel' : ''}'
                          '${_selectedSubject != null ? ' — $_selectedSubject' : ''}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ── Date et heure (identique à l'original) ───────────────────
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
                  Expanded(child: _buildDateButton('${_selectedDate.day}', _selectDate)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDateButton(_getMonthName(_selectedDate.month), _selectDate)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDateButton('${_selectedDate.year}', _selectDate)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDateButton('${_selectedTime.hour}', _selectTime)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDateButton('${_selectedTime.minute.toString().padLeft(2, '0')}', _selectTime)),
                ],
              ),

              const SizedBox(height: 24),

              // ── Durée (identique à l'original) ───────────────────────────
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
                    icon: const Icon(Icons.arrow_drop_down,
                        color: AppColors.primary),
                    items: _durations
                        .map((d) => DropdownMenuItem<String>(
                              value: d,
                              child: Text(d,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textPrimary)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedDuration = v);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Rapport (identique à l'original) ─────────────────────────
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
                  hintText:
                      'Rédigez ici le rapport de votre séance de cours. Dites-nous ce que vous avez fait pendant la séance, et décrivez la progression de l\'élève. Vous pourriez aussi faire mention de ce que vous n\'avez pas fait, cours de classe manquants, ...) Précisez aussi l\'intérêt et/ou les progrès...',
                  hintStyle: const TextStyle(
                      fontSize: 13, color: AppColors.textLight),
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
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez rédiger un rapport';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // ── Joindre fichier (identique à l'original) ─────────────────
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.attach_file),
                label: const Text('Joindre un fichier (optionnel)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  padding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const SizedBox(height: 32),

              // ── Bouton confirmer ──────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white)),
                        )
                      : const Text(
                          'Confirmer',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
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
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  String _getMonthName(int month) {
    const months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
    ];
    return months[month - 1];
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final missionId = _selectedMissionId;
    if (missionId == null) {
      SnackBarHelper.showError(context,
          message: 'Veuillez sélectionner une mission');
      return;
    }

    // Dialogue de confirmation (identique à l'original)
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmation',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
            'Voulez-vous enregistrer ce rapport de séance ?',
            style: TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception('Non connecté');

      final seanceDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      final dureeHeures = _durationToHours(_selectedDuration);

      // Batch atomique : créer séance + incrémenter heuresEffectuees
      final batch = FirebaseFirestore.instance.batch();

      final seanceRef =
          FirebaseFirestore.instance.collection('seances').doc();
      batch.set(seanceRef, {
        'missionId': missionId,
        'professeurId': uid,
        'date': Timestamp.fromDate(seanceDate),
        'duree': _selectedDuration,
        'dureeHeures': dureeHeures,
        'rapport': _rapportController.text.trim(),
        'statut': 'en_attente',
        'createdAt': FieldValue.serverTimestamp(),
      });

      final missionRef = FirebaseFirestore.instance
          .collection('missions')
          .doc(missionId);
      batch.update(missionRef, {
        'heuresEffectuees': FieldValue.increment(dureeHeures),
      });

      await batch.commit();

      if (mounted) {
        Navigator.pop(context);
        SnackBarHelper.showSuccess(context,
            message: 'Rapport de séance enregistré avec succès');
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, message: 'Erreur : $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ── Sélecteur de mission (affiché quand missionId non passé) ─────────────────

class _MissionSelector extends StatelessWidget {
  final Function(String missionId, String studentName, String subject,
      String level) onSelected;

  const _MissionSelector({required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('missions')
          .where('professeurId', isEqualTo: uid)
          .where('statut', whereIn: ['en_cours', 'traitement'])
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text('Aucune mission active',
                style: TextStyle(color: Colors.grey)),
          );
        }

        return Column(
          children: snap.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final studentName = data['prenomEleve'] ?? '—';
            final level = data['niveauEleve'] ?? '';
            final subject = data['matiere'] ?? '';

            return GestureDetector(
              onTap: () => onSelected(doc.id, studentName, subject, level),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline,
                        color: AppColors.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$studentName${level.isNotEmpty ? ', $level' : ''}',
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary),
                          ),
                          if (subject.isNotEmpty)
                            Text(subject,
                                style: const TextStyle(
                                    fontSize: 13, color: AppColors.primary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: AppColors.primary, size: 16),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}