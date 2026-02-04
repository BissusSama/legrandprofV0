import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';

class ModifierAdresseScreen extends StatefulWidget {
  const ModifierAdresseScreen({Key? key}) : super(key: key);

  @override
  State<ModifierAdresseScreen> createState() => _ModifierAdresseScreenState();
}

class _ModifierAdresseScreenState extends State<ModifierAdresseScreen> {
  final TextEditingController _quartierController = TextEditingController(text: 'Biyem-assi');
  String _selectedVille = 'Yaoundé';
  bool _hasChanges = false;

  final List<String> _villesCameroun = [
    'Yaoundé', 'Douala', 'Bamenda', 'Bafoussam', 'Garoua', 'Maroua',
    'Ngaoundéré', 'Bertoua', 'Edea', 'Kribi', 'Limbe', 'Kumba',
    'Buea', 'Dschang', 'Foumban', 'Mbouda', 'Nkongsamba', 'Sangmélima',
    'Ebolowa', 'Kribi', 'Lolodorf', 'Akono', 'Mfou', 'Soa'
  ];

  @override
  void initState() {
    super.initState();
    _quartierController.addListener(_checkChanges);
  }

  void _checkChanges() {
    setState(() {
      _hasChanges = _quartierController.text != 'Biyem-assi' || _selectedVille != 'Yaoundé';
    });
  }

  @override
  void dispose() {
    _quartierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Modifier',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quartier',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _quartierController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    hintText: 'Entrez votre quartier',
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Ville',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedVille,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  items: _villesCameroun.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedVille = newValue!;
                      _hasChanges = true;
                    });
                  },
                ),
              ],
            ),
          ),
          
          // Container fixe animé en bas
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              opacity: _hasChanges ? 1 : 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                offset: _hasChanges ? Offset.zero : const Offset(0, 0.15),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 12,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_on, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _hasChanges
                              ? () {
                                  setState(() {
                                    _hasChanges = false;
                                  });
                                  SnackBarHelper.showSuccess(
            context,
            message: 'Modifications enregistrées',
          );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B46C1),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            'Enregistrer',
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
            ),
          ),
        ],
      ),
    );
  }
}
