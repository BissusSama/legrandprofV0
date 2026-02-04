import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/snackbar_helper.dart';

class EvaluationScreen extends StatefulWidget {
  final String matiere;
  final String niveau;
  final String cycle;
  final bool isReprise;

  const EvaluationScreen({
    Key? key,
    required this.matiere,
    required this.niveau,
    required this.cycle,
    this.isReprise = false,
  }) : super(key: key);

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  int _etapeActuelle = 0; // 0: QCM, 1: Résultats, 2: Simulation
  int? _noteQCM;
  bool _isLoading = false;
  
  // Questions du QCM (peuvent être générées par N8N)
  List<Map<String, dynamic>> _questions = [];
  Map<int, int> _reponses = {}; // index de la question -> index de la réponse
  
  // Webhook N8N pour générer les questions
  final String _n8nWebhookQuestions = 'VOTRE_WEBHOOK_N8N_QUESTIONS';
  // Webhook N8N pour la simulation
  final String _n8nWebhookSimulation = 'VOTRE_WEBHOOK_N8N_SIMULATION';

  @override
  void initState() {
    super.initState();
    _chargerQuestions();
  }

  // Charger les questions (peut être remplacé par un appel à N8N)
  Future<void> _chargerQuestions() async {
    setState(() => _isLoading = true);
    
    try {
      // OPTION 1: Questions statiques (pour test)
      _questions = _genererQuestionsDemo();
      
      // OPTION 2: Appel à N8N (décommenter pour utiliser)
      /*
      final response = await http.post(
        Uri.parse(_n8nWebhookQuestions),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'matiere': widget.matiere,
          'niveau': widget.niveau,
          'cycle': widget.cycle,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _questions = List<Map<String, dynamic>>.from(data['questions']);
      }
      */
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showInfo(
            context,
            message: 'Erreur de chargement: $e',
          );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Générer des questions de démonstration
  List<Map<String, dynamic>> _genererQuestionsDemo() {
    return [
      {
        'question': 'Quelle est la formule de l\'aire d\'un cercle ?',
        'options': ['πr²', '2πr', 'πd', 'r²'],
        'bonneReponse': 0,
      },
      {
        'question': 'Résoudre : 2x + 5 = 15',
        'options': ['x = 5', 'x = 10', 'x = 7', 'x = 3'],
        'bonneReponse': 0,
      },
      {
        'question': 'Combien fait 7 × 8 ?',
        'options': ['54', '56', '64', '48'],
        'bonneReponse': 1,
      },
      {
        'question': 'Quelle est la racine carrée de 144 ?',
        'options': ['11', '12', '13', '14'],
        'bonneReponse': 1,
      },
      {
        'question': 'Développer : (x + 3)²',
        'options': ['x² + 6x + 9', 'x² + 9', 'x² + 3x + 9', 'x² + 6x + 3'],
        'bonneReponse': 0,
      },
    ];
  }

  // Calculer la note du QCM
  void _calculerNote() {
    int bonnesReponses = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_reponses[i] == _questions[i]['bonneReponse']) {
        bonnesReponses++;
      }
    }
    
    // Note sur 20
    _noteQCM = (bonnesReponses * 20 / _questions.length).round();
    
    setState(() {
      _etapeActuelle = 1; // Passer à l'affichage des résultats
    });
  }

  // Démarrer la simulation avec N8N
  Future<void> _demarrerSimulation() async {
    setState(() => _isLoading = true);
    
    try {
      // Appel au webhook N8N pour la simulation
      final response = await http.post(
        Uri.parse(_n8nWebhookSimulation),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'matiere': widget.matiere,
          'niveau': widget.niveau,
          'cycle': widget.cycle,
          'noteQCM': _noteQCM,
          'professeur': 'ID_PROFESSEUR', // À remplacer par l'ID réel
        }),
      );
      
      if (response.statusCode == 200) {
        setState(() {
          _etapeActuelle = 2; // Passer à la simulation
        });
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showInfo(
            context,
            message: 'Erreur de connexion: $e',
          );
      }
    } finally {
      setState(() => _isLoading = false);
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isReprise ? 'Repasser l\'évaluation' : 'Évaluation',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${widget.matiere} - ${widget.cycle}',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContenu(),
    );
  }

  Widget _buildContenu() {
    switch (_etapeActuelle) {
      case 0:
        return _buildQCM();
      case 1:
        return _buildResultats();
      case 2:
        return _buildSimulation();
      default:
        return _buildQCM();
    }
  }

  // Interface du QCM
  Widget _buildQCM() {
    return Column(
      children: [
        // Barre de progression
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFFF5F5F5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'QCM de validation',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_reponses.length}/${_questions.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: _questions.isEmpty ? 0 : _reponses.length / _questions.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6B4CE6)),
              ),
            ],
          ),
        ),

        // Liste des questions
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              return _buildQuestionCard(index);
            },
          ),
        ),

        // Bouton de validation
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _reponses.length == _questions.length
                  ? _calculerNote
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B4CE6),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: const Text(
                'Valider le QCM',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(int index) {
    final question = _questions[index];
    final reponseSelectionnee = _reponses[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: reponseSelectionnee != null
              ? const Color(0xFF6B4CE6)
              : Colors.grey.shade300,
          width: reponseSelectionnee != null ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Numéro et question
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B4CE6).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Color(0xFF6B4CE6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question['question'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Options de réponse
          ...List.generate(
            question['options'].length,
            (optionIndex) {
              final isSelected = reponseSelectionnee == optionIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _reponses[index] = optionIndex;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF6B4CE6).withOpacity(0.1)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF6B4CE6)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? const Color(0xFF6B4CE6)
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          question['options'][optionIndex],
                          style: TextStyle(
                            fontSize: 15,
                            color: isSelected ? Colors.black : Colors.grey.shade700,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Interface des résultats
  Widget _buildResultats() {
    final bool noteAcceptable = _noteQCM! >= 10;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône de résultat
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: noteAcceptable
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                noteAcceptable ? Icons.check_circle : Icons.cancel,
                size: 80,
                color: noteAcceptable ? Colors.green : Colors.red,
              ),
            ),

            const SizedBox(height: 24),

            // Note
            Text(
              '$_noteQCM/20',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: noteAcceptable ? Colors.green : Colors.red,
              ),
            ),

            const SizedBox(height: 16),

            // Message
            Text(
              noteAcceptable
                  ? 'Félicitations !'
                  : 'Note insuffisante',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              noteAcceptable
                  ? 'Vous pouvez maintenant passer à la simulation.'
                  : 'Vous devez obtenir au moins 10/20 pour accéder à la simulation.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 32),

            // Boutons d'action
            if (noteAcceptable) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _demarrerSimulation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B4CE6),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Passer à la simulation',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _etapeActuelle = 0;
                      _reponses.clear();
                      _noteQCM = null;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B4CE6),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Recommencer le QCM',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFF6B4CE6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Quitter',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B4CE6),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Interface de simulation (connexion avec l'agent IA N8N)
  Widget _buildSimulation() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.psychology,
              size: 80,
              color: Color(0xFF6B4CE6),
            ),
            const SizedBox(height: 24),
            const Text(
              'Simulation en cours',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'L\'agent IA va maintenant simuler une session d\'enseignement avec vous.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 32),
            
            // Zone de chat avec l'IA (à implémenter avec N8N)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    const Text(
                      '💡 Intégration N8N',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Connectez votre webhook N8N dans la variable _n8nWebhookSimulation pour activer la simulation interactive.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Fonctionnalités à implémenter:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...['Chat en temps réel', 'Questions de l\'IA', 'Évaluation de la simulation', 'Rapport final']
                        .map((item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.check, size: 16, color: Color(0xFF6B4CE6)),
                                  const SizedBox(width: 8),
                                  Text(item),
                                ],
                              ),
                            ))
                        .toList(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Terminer la simulation et retourner
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B4CE6),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Terminer la simulation',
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
}