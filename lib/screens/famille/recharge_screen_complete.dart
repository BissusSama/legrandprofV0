import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legrandprof/services/paiement_service.dart';

// ============================================================================
// ÉCRAN DE RECHARGE - COMPLET AVEC CHOIX PERSONNALISÉ
// ============================================================================

class RechargeScreenComplete extends StatefulWidget {
  final String eleveId;
  final String eleveNom;
  final String eleveClasse;

  const RechargeScreenComplete({
    Key? key,
    required this.eleveId,
    required this.eleveNom,
    required this.eleveClasse,
  }) : super(key: key);

  @override
  State<RechargeScreenComplete> createState() => _RechargeScreenCompleteState();
}

class _RechargeScreenCompleteState extends State<RechargeScreenComplete> {
  final PaiementService _paiementService = PaiementService();
  
  // Étapes du processus
  int _currentStep = 0; // 0: Choix forfait, 1: Mode paiement, 2: Confirmation
  
  // Sélections
  Map<String, dynamic>? _forfaitSelectionne;
  String? _modePaiementSelectionne;
  
  // Pour forfait personnalisé
  bool _isCustomForfait = false;
  int _customHeures = 1;
  
  // Controllers
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _numeroController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  // Calculer le prix du forfait personnalisé
  Map<String, dynamic> _getCustomForfait() {
    final tarifHoraire = 2000;
    return {
      'heures': _customHeures,
      'prix': _customHeures * tarifHoraire,
      'economie': 0,
      'tarifHoraire': tarifHoraire,
      'custom': true,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B46C1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Recharger le compte',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // En-tête avec infos enfant
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF6B46C1),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: Text(
                    widget.eleveNom[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF6B46C1),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.eleveNom,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.eleveClasse,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Indicateur d'étapes
          _buildStepIndicator(),

          // Contenu selon l'étape
          Expanded(
            child: _buildStepContent(),
          ),

          // Bouton d'action
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStepDot(0, 'Forfait'),
          _buildStepLine(0),
          _buildStepDot(1, 'Paiement'),
          _buildStepLine(1),
          _buildStepDot(2, 'Confirmation'),
        ],
      ),
    );
  }

  Widget _buildStepDot(int step, String label) {
    final isActive = _currentStep >= step;
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF6B46C1) : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : Text(
                    '${step + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? const Color(0xFF6B46C1) : Colors.grey[600],
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int beforeStep) {
    final isActive = _currentStep > beforeStep;
    return Container(
      width: 40,
      height: 2,
      color: isActive ? const Color(0xFF6B46C1) : Colors.grey[300],
      margin: const EdgeInsets.only(bottom: 20),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildForfaitSelection();
      case 1:
        return _buildPaiementSelection();
      case 2:
        return _buildConfirmation();
      default:
        return Container();
    }
  }

  // ============================================================================
  // ÉTAPE 1 : SÉLECTION DU FORFAIT (AVEC PERSONNALISÉ)
  // ============================================================================

  Widget _buildForfaitSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choisissez votre forfait',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sélectionnez le nombre d\'heures de cours',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),

          // Liste des forfaits prédéfinis
          ...PaiementService.forfaits.where((f) => f['custom'] != true).map((forfait) {
            return _buildForfaitCard(forfait);
          }).toList(),

          // Forfait personnalisé
          _buildCustomForfaitCard(),
        ],
      ),
    );
  }

  Widget _buildForfaitCard(Map<String, dynamic> forfait) {
    final isSelected = _forfaitSelectionne == forfait && !_isCustomForfait;
    final isPopulaire = forfait['populaire'] == true;

    return GestureDetector(
      onTap: () {
        setState(() {
          _forfaitSelectionne = forfait;
          _isCustomForfait = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3F0FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF6B46C1) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF6B46C1).withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${forfait['heures']} heures',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? const Color(0xFF6B46C1)
                            : Colors.black,
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF6B46C1),
                        size: 28,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${forfait['prix']} FCFA',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B46C1),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${forfait['tarifHoraire']} FCFA/heure',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                if (forfait['economie'] > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Économisez ${forfait['economie']} FCFA',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (isPopulaire)
              Positioned(
                top: -10,
                right: -10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '⭐ POPULAIRE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomForfaitCard() {
    final customForfait = _getCustomForfait();
    final isSelected = _isCustomForfait;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isCustomForfait = true;
          _forfaitSelectionne = customForfait;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3F0FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF6B46C1) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF6B46C1).withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.tune,
                      color: isSelected ? const Color(0xFF6B46C1) : Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Forfait personnalisé',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? const Color(0xFF6B46C1) : Colors.black,
                      ),
                    ),
                  ],
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF6B46C1),
                    size: 28,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (isSelected) ...[
              // Slider pour choisir le nombre d'heures
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nombre d\'heures :',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B46C1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$_customHeures heures',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Slider(
                value: _customHeures.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                activeColor: const Color(0xFF6B46C1),
                label: '$_customHeures h',
                onChanged: (value) {
                  setState(() {
                    _customHeures = value.toInt();
                    _forfaitSelectionne = _getCustomForfait();
                  });
                },
              ),
              const SizedBox(height: 12),
              
              // Prix calculé
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B46C1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Prix total :',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    Text(
                      '${customForfait['prix']} FCFA',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B46C1),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text(
                'Choisissez le nombre exact d\'heures dont vous avez besoin',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // ÉTAPE 2 : SÉLECTION DU MODE DE PAIEMENT
  // ============================================================================

  Widget _buildPaiementSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mode de paiement',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choisissez votre méthode de paiement',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),

          // Liste des modes de paiement
          ...PaiementService.modesPaiement.map((mode) {
            return _buildModePaiementCard(mode);
          }).toList(),

          const SizedBox(height: 24),

          // Champ numéro de téléphone
          TextField(
            controller: _numeroController,
            decoration: InputDecoration(
              labelText: 'Votre numéro de téléphone',
              hintText: '+237 6XX XX XX XX',
              prefixIcon: const Icon(Icons.phone, color: Color(0xFF6B46C1)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF6B46C1), width: 2),
              ),
            ),
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 16),

          // Champ référence (optionnel)
          TextField(
            controller: _referenceController,
            decoration: InputDecoration(
              labelText: 'Référence de transaction (optionnel)',
              hintText: 'Ex: ABC123456',
              prefixIcon: const Icon(Icons.receipt_long, color: Color(0xFF6B46C1)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF6B46C1), width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModePaiementCard(Map<String, String> mode) {
    final isSelected = _modePaiementSelectionne == mode['code'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _modePaiementSelectionne = mode['code'];
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3F0FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF6B46C1) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              mode['icon']!,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mode['nom']!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? const Color(0xFF6B46C1)
                          : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Envoyer au: ${mode['numero']}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF6B46C1),
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // ÉTAPE 3 : CONFIRMATION
  // ============================================================================

  Widget _buildConfirmation() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Confirmation',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vérifiez les informations avant de valider',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),

          // Résumé
          _buildSummaryCard(),

          const SizedBox(height: 24),

          // Instructions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Instructions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[900],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '1. Effectuez le paiement au numéro indiqué\n'
                  '2. Validez votre demande ci-dessous\n'
                  '3. Votre paiement sera vérifié par notre équipe\n'
                  '4. Vous recevrez une notification de confirmation',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue[900],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final modePaiement = PaiementService.modesPaiement.firstWhere(
      (m) => m['code'] == _modePaiementSelectionne,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F0FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6B46C1)),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Enfant', widget.eleveNom),
          const Divider(height: 24),
          _buildSummaryRow('Classe', widget.eleveClasse),
          const Divider(height: 24),
          _buildSummaryRow(
            'Forfait',
            _isCustomForfait 
                ? 'Personnalisé : ${_forfaitSelectionne!['heures']} heures'
                : '${_forfaitSelectionne!['heures']} heures',
          ),
          const Divider(height: 24),
          _buildSummaryRow(
            'Montant',
            '${_forfaitSelectionne!['prix']} FCFA',
            isHighlight: true,
          ),
          const Divider(height: 24),
          _buildSummaryRow('Mode de paiement', modePaiement['nom']!),
          const Divider(height: 24),
          _buildSummaryRow('Numéro à créditer', modePaiement['numero']!),
          const Divider(height: 24),
          _buildSummaryRow('Votre numéro', _numeroController.text),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 18 : 14,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
              color: isHighlight ? const Color(0xFF6B46C1) : Colors.black,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // BOUTON D'ACTION
  // ============================================================================

  Widget _buildActionButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          setState(() {
                            _currentStep--;
                          });
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFF6B46C1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Retour',
                    style: TextStyle(
                      color: Color(0xFF6B46C1),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleNextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        _currentStep == 2 ? 'Valider le paiement' : 'Continuer',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // LOGIQUE DE NAVIGATION
  // ============================================================================

  void _handleNextStep() {
    if (_currentStep == 0) {
      // Validation forfait
      if (_forfaitSelectionne == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un forfait'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      // Validation paiement
      if (_modePaiementSelectionne == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un mode de paiement'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (_numeroController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez entrer votre numéro de téléphone'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      // Soumission finale
      _soumettrePaiement();
    }
  }

  Future<void> _soumettrePaiement() async {
    setState(() => _isLoading = true);

    try {
      final paiementId = await _paiementService.creerDemandePaiement(
        eleveId: widget.eleveId,
        eleveNom: widget.eleveNom,
        eleveClasse: widget.eleveClasse,
        forfait: _forfaitSelectionne!,
        modePaiement: _modePaiementSelectionne!,
        numeroPayeur: _numeroController.text,
        referenceTransaction: _referenceController.text.isNotEmpty
            ? _referenceController.text
            : null,
      );

      if (!mounted) return;

      // Afficher confirmation
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green[600],
                  size: 50,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Demande soumise !',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Votre demande de paiement est en cours de vérification. Vous recevrez une notification une fois validée.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Fermer dialog
                Navigator.pop(context); // Retour à l'écran précédent
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B46C1),
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}