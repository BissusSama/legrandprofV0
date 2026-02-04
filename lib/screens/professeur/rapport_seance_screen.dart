import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';

class RapportSeanceScreen extends StatefulWidget {
  const RapportSeanceScreen({Key? key}) : super(key: key);

  @override
  State<RapportSeanceScreen> createState() => _RapportSeanceScreenState();
}

class _RapportSeanceScreenState extends State<RapportSeanceScreen> {
  int _jour = 11;
  String _mois = 'Septembre';
  int _annee = 2025;
  int _heureDebut = 11;
  int _heureFin = 11;
  
  String _duree = '1 heure 30 minutes';
  final TextEditingController _rapportController = TextEditingController();

  final List<String> _moisList = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  @override
  void initState() {
    super.initState();
    _rapportController.text = 'Rédigez ici le rapport de votre séance de cours. Dites ce que vous avez fait pendant la séance, et décrivez la progression de l\'élève. Vous pouvez aussi faire des remarques sur le comportement de l\'élève (distrait, exercice compliqué, mal compris...). Précisez aussi quand l\'élève fait des progrès.';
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            const Center(
              child: Text(
                'Rapport de séance',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B4CE6),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Séance du :
            const Text(
              'Séance du :',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 10),

            // Sélecteurs de date et heure
            Row(
              children: [
                _buildNumberSelector(_jour, 1, 31, (value) {
                  setState(() => _jour = value);
                }),
                const SizedBox(width: 8),
                _buildMonthSelector(),
                const SizedBox(width: 8),
                _buildNumberSelector(_annee, 2020, 2030, (value) {
                  setState(() => _annee = value);
                }),
                const SizedBox(width: 8),
                const Text('à', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                _buildNumberSelector(_heureDebut, 0, 23, (value) {
                  setState(() => _heureDebut = value);
                }),
                const SizedBox(width: 4),
                const Text(':', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 4),
                _buildNumberSelector(_heureFin, 0, 59, (value) {
                  setState(() => _heureFin = value);
                }),
              ],
            ),

            const SizedBox(height: 25),

            // Durée de la séance
            const Text(
              'Durée de la séance :',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 10),

            GestureDetector(
              onTap: () {
                _showDureeDialog();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _duree,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF6B4CE6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Rapport de séance
            const Text(
              'Rapport de séance :',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 10),

            // Zone de texte
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _rapportController,
                maxLines: 10,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(15),
                  hintText: 'Rédigez votre rapport ici...',
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),

            const SizedBox(height: 30),

            // Bouton Confirmer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  void _confirmerRapport() {
                    final rapport = {
                      'date': '$_jour $_mois $_annee',
                      'heure': '$_heureDebut:$_heureFin',
                      'duree': _duree,
                      'contenu': _rapportController.text,
                    };
  
  // Retourner le rapport à l'écran précédent
                    Navigator.pop(context, rapport);
                  };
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

  Widget _buildNumberSelector(int value, int min, int max, Function(int) onChanged) {
    return GestureDetector(
      onTap: () {
        _showNumberPicker(value, min, max, onChanged);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B4CE6),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return GestureDetector(
      onTap: () {
        _showMonthPicker();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          _mois,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B4CE6),
          ),
        ),
      ),
    );
  }

  void _showNumberPicker(int currentValue, int min, int max, Function(int) onChanged) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sélectionner'),
          content: SizedBox(
            height: 200,
            width: 100,
            child: ListView.builder(
              itemCount: max - min + 1,
              itemBuilder: (context, index) {
                final value = min + index;
                return ListTile(
                  title: Text(
                    value.toString().padLeft(2, '0'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: value == currentValue ? FontWeight.bold : FontWeight.normal,
                      color: value == currentValue ? const Color(0xFF6B4CE6) : Colors.black,
                    ),
                  ),
                  onTap: () {
                    onChanged(value);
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

  void _showMonthPicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sélectionner le mois'),
          content: SizedBox(
            height: 300,
            width: 200,
            child: ListView.builder(
              itemCount: _moisList.length,
              itemBuilder: (context, index) {
                final mois = _moisList[index];
                return ListTile(
                  title: Text(
                    mois,
                    style: TextStyle(
                      fontWeight: mois == _mois ? FontWeight.bold : FontWeight.normal,
                      color: mois == _mois ? const Color(0xFF6B4CE6) : Colors.black,
                    ),
                  ),
                  onTap: () {
                    setState(() => _mois = mois);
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

  void _showDureeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Durée de la séance'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              '30 minutes',
              '1 heure',
              '1 heure 30 minutes',
              '2 heures',
              '2 heures 30 minutes',
              '3 heures',
            ].map((duree) {
              return ListTile(
                title: Text(duree),
                onTap: () {
                  setState(() => _duree = duree);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _confirmerRapport() {
    // Sauvegarder le rapport
    SnackBarHelper.showSuccess(
            context,
            message: 'Rapport de séance du $_jour $_mois $_annee enregistré',
          );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _rapportController.dispose();
    super.dispose();
  }
}