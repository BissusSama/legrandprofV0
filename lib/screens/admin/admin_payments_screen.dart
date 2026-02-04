// 📍 Emplacement : lib/screens/admin/admin_payments_screen.dart
// Page Suivi des finances (Paiements)

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../widgets/period_selection_bottom_sheet.dart';
import '../../widgets/financial_info_bottom_sheet.dart';
import '../../widgets/city_selection_bottom_sheet.dart';
import 'admin_transaction_detail_screen.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({Key? key}) : super(key: key);

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _showBottomSummary = false;
  String _selectedPeriod = 'Ce mois';
  
  // Filtres pour les transactions
  String? _selectedType; // 'Entrées' ou 'Sorties'
  String? _selectedCity;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Données de résumé financier par période
  Map<String, List<FinancialSummary>> get _financialDataByPeriod => {
    'Aujourd\'hui': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 150000,
        detail1: '125 Heures achetées',
        detail2: 'CMH : 1200 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 120000,
        detail1: '100 Heures consommées',
        detail2: 'CMH : 1200 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 100000,
        detail1: '100 Heures validées',
        detail2: 'CMH : 1000 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 85000,
        detail1: '42 Virements',
        detail2: 'MMV : 2024 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 20000,
        detail1: 'TM : 16,7%',
        detail2: 'MMH : 160 F/H',
      ),
    ],
    'Cette semaine': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 850000,
        detail1: '680 Heures achetées',
        detail2: 'CMH : 1250 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 650000,
        detail1: '520 Heures consommées',
        detail2: 'CMH : 1250 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 540000,
        detail1: '520 Heures validées',
        detail2: 'CMH : 1038 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 460000,
        detail1: '210 Virements',
        detail2: 'MMV : 2190 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 110000,
        detail1: 'TM : 16,9%',
        detail2: 'MMH : 162 F/H',
      ),
    ],
    'Ce mois': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 3522800,
        detail1: '2743 Heures achetées',
        detail2: 'CMH : 1871 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 2627710,
        detail1: '1842 Heures consommées',
        detail2: 'CMH : 1839 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 2172880,
        detail1: '1842 Heures validées',
        detail2: 'CMH : 1763 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 1869550,
        detail1: '822 Virements',
        detail2: 'MMV : 1744 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 454830,
        detail1: 'TM : 17,2%',
        detail2: 'MMH : 183 F/H',
      ),
    ],
    'Le mois dernier': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 2980000,
        detail1: '2350 Heures achetées',
        detail2: 'CMH : 1268 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 2250000,
        detail1: '1580 Heures consommées',
        detail2: 'CMH : 1424 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 1850000,
        detail1: '1580 Heures validées',
        detail2: 'CMH : 1171 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 1600000,
        detail1: '720 Virements',
        detail2: 'MMV : 2222 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 400000,
        detail1: 'TM : 17,8%',
        detail2: 'MMH : 253 F/H',
      ),
    ],
    'Ce trimestre': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 10500000,
        detail1: '8200 Heures achetées',
        detail2: 'CMH : 1280 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 7900000,
        detail1: '5500 Heures consommées',
        detail2: 'CMH : 1436 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 6500000,
        detail1: '5500 Heures validées',
        detail2: 'CMH : 1182 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 5600000,
        detail1: '2400 Virements',
        detail2: 'MMV : 2333 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 1400000,
        detail1: 'TM : 17,7%',
        detail2: 'MMH : 255 F/H',
      ),
    ],
    'Ce semestre': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 21000000,
        detail1: '16500 Heures achetées',
        detail2: 'CMH : 1273 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 15800000,
        detail1: '11000 Heures consommées',
        detail2: 'CMH : 1436 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 13000000,
        detail1: '11000 Heures validées',
        detail2: 'CMH : 1182 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 11200000,
        detail1: '4800 Virements',
        detail2: 'MMV : 2333 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 2800000,
        detail1: 'TM : 17,7%',
        detail2: 'MMH : 255 F/H',
      ),
    ],
    'Cette année': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 42270000,
        detail1: '33000 Heures achetées',
        detail2: 'CMH : 1281 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 31800000,
        detail1: '22000 Heures consommées',
        detail2: 'CMH : 1445 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 26000000,
        detail1: '22000 Heures validées',
        detail2: 'CMH : 1182 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 22400000,
        detail1: '9600 Virements',
        detail2: 'MMV : 2333 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 5600000,
        detail1: 'TM : 17,6%',
        detail2: 'MMH : 255 F/H',
      ),
    ],
    'Année dernière': [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 38500000,
        detail1: '30000 Heures achetées',
        detail2: 'CMH : 1283 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 29000000,
        detail1: '20000 Heures consommées',
        detail2: 'CMH : 1450 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 23600000,
        detail1: '20000 Heures validées',
        detail2: 'CMH : 1180 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 20400000,
        detail1: '8800 Virements',
        detail2: 'MMV : 2318 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 5400000,
        detail1: 'TM : 18,6%',
        detail2: 'MMH : 270 F/H',
      ),
    ],
  };

  List<FinancialSummary> get financialData => _financialDataByPeriod[_selectedPeriod] ?? _financialDataByPeriod['Ce mois']!;

  // Mock data pour les transactions
  final List<Transaction> _allTransactions = [
    // Entrées (Paiements des familles)
    Transaction(
      id: 'TRX001',
      type: TransactionType.entree,
      nom: 'Famille TEDONFACK',
      ville: 'Yaoundé',
      montant: 10300,
      date: DateTime(2025, 10, 3, 12, 32),
    ),
    Transaction(
      id: 'TRX002',
      type: TransactionType.entree,
      nom: 'Famille FOUDA',
      ville: 'Douala',
      montant: 32800,
      date: DateTime(2025, 10, 2, 20, 17),
    ),
    Transaction(
      id: 'TRX003',
      type: TransactionType.entree,
      nom: 'Famille KOUODJIP',
      ville: 'Yaoundé',
      montant: 21300,
      date: DateTime(2025, 10, 1, 10, 44),
    ),
    Transaction(
      id: 'TRX004',
      type: TransactionType.entree,
      nom: 'Famille MBIDA',
      ville: 'Bafoussam',
      montant: 18000,
      date: DateTime(2025, 9, 30, 15, 20),
    ),
    Transaction(
      id: 'TRX005',
      type: TransactionType.entree,
      nom: 'Famille NOUMENI',
      ville: 'Yaoundé',
      montant: 25000,
      date: DateTime(2025, 9, 29, 9, 15),
    ),
    // Sorties (Virements aux professeurs)
    Transaction(
      id: 'TRX006',
      type: TransactionType.sortie,
      nom: 'Daniel TOUKEA DJOU',
      ville: 'Yaoundé',
      montant: 42800,
      date: DateTime(2025, 10, 3, 14, 0),
    ),
    Transaction(
      id: 'TRX007',
      type: TransactionType.sortie,
      nom: 'Carmen KANMEGNE',
      ville: 'Douala',
      montant: 38900,
      date: DateTime(2025, 10, 2, 11, 30),
    ),
    Transaction(
      id: 'TRX008',
      type: TransactionType.sortie,
      nom: 'Elysée DJIELE',
      ville: 'Yaoundé',
      montant: 28600,
      date: DateTime(2025, 10, 1, 16, 45),
    ),
    Transaction(
      id: 'TRX009',
      type: TransactionType.sortie,
      nom: 'Marie FOTSO',
      ville: 'Bafoussam',
      montant: 35000,
      date: DateTime(2025, 9, 30, 10, 0),
    ),
    Transaction(
      id: 'TRX010',
      type: TransactionType.sortie,
      nom: 'Jean KAMGA',
      ville: 'Yaoundé',
      montant: 29500,
      date: DateTime(2025, 9, 29, 13, 20),
    ),
  ];

  List<Transaction> get _filteredTransactions {
    var filtered = _allTransactions.where((transaction) {
      // Filtre par type
      if (_selectedType != null) {
        if (_selectedType == 'Entrées' && transaction.type != TransactionType.entree) {
          return false;
        }
        if (_selectedType == 'Sorties' && transaction.type != TransactionType.sortie) {
          return false;
        }
      }

      // Filtre par ville
      if (_selectedCity != null && transaction.ville != _selectedCity) {
        return false;
      }

      // Filtre par recherche
      if (_searchQuery.isNotEmpty) {
        if (!transaction.nom.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }

      // Filtre par période
      if (!_isTransactionInPeriod(transaction)) {
        return false;
      }

      return true;
    }).toList();

    // Tri par date (plus récent en premier)
    filtered.sort((a, b) => b.date.compareTo(a.date));
    
    return filtered;
  }

  bool _isTransactionInPeriod(Transaction transaction) {
    final now = DateTime.now();
    final transactionDate = transaction.date;

    switch (_selectedPeriod) {
      case 'Aujourd\'hui':
        return transactionDate.year == now.year &&
               transactionDate.month == now.month &&
               transactionDate.day == now.day;

      case 'Cette semaine':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return transactionDate.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
               transactionDate.isBefore(endOfWeek.add(const Duration(days: 1)));

      case 'Ce mois':
        return transactionDate.year == now.year &&
               transactionDate.month == now.month;

      case 'Le mois dernier':
        final lastMonth = DateTime(now.year, now.month - 1);
        return transactionDate.year == lastMonth.year &&
               transactionDate.month == lastMonth.month;

      case 'Ce trimestre':
        final currentQuarter = ((now.month - 1) ~/ 3) + 1;
        final transactionQuarter = ((transactionDate.month - 1) ~/ 3) + 1;
        return transactionDate.year == now.year &&
               transactionQuarter == currentQuarter;

      case 'Ce semestre':
        final currentSemester = now.month <= 6 ? 1 : 2;
        final transactionSemester = transactionDate.month <= 6 ? 1 : 2;
        return transactionDate.year == now.year &&
               transactionSemester == currentSemester;

      case 'Cette année':
        return transactionDate.year == now.year;

      case 'Année dernière':
        return transactionDate.year == now.year - 1;

      default:
        // Pour les périodes manuelles (format: "Du JJ/MM/AAAA au JJ/MM/AAAA")
        if (_selectedPeriod.startsWith('Du ')) {
          // TODO: Parser la période manuelle et filtrer
          return true;
        }
        return true;
    }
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          'Paiements',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height - 
                AppBar().preferredSize.height - 
                MediaQuery.of(context).padding.top,
        child: Stack(
          children: [
            // Contenu scrollable
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                children: [
                // Carte résumé avec Stack et bouton superposé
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
                            // Carrousel des périodes
                            SizedBox(
                              height: 180,
                              child: PageView.builder(
                                controller: _pageController,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentPage = index;
                                  });
                                },
                                itemCount: financialData.length,
                                itemBuilder: (context, index) {
                                  final data = financialData[index];
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            data.titre,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          GestureDetector(
                                            onTap: () {
                                              FinancialInfoBottomSheet.show(
                                                context,
                                                data.titre,
                                              );
                                            },
                                            child: Icon(
                                              Icons.info_outline,
                                              size: 16,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        data.sousTitre,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B46C1),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${data.montant.toStringAsFixed(0)} F',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        data.detail1,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF38B7FF),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        data.detail2,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[600],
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
                                financialData.length,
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

                            const SizedBox(height: 12),

                            // Info text
                            Text(
                              'Les heures comptabilisées ici sont celles qui ont été validées par le parent',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                height: 1.4,
                              ),
                            ),

                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),

                    // Bouton export superposé
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 50),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _exportData,
                          icon: const Icon(Icons.download, size: 20, color: Colors.white),
                          label: const Text(
                            'Exporter les données',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6B46C1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Historique des transactions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const Text(
                        'Historique des transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Filtres
                      _buildTransactionFilters(),

                      const SizedBox(height: 12),

                      // Nombre de transactions
                      Text(
                        '${_filteredTransactions.length} transaction${_filteredTransactions.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Liste des transactions
                      ..._filteredTransactions.map((transaction) => _buildTransactionCard(transaction)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),

          // Bouton de sélection de période fixe en bas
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
                  padding: const EdgeInsets.all(20.0),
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
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        final period = await PeriodSelectionBottomSheet.show(
                          context,
                          selectedPeriod: _selectedPeriod,
                        );
                        if (period != null) {
                          setState(() {
                            _selectedPeriod = period;
                            _currentPage = 0; // Réinitialiser à la première page
                          });
                          // Animer vers la première page du carrousel
                          _pageController.animateToPage(
                            0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B4CE6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _selectedPeriod,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildTransactionFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Filtre Type
          GestureDetector(
            onTap: () async {
              final type = await showModalBottomSheet<String>(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (context) => _buildTypeSelectionSheet(),
              );
              if (type != null) {
                setState(() {
                  _selectedType = type;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedType != null ? AppColors.primaryPurple : Colors.white,
                border: Border.all(
                  color: _selectedType != null ? AppColors.primaryPurple : AppColors.greyMedium,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedType != null) ...[
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedType = null;
                        });
                      },
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    _selectedType ?? 'Type',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _selectedType != null ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Filtre Ville
          GestureDetector(
            onTap: () async {
              final city = await CitySelectionBottomSheet.show(
                context,
                selectedCity: _selectedCity,
              );
              if (city != null) {
                setState(() {
                  _selectedCity = city;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedCity != null ? AppColors.primaryPurple : Colors.white,
                border: Border.all(
                  color: _selectedCity != null ? AppColors.primaryPurple : AppColors.greyMedium,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedCity != null) ...[
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCity = null;
                        });
                      },
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    _selectedCity ?? 'Ville',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _selectedCity != null ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Champ de recherche
          Container(
            width: 200,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.greyMedium),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Rechercher',
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: AppColors.textLight,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 20,
                  color: AppColors.textLight,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              ),
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelectionSheet() {
    final types = ['Entrées', 'Sorties'];
    String? selectedType = _selectedType;

    return StatefulBuilder(
      builder: (context, setModalState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.5,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Type de transaction',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),

              // Types list
              Expanded(
                child: ListView.builder(
                  itemCount: types.length,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemBuilder: (context, index) {
                    final type = types[index];
                    final isSelected = selectedType == type;

                    return InkWell(
                      onTap: () {
                        setModalState(() {
                          selectedType = type;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryPurple.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                type,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppColors.primaryPurple
                                      : AppColors.textDark,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.primaryPurple,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bouton de confirmation
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: selectedType != null
                        ? () {
                            Navigator.pop(context, selectedType);
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPurple,
                      disabledBackgroundColor: AppColors.greyMedium,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Filtrer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    final isEntree = transaction.type == TransactionType.entree;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminTransactionDetailScreen(
              transactionId: transaction.id,
            ),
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
            // Icône entrée/sortie
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isEntree 
                    ? const Color(0xFF10B981).withOpacity(0.1)
                    : const Color(0xFFEF4444).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isEntree ? Icons.arrow_downward : Icons.arrow_upward,
                color: isEntree ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Informations
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${transaction.montant.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.nom,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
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
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(Payment payment) {
    Color statutColor;
    String statutLabel;

    switch (payment.statut) {
      case PaymentStatut.succes:
        statutColor = const Color(0xFF10B981);
        statutLabel = 'Réussi';
        break;
      case PaymentStatut.enCours:
        statutColor = const Color(0xFFF59E0B);
        statutLabel = 'En attente';
        break;
      case PaymentStatut.echoue:
        statutColor = const Color(0xFFEF4444);
        statutLabel = 'Échoué';
        break;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminTransactionDetailScreen(
              transactionId: payment.id,
            ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.payment, size: 16, color: Color(0xFF38B7FF)),
                    const SizedBox(width: 6),
                    Text(
                      payment.mode,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF38B7FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statutColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statutLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statutColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${payment.montant.toStringAsFixed(0)} FCFA',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Famille ${payment.famille}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              payment.mission,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${payment.date.day}/${payment.date.month}/${payment.date.year} à ${payment.date.hour.toString().padLeft(2, '0')}h${payment.date.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Exporter les données'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_download, color: Color(0xFF10B981)),
              title: const Text('Export Excel'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Export Excel en cours...'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Color(0xFFEF4444)),
              title: const Text('Export PDF'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Export PDF en cours...'),
                    backgroundColor: Color(0xFF6B46C1),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

enum PaymentStatut { succes, enCours, echoue }

class FinancialSummary {
  final String titre;
  final String sousTitre;
  final double montant;
  final String detail1;
  final String detail2;

  FinancialSummary({
    required this.titre,
    required this.sousTitre,
    required this.montant,
    required this.detail1,
    required this.detail2,
  });
}

enum TransactionType { entree, sortie }

class Transaction {
  final String id;
  final TransactionType type;
  final String nom;
  final String ville;
  final double montant;
  final DateTime date;

  Transaction({
    required this.id,
    required this.type,
    required this.nom,
    required this.ville,
    required this.montant,
    required this.date,
  });
}

class Payment {
  final String id;
  final String famille;
  final double montant;
  final DateTime date;
  final PaymentStatut statut;
  final String mission;
  final String mode;

  Payment({
    required this.id,
    required this.famille,
    required this.montant,
    required this.date,
    required this.statut,
    required this.mission,
    required this.mode,
  });
}
