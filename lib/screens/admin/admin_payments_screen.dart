// 📍 Emplacement : lib/screens/admin/admin_payments_screen.dart
// Page Suivi des finances (Paiements) - Design ORIGINAL avec données RÉELLES

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _currentPage = 0;
  bool _showBottomSummary = false;
  String _selectedPeriod = 'Ce mois';
  
  // Filtres pour les transactions
  String? _selectedType; // 'Entrées' ou 'Sorties'
  String? _selectedCity;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Données financières par période (calculées en temps réel)
  List<FinancialSummary> _financialData = [];
  bool _isLoadingFinancialData = false;

  // Transactions réelles
  List<Transaction> _allTransactions = [];
  bool _isLoadingTransactions = false;

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
    _loadTransactions();
    
    // Démarrer l'animation après la construction
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _showBottomSummary = true;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CHARGEMENT DES DONNÉES FINANCIÈRES RÉELLES
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _loadFinancialData() async {
    setState(() => _isLoadingFinancialData = true);
    
    try {
      DateTime startDate = _getStartDateForPeriod(_selectedPeriod);
      DateTime endDate = DateTime.now();

      // 1. Total versements (recharges approuvées)
      QuerySnapshot rechargesSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'approved')
          .where('dateValidation', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('dateValidation', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      double totalVersements = 0;
      for (var doc in rechargesSnapshot.docs) {
        totalVersements += ((doc.data() as Map<String, dynamic>)['montant'] ?? 0).toDouble();
      }

      // 2. Versements consommés (via missions)
      QuerySnapshot missionsSnapshot = await _firestore
          .collection('missions')
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      double totalConsomme = 0;
      double totalHeuresConsommees = 0;
      double totalDu = 0;
      double totalHeuresValidees = 0;
      double margeBrute = 0;

      for (var doc in missionsSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        totalConsomme += (data['totalMontantAPayer'] ?? 0).toDouble();
        totalHeuresConsommees += (data['totalHeuresValidated'] ?? 0).toDouble();
        totalDu += (data['totalMontantVerseProf'] ?? 0).toDouble();
        totalHeuresValidees += (data['totalHeuresValidated'] ?? 0).toDouble();
        margeBrute += (data['commissionPlateforme'] ?? 0).toDouble();
      }

      // 3. Total virements effectués
      QuerySnapshot virementsSnapshot = await _firestore
          .collection('virements')
          .where('dateVirement', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('dateVirement', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .where('statutVirement', isEqualTo: 'success')
          .get();

      double totalVirements = 0;
      for (var doc in virementsSnapshot.docs) {
        totalVirements += ((doc.data() as Map<String, dynamic>)['montant'] ?? 0).toDouble();
      }

      // Calculs des moyennes
      double cmhVersements = totalHeuresConsommees > 0 ? totalVersements / totalHeuresConsommees : 0;
      double cmhConsomme = totalHeuresConsommees > 0 ? totalConsomme / totalHeuresConsommees : 0;
      double cmhDu = totalHeuresValidees > 0 ? totalDu / totalHeuresValidees : 0;
      double mmvVirements = virementsSnapshot.docs.isNotEmpty ? totalVirements / virementsSnapshot.docs.length : 0;
      double tauxMarge = totalConsomme > 0 ? (margeBrute / totalConsomme) * 100 : 0;
      double mmhMarge = totalHeuresValidees > 0 ? margeBrute / totalHeuresValidees : 0;

      setState(() {
        _financialData = [
          FinancialSummary(
            titre: 'Total versements',
            sousTitre: 'Familles',
            montant: totalVersements,
            detail1: '${totalHeuresConsommees.toStringAsFixed(0)} Heures achetées',
            detail2: 'CMH : ${cmhVersements.toStringAsFixed(0)} F/H',
          ),
          FinancialSummary(
            titre: 'Versements consommés',
            sousTitre: 'Familles',
            montant: totalConsomme,
            detail1: '${totalHeuresConsommees.toStringAsFixed(0)} Heures consommées',
            detail2: 'CMH : ${cmhConsomme.toStringAsFixed(0)} F/H',
          ),
          FinancialSummary(
            titre: 'Total dû',
            sousTitre: 'Professeurs',
            montant: totalDu,
            detail1: '${totalHeuresValidees.toStringAsFixed(0)} Heures validées',
            detail2: 'CMH : ${cmhDu.toStringAsFixed(0)} F/H',
          ),
          FinancialSummary(
            titre: 'Total virements',
            sousTitre: 'Professeurs',
            montant: totalVirements,
            detail1: '${virementsSnapshot.docs.length} Virements',
            detail2: 'MMV : ${mmvVirements.toStringAsFixed(0)} F/H',
          ),
          FinancialSummary(
            titre: 'Marge brute',
            sousTitre: 'Commissions',
            montant: margeBrute,
            detail1: 'TM : ${tauxMarge.toStringAsFixed(1)}%',
            detail2: 'MMH : ${mmhMarge.toStringAsFixed(0)} F/H',
          ),
        ];
        _isLoadingFinancialData = false;
      });
    } catch (e) {
      print('Erreur chargement données financières: $e');
      setState(() {
        _financialData = _getEmptyFinancialSummary();
        _isLoadingFinancialData = false;
      });
    }
  }

  List<FinancialSummary> _getEmptyFinancialSummary() {
    return [
      FinancialSummary(
        titre: 'Total versements',
        sousTitre: 'Familles',
        montant: 0,
        detail1: '0 Heures achetées',
        detail2: 'CMH : 0 F/H',
      ),
      FinancialSummary(
        titre: 'Versements consommés',
        sousTitre: 'Familles',
        montant: 0,
        detail1: '0 Heures consommées',
        detail2: 'CMH : 0 F/H',
      ),
      FinancialSummary(
        titre: 'Total dû',
        sousTitre: 'Professeurs',
        montant: 0,
        detail1: '0 Heures validées',
        detail2: 'CMH : 0 F/H',
      ),
      FinancialSummary(
        titre: 'Total virements',
        sousTitre: 'Professeurs',
        montant: 0,
        detail1: '0 Virements',
        detail2: 'MMV : 0 F/H',
      ),
      FinancialSummary(
        titre: 'Marge brute',
        sousTitre: 'Commissions',
        montant: 0,
        detail1: 'TM : 0%',
        detail2: 'MMH : 0 F/H',
      ),
    ];
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CHARGEMENT DES TRANSACTIONS RÉELLES (FAMILLES + PROFESSEURS)
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _loadTransactions() async {
    setState(() => _isLoadingTransactions = true);
    
    try {
      List<Transaction> transactions = [];

      // 1. ENTRÉES : Recharges approuvées (paiements des familles)
      QuerySnapshot rechargesSnapshot = await _firestore
          .collection('recharges')
          .where('statut', isEqualTo: 'approved')
          .orderBy('dateValidation', descending: true)
          .limit(100)
          .get();

      for (var doc in rechargesSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        
        // Récupérer le nom de la famille
        String nom = 'Famille Inconnue';
        String ville = '';
        
        if (data['familleId'] != null) {
          try {
            var familleDoc = await _firestore.collection('familles').doc(data['familleId']).get();
            if (familleDoc.exists) {
              var familleData = familleDoc.data()!;
              nom = 'Famille ${familleData['nom'] ?? ''}'.trim();
              ville = familleData['ville'] ?? '';
            }
          } catch (e) {
            print('Erreur récupération famille: $e');
          }
        }

        transactions.add(Transaction(
          id: doc.id,
          type: TransactionType.entree,
          nom: nom,
          ville: ville,
          montant: (data['montant'] ?? 0).toDouble(),
          date: (data['dateValidation'] as Timestamp?)?.toDate() ?? DateTime.now(),
        ));
      }

      // 2. SORTIES : Virements aux professeurs
      QuerySnapshot virementsSnapshot = await _firestore
          .collection('virements')
          .where('statutVirement', isEqualTo: 'success')
          .orderBy('dateVirement', descending: true)
          .limit(100)
          .get();

      for (var doc in virementsSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        
        // Récupérer le nom du professeur
        String nom = 'Professeur Inconnu';
        String ville = '';
        
        if (data['profId'] != null) {
          try {
            var profDoc = await _firestore.collection('professeurs').doc(data['profId']).get();
            if (profDoc.exists) {
              var profData = profDoc.data()!;
              nom = '${profData['nom'] ?? ''} ${profData['prenom'] ?? ''}'.trim();
              ville = profData['ville'] ?? '';
            }
          } catch (e) {
            print('Erreur récupération prof: $e');
          }
        }

        transactions.add(Transaction(
          id: doc.id,
          type: TransactionType.sortie,
          nom: nom,
          ville: ville,
          montant: (data['montant'] ?? 0).toDouble(),
          date: (data['dateVirement'] as Timestamp?)?.toDate() ?? DateTime.now(),
        ));
      }

      // Trier par date (plus récent en premier)
      transactions.sort((a, b) => b.date.compareTo(a.date));

      setState(() {
        _allTransactions = transactions;
        _isLoadingTransactions = false;
      });
    } catch (e) {
      print('Erreur chargement transactions: $e');
      setState(() {
        _allTransactions = [];
        _isLoadingTransactions = false;
      });
    }
  }

  DateTime _getStartDateForPeriod(String period) {
    DateTime now = DateTime.now();
    switch (period) {
      case 'Aujourd\'hui':
        return DateTime(now.year, now.month, now.day);
      case 'Cette semaine':
        return now.subtract(Duration(days: now.weekday - 1));
      case 'Ce mois':
        return DateTime(now.year, now.month, 1);
      case 'Le mois dernier':
        return DateTime(now.year, now.month - 1, 1);
      case 'Ce trimestre':
        int currentQuarter = ((now.month - 1) ~/ 3);
        return DateTime(now.year, currentQuarter * 3 + 1, 1);
      case 'Ce semestre':
        int currentSemester = now.month <= 6 ? 1 : 7;
        return DateTime(now.year, currentSemester, 1);
      case 'Cette année':
        return DateTime(now.year, 1, 1);
      case 'Année dernière':
        return DateTime(now.year - 1, 1, 1);
      default:
        return DateTime(now.year, now.month, 1);
    }
  }

  // Filtrage des transactions
  List<Transaction> get _filteredTransactions {
    return _allTransactions.where((transaction) {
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
        return true;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // ACTIONS ADMIN SUR PAIEMENTS
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _confirmerPaiement(String rechargeId) async {
    try {
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? 'admin';
      
      DocumentSnapshot rechargeDoc = await _firestore.collection('recharges').doc(rechargeId).get();
      if (!rechargeDoc.exists) return;
      
      var rechargeData = rechargeDoc.data() as Map<String, dynamic>;
      String familleId = rechargeData['familleId'];
      double montant = (rechargeData['montant'] ?? 0).toDouble();

      WriteBatch batch = _firestore.batch();

      // 1. Mettre à jour la recharge
      batch.update(_firestore.collection('recharges').doc(rechargeId), {
        'statut': 'approved',
        'dateValidation': FieldValue.serverTimestamp(),
        'validePar': adminId,
      });

      // 2. Mettre à jour le wallet
      batch.update(_firestore.collection('wallets').doc(familleId), {
        'solde': FieldValue.increment(montant),
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      // 3. Créer une transaction
      batch.set(_firestore.collection('transactions').doc(), {
        'familleId': familleId,
        'type': 'recharge',
        'montant': montant,
        'moyenPaiement': rechargeData['moyenPaiement'],
        'statut': 'success',
        'rechargeId': rechargeId,
        'validePar': adminId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // Recharger les données
      _loadTransactions();
      _loadFinancialData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Paiement confirmé avec succès'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      print('Erreur confirmation: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la confirmation'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    }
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
      body: SizedBox(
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
                              _isLoadingFinancialData
                                  ? const SizedBox(
                                      height: 180,
                                      child: Center(child: CircularProgressIndicator()),
                                    )
                                  : SizedBox(
                                      height: 180,
                                      child: PageView.builder(
                                        controller: _pageController,
                                        onPageChanged: (index) {
                                          setState(() {
                                            _currentPage = index;
                                          });
                                        },
                                        itemCount: _financialData.length,
                                        itemBuilder: (context, index) {
                                          final data = _financialData[index];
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
                                  _financialData.length,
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
                        if (_isLoadingTransactions)
                          const Center(child: CircularProgressIndicator())
                        else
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
                              _currentPage = 0;
                            });
                            _pageController.animateToPage(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                            // Recharger les données
                            _loadFinancialData();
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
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
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.primaryPurple,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bouton Appliquer
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, selectedType);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Appliquer',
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
          ),
        );
      },
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    final bool isEntree = transaction.type == TransactionType.entree;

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