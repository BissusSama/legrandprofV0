import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/assistance_bottom_sheet.dart';
import '../../services/demande_service.dart';
import '../../models/matiere_selection.dart';

class DisponibilitesScreenWithSave extends StatefulWidget {
  final String eleveId;
  final String eleveNom;
  final String elevePrenom;
  final int eleveAge;
  final String classeId;
  final String classeName;
  final String cycleId;
  final List<MatiereSelection> matieresSelectionnees;
  final Map<String, String>? profilComportemental;
  final Map<String, double>? notes;
  final double? moyenneGenerale;
  final String? difficultesParticulieres;
  final double? prixEstime;

  const DisponibilitesScreenWithSave({
    Key? key,
    required this.eleveId,
    required this.eleveNom,
    required this.elevePrenom,
    required this.eleveAge,
    required this.classeId,
    required this.classeName,
    required this.cycleId,
    required this.matieresSelectionnees,
    this.profilComportemental,
    this.notes,
    this.moyenneGenerale,
    this.difficultesParticulieres,
    this.prixEstime,
  }) : super(key: key);

  @override
  State<DisponibilitesScreenWithSave> createState() => _DisponibilitesScreenWithSaveState();
}

class _DisponibilitesScreenWithSaveState extends State<DisponibilitesScreenWithSave> {
  final Map<String, bool> _joursSelectionnes = {
    'Lundi': false,
    'Mardi': false,
    'Mercredi': false,
    'Jeudi': false,
    'Vendredi': false,
    'Samedi': false,
    'Dimanche': false,
  };

  final Map<String, Map<String, String>> _horaires = {
    'Lundi': {'start': '15h00', 'end': '20h00'},
    'Mardi': {'start': '15h00', 'end': '20h00'},
    'Mercredi': {'start': '15h00', 'end': '20h00'},
    'Jeudi': {'start': '15h00', 'end': '20h00'},
    'Vendredi': {'start': '15h00', 'end': '20h00'},
    'Samedi': {'start': '10h00', 'end': '20h00'},
    'Dimanche': {'start': '10h00', 'end': '20h00'},
  };

  bool _isLoading = false;
  final DemandeService _demandeService = DemandeService();

  int get _compteurJours {
    return _joursSelectionnes.values.where((v) => v).length;
  }

  int get _minimumJours => widget.matieresSelectionnees.length;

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
          'Disponibilités',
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            Text(
              'Quels sont les disponibilités de ${widget.elevePrenom} pour les cours ?',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            
            // Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF7C3AED).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFF7C3AED),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sélectionnez au moins $_minimumJours jour${_minimumJours > 1 ? 's' : ''} pour les ${widget.matieresSelectionnees.length} matière${widget.matieresSelectionnees.length > 1 ? 's' : ''} choisie${widget.matieresSelectionnees.length > 1 ? 's' : ''}.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF7C3AED),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Compteur
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _compteurJours >= _minimumJours
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B),
                    _compteurJours >= _minimumJours
                        ? const Color(0xFF059669)
                        : const Color(0xFFD97706),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _compteurJours >= _minimumJours
                        ? Icons.check_circle
                        : Icons.schedule,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$_compteurJours jour${_compteurJours > 1 ? 's' : ''} sélectionné${_compteurJours > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Liste des jours
            ..._joursSelectionnes.keys.map((jour) {
              return _buildJourSelector(jour);
            }).toList(),
            
            const SizedBox(height: 32),
            
            // Bouton Confirmer
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleConfirmer,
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
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Confirmer la demande',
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

  Widget _buildJourSelector(String jour) {
    final isSelected = _joursSelectionnes[jour]!;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Sélection du jour
          InkWell(
            onTap: () {
              setState(() {
                _joursSelectionnes[jour] = !isSelected;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF7C3AED).withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF7C3AED)
                      : Colors.grey[300]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF7C3AED)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF7C3AED)
                            : Colors.grey[400]!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      jour,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? const Color(0xFF7C3AED) : Colors.black87,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.schedule, color: Color(0xFF7C3AED), size: 20),
                ],
              ),
            ),
          ),
          
          // Horaires (si sélectionné)
          if (isSelected) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  const Text('de', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 8),
                  _buildTimeSelector(jour, 'start'),
                  const SizedBox(width: 12),
                  const Text('à', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 12),
                  _buildTimeSelector(jour, 'end'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeSelector(String jour, String type) {
    return InkWell(
      onTap: () => _selectTime(jour, type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _horaires[jour]![type]!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.access_time, size: 14, color: Color(0xFF7C3AED)),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(String jour, String type) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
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
        final hour = picked.hour.toString().padLeft(2, '0');
        final minute = picked.minute.toString().padLeft(2, '0');
        _horaires[jour]![type] = '$hour:$minute';
      });
    }
  }

  Future<void> _handleConfirmer() async {
    // Validation
    if (_compteurJours < _minimumJours) {
      SnackBarHelper.showError(
        context,
        message: 'Veuillez sélectionner au moins $_minimumJours jour${_minimumJours > 1 ? 's' : ''}',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Préparer les disponibilités (seulement les jours sélectionnés)
      final disponibilitesFinales = <String, Map<String, String>>{};
      _joursSelectionnes.forEach((jour, isSelected) {
        if (isSelected) {
          disponibilitesFinales[jour] = _horaires[jour]!;
        }
      });

      // Créer la demande dans Firestore
      final demandeId = await _demandeService.createDemandeComplete(
        eleveId: widget.eleveId,
        eleveNom: widget.eleveNom,
        elevePrenom: widget.elevePrenom,
        eleveAge: widget.eleveAge,
        classeId: widget.classeId,
        classeName: widget.classeName,
        cycleId: widget.cycleId,
        matieresSelectionnees: widget.matieresSelectionnees,
        disponibilites: disponibilitesFinales,
        profilComportemental: widget.profilComportemental,
        notes: widget.notes,
        moyenneGenerale: widget.moyenneGenerale,
        difficultesParticulieres: widget.difficultesParticulieres,
        prixEstime: widget.prixEstime,
      );

      if (mounted) {
        // Navigation vers confirmation
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DemandeConfirmationScreen(
              elevePrenom: widget.elevePrenom,
              demandeId: demandeId,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(
          context,
          message: 'Erreur lors de la création de la demande: $e',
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
}

// ============================================================================
// ÉCRAN DE CONFIRMATION
// ============================================================================

class DemandeConfirmationScreen extends StatelessWidget {
  final String elevePrenom;
  final String demandeId;

  const DemandeConfirmationScreen({
    Key? key,
    required this.elevePrenom,
    required this.demandeId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icône succès
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF10B981),
                  size: 80,
                ),
              ),
              
              const SizedBox(height: 32),
              
              const Text(
                'Demande prise en compte !',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              Text(
                'Votre demande pour $elevePrenom a été bien reçue.\nNous la traiterons rapidement.',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),
              
              // Bouton voir la demande
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigation vers détail demande
                    Navigator.pushReplacementNamed(
                      context,
                      '/parent/demande-detail',
                      arguments: {'demandeId': demandeId},
                    );
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('Voir ma demande'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Bouton retour accueil
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Retour à l\'accueil'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7C3AED),
                    side: const BorderSide(color: Color(0xFF7C3AED), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
}