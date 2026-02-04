import 'package:flutter/material.dart';
import '../../utils/snackbar_helper.dart';
import 'transaction_detail_screen.dart';

class MaPaieScreen extends StatefulWidget {
  const MaPaieScreen({Key? key}) : super(key: key);

  @override
  State<MaPaieScreen> createState() => _MaPaieScreenState();
}

class _MaPaieScreenState extends State<MaPaieScreen> {
  bool virementEnCours = false;
  DateTime? dateDemandeVirement;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _showBottomSummary = false;

  // Données de test - à remplacer par vraies données
  final double soldeTotal = 32800;
  final List<SoldeItem> soldes = [
    SoldeItem(
      titre: 'Solde total',
      sousTitre: 'disponible',
      montant: 32800,
      heures: '47,5 heures',
    ),
    SoldeItem(
      titre: 'Anaë, 3ème',
      sousTitre: 'Mathématiques',
      montant: 12500,
      heures: '21 heures',
    ),
    SoldeItem(
      titre: 'Chloé, 3ème',
      sousTitre: 'PCT',
      montant: 8300,
      heures: '14,5 heures',
    ),
    SoldeItem(
      titre: 'Junior, 4ème',
      sousTitre: 'Français',
      montant: 12000,
      heures: '11 heures',
    ),
  ];
  
  final List<Transaction> transactions = [
    Transaction(
      id: '42942D948F',
      type: 'Virement de paie',
      montant: 10300,
      destinataire: 'Daniel TOUKEA',
      telephone: '+237 677213849',
      date: DateTime(2025, 10, 13, 12, 32, 43),
      statut: TransactionStatut.succes,
    ),
    Transaction(
      id: 'A8392KL29F',
      type: 'Virement de paie',
      montant: 32800,
      destinataire: 'Daniel TOUKEA',
      telephone: '+237 677213849',
      date: DateTime(2025, 9, 22, 20, 7),
      statut: TransactionStatut.succes,
    ),
    Transaction(
      id: 'B7283JM18E',
      type: 'Virement de paie',
      montant: 21300,
      destinataire: 'Daniel TOUKEA',
      telephone: '+237 677213849',
      date: DateTime(2025, 9, 8, 10, 44),
      statut: TransactionStatut.succes,
    ),
    Transaction(
      id: 'C9174HN27D',
      type: 'Virement de paie',
      montant: 21300,
      destinataire: 'Daniel TOUKEA',
      telephone: '+237 677213849',
      date: DateTime(2025, 8, 13, 10, 44),
      statut: TransactionStatut.succes,
    ),
  ];

  double get totalTravaille {
    return 597200; // Montant total travaillé depuis le 12 mai 2024
  }

  String get nextOpenDay {
    // Calculer le prochain jour ouvrable
    final now = DateTime.now();
    DateTime next = now.add(const Duration(days: 1));
    
    // Sauter le weekend
    while (next.weekday == DateTime.saturday || next.weekday == DateTime.sunday) {
      next = next.add(const Duration(days: 1));
    }
    
    return '${next.day}/${next.month}/${next.year}';
  }

  @override
  void initState() {
    super.initState();
    // Démarrer l'animation après la construction
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _showBottomSummary = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ma paie',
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
          // Contenu scrollable
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120), // Espace pour le container fixe
            child: Column(
              children: [
                // Carte solde avec Stack et bouton superposé (pleine largeur, collée à l'AppBar)
                Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                  // Container blanc pour les éléments principaux
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          // Carrousel des soldes
                          SizedBox(
                            height: 150,
                            child: PageView.builder(
                              controller: _pageController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentPage = index;
                                });
                              },
                              itemCount: soldes.length,
                              itemBuilder: (context, index) {
                                final solde = soldes[index];
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      solde.titre,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      solde.sousTitre,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF6B46C1),
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '${solde.montant.toStringAsFixed(0)} F',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      solde.heures,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF38B7FF),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          
                          // Indicateurs de page
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              soldes.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: _currentPage == index ? 21 : 10,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentPage == index 
                                      ? const Color(0xFF6B46C1) 
                                      : Colors.grey[300],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 30), // Espace pour le bouton superposé
                        ],
                      ),
                    ),
                  ),

                  // Bouton demander virement superposé (expanded)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: virementEnCours ? null : _demanderVirement,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B46C1),
                          disabledBackgroundColor: Colors.grey,
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          virementEnCours 
                              ? 'Demande de virement en cours'
                              : 'Demander un virement',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                ),

                // Message d'attente si virement en cours (hors du container blanc)
                if (virementEnCours) ...[
                  const SizedBox(height: 16),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEDD5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 30,
                          color: Color(0xFFEA580C),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Les heures seront validées au plus tard le $nextOpenDay par l\'administrateur. Montant actuel: ${soldeTotal.toStringAsFixed(0)} F',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFFEA580C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 30),

                // Historique des virements avec marges
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Historique des virements',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Liste des transactions
                      ...transactions.map((transaction) => _buildTransactionCard(transaction)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),

      // Container fixe animé en bas avec le résumé total
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          opacity: _showBottomSummary ? 1 : 0,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            offset: _showBottomSummary ? Offset.zero : const Offset(0, 0.15),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Du 12 mai 2024 à aujourd\'hui, vous avez travaillé',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${totalTravaille.toStringAsFixed(0)} F',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B46C1),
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

  Widget _buildTransactionCard(Transaction transaction) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionDetailScreen(transaction: transaction),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${transaction.montant.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${transaction.date.day}/${transaction.date.month}/${transaction.date.year} à ${transaction.date.hour.toString().padLeft(2, '0')}h${transaction.date.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _demanderVirement() {
    setState(() {
      virementEnCours = true;
      dateDemandeVirement = DateTime.now();
    });

    SnackBarHelper.showSuccess(
      context,
      message: 'Demande de virement envoyée. Validation au plus tard le $nextOpenDay',
      duration: const Duration(seconds: 3),
    );
  }
}

enum TransactionStatut { succes, enCours, echoue }

class SoldeItem {
  final String titre;
  final String sousTitre;
  final double montant;
  final String heures;

  SoldeItem({
    required this.titre,
    required this.sousTitre,
    required this.montant,
    required this.heures,
  });
}

class Transaction {
  final String id;
  final String type;
  final double montant;
  final String destinataire;
  final String telephone;
  final DateTime date;
  final TransactionStatut statut;

  Transaction({
    required this.id,
    required this.type,
    required this.montant,
    required this.destinataire,
    required this.telephone,
    required this.date,
    required this.statut,
  });
}