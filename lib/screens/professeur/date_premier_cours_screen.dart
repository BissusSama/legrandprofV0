import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';

class DatePremierCoursScreen extends StatefulWidget {
  const DatePremierCoursScreen({Key? key}) : super(key: key);

  @override
  State<DatePremierCoursScreen> createState() => _DatePremierCoursScreenState();
}

class _DatePremierCoursScreenState extends State<DatePremierCoursScreen> {
  int _jour = 11;
  String _mois = 'Septembre';
  int _annee = 2025;
  int _heure = 11;

  final List<String> _moisList = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Titre
            const Text(
              'Date et heure du 1er cours',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4CE6),
              ),
            ),

            const SizedBox(height: 20),

            // Texte explicatif
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'En fonction de la disponibilité de l\'élève. Définissez la date et l\'heure à laquelle vous effectuerez votre 1er cours.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Sélecteurs de date et heure
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildNumberSelector(_jour, 1, 31, (value) {
                  setState(() => _jour = value);
                }),
                const SizedBox(width: 10),
                _buildMonthSelector(),
                const SizedBox(width: 10),
                _buildNumberSelector(_annee, 2020, 2030, (value) {
                  setState(() => _annee = value);
                }),
                const SizedBox(width: 10),
                const Text('à', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                _buildNumberSelector(_heure, 0, 23, (value) {
                  setState(() => _heure = value);
                }),
              ],
            ),

            const SizedBox(height: 60),

            // Bouton Confirmer
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _confirmerDate();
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

  void _confirmerDate() {
    SnackBarHelper.showSuccess(
            context,
            message: 'Date du 1er cours: $_jour $_mois $_annee à ${_heure}h',
          );
    Navigator.pop(context);
  }
}