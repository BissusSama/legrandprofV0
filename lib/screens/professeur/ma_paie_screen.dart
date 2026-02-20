import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/snackbar_helper.dart';
import 'transaction_detail_screen.dart';

class MaPaieScreen extends StatefulWidget {
  const MaPaieScreen({Key? key}) : super(key: key);

  @override
  State<MaPaieScreen> createState() => _MaPaieScreenState();
}

class _MaPaieScreenState extends State<MaPaieScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _showBottomSummary = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _showBottomSummary = true);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String get nextOpenDay {
    DateTime next = DateTime.now().add(const Duration(days: 1));
    while (next.weekday == DateTime.saturday ||
        next.weekday == DateTime.sunday) {
      next = next.add(const Duration(days: 1));
    }
    return '${next.day}/${next.month}/${next.year}';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Non connecté')));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, userSnap) {
        final userData = userSnap.hasData && userSnap.data!.exists
            ? userSnap.data!.data() as Map<String, dynamic>
            : <String, dynamic>{};

        final soldeTotal =
            (userData['solde'] as num?)?.toDouble() ?? 0.0;
        final virementEnCours =
            userData['virementEnCours'] as bool? ?? false;
        final dateInscription =
            userData['dateInscription'] as String? ?? '—';
        final nomPrenom =
            '${userData['prenom'] ?? ''} ${userData['nom'] ?? ''}'
                .trim();
        final telephone = userData['telephone'] as String? ?? '—';

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('missions')
              .where('professeurId', isEqualTo: uid)
              .snapshots(),
          builder: (context, missionsSnap) {
            final List<SoldeItem> soldes = [];
            double totalHeures = 0;
            double totalTravaille = 0;

            if (missionsSnap.hasData) {
              for (final doc in missionsSnap.data!.docs) {
                final d = doc.data() as Map<String, dynamic>;
                final h =
                    (d['heuresEffectuees'] as num?)?.toDouble() ?? 0;
                final t =
                    (d['tarifHoraire'] as num?)?.toDouble() ?? 0;
                totalHeures += h;
                totalTravaille += h * t;
              }
            }

            // Slide 0 : solde total
            soldes.add(SoldeItem(
              titre: 'Solde total',
              sousTitre: 'disponible',
              montant: soldeTotal,
              heures:
                  '${totalHeures.toStringAsFixed(1)} heure${totalHeures != 1 ? 's' : ''}',
            ));

            // Slides par mission
            if (missionsSnap.hasData) {
              for (final doc in missionsSnap.data!.docs) {
                final d = doc.data() as Map<String, dynamic>;
                final prenom = d['prenomEleve'] ?? '—';
                final niveau = d['niveauEleve'] ?? '';
                final matiere = d['matiere'] ?? '';
                final h =
                    (d['heuresEffectuees'] as num?)?.toDouble() ?? 0;
                final t =
                    (d['tarifHoraire'] as num?)?.toDouble() ?? 0;
                soldes.add(SoldeItem(
                  titre:
                      '$prenom${niveau.isNotEmpty ? ', $niveau' : ''}',
                  sousTitre: matiere,
                  montant: h * t,
                  heures:
                      '${h.toStringAsFixed(1)} heure${h != 1 ? 's' : ''}',
                ));
              }
            }

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('paiements')
                  .where('professeurId', isEqualTo: uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, paiSnap) {
                final transactions = <Transaction>[];
                if (paiSnap.hasData) {
                  for (final doc in paiSnap.data!.docs) {
                    final d = doc.data() as Map<String, dynamic>;
                    final ts = d['createdAt'] as Timestamp?;
                    transactions.add(Transaction(
                      id: doc.id
                          .substring(0,
                              doc.id.length >= 10 ? 10 : doc.id.length)
                          .toUpperCase(),
                      type: d['description'] ?? 'Virement de paie',
                      montant:
                          (d['montant'] as num?)?.toDouble() ?? 0,
                      destinataire: nomPrenom.isNotEmpty
                          ? nomPrenom
                          : 'Professeur',
                      telephone: telephone,
                      date: ts?.toDate() ?? DateTime.now(),
                      statut: TransactionStatut.succes,
                    ));
                  }
                }

                return Scaffold(
                  backgroundColor: const Color(0xFFF5F3FF),
                  appBar: AppBar(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    title: const Text(
                      'Ma paie',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.bold),
                    ),
                    centerTitle: true,
                  ),
                  body: Stack(
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 120),
                        child: Column(
                          children: [
                            // ── Carte solde + bouton ──────────────
                            Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Container(
                                  width: double.infinity,
                                  margin:
                                      const EdgeInsets.only(bottom: 25),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        const BorderRadius.only(
                                      bottomLeft: Radius.circular(50),
                                      bottomRight: Radius.circular(50),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24.0),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: 150,
                                          child: PageView.builder(
                                            controller: _pageController,
                                            onPageChanged: (i) =>
                                                setState(() =>
                                                    _currentPage = i),
                                            itemCount: soldes.length,
                                            itemBuilder:
                                                (context, index) {
                                              final s = soldes[index];
                                              return Column(
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .center,
                                                children: [
                                                  const SizedBox(
                                                      height: 4),
                                                  Text(s.titre,
                                                      textAlign:
                                                          TextAlign
                                                              .center,
                                                      style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight
                                                                  .w700,
                                                          color: Colors
                                                              .black)),
                                                  const SizedBox(
                                                      height: 2),
                                                  Text(s.sousTitre,
                                                      textAlign:
                                                          TextAlign
                                                              .center,
                                                      style: const TextStyle(
                                                          fontSize: 16,
                                                          color: Color(
                                                              0xFF6B46C1))),
                                                  const SizedBox(
                                                      height: 1),
                                                  Text(
                                                      '${s.montant.toStringAsFixed(0)} F',
                                                      textAlign:
                                                          TextAlign
                                                              .center,
                                                      style: const TextStyle(
                                                          fontSize: 36,
                                                          fontWeight:
                                                              FontWeight
                                                                  .w800,
                                                          color: Colors
                                                              .black)),
                                                  const SizedBox(
                                                      height: 1),
                                                  Text(s.heures,
                                                      textAlign:
                                                          TextAlign
                                                              .center,
                                                      style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight
                                                                  .w700,
                                                          color: Color(
                                                              0xFF38B7FF))),
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(
                                            soldes.length,
                                            (i) => AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              margin:
                                                  const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 3),
                                              width: _currentPage == i
                                                  ? 21
                                                  : 10,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: _currentPage == i
                                                    ? const Color(
                                                        0xFF6B46C1)
                                                    : Colors.grey[300],
                                                borderRadius:
                                                    BorderRadius
                                                        .circular(8),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 30),
                                      ],
                                    ),
                                  ),
                                ),

                                // Bouton virement
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 50),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: virementEnCours
                                          ? null
                                          : () => _demanderVirement(
                                              uid,
                                              soldeTotal,
                                              nomPrenom),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF6B46C1),
                                        disabledBackgroundColor:
                                            Colors.grey,
                                        disabledForegroundColor:
                                            Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                        ),
                                      ),
                                      child: Text(
                                        virementEnCours
                                            ? 'Demande de virement en cours'
                                            : 'Demander un virement',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Message virement en cours
                            if (virementEnCours) ...[
                              const SizedBox(height: 16),
                              Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 20),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEDD5),
                                  borderRadius:
                                      BorderRadius.circular(25),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline,
                                        size: 30,
                                        color: Color(0xFFEA580C)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Les heures seront validées au plus tard le $nextOpenDay par l\'administrateur. Montant actuel: ${soldeTotal.toStringAsFixed(0)} F',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            color: Color(0xFFEA580C)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 30),

                            // Historique des virements
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20),
                              child: Column(
                                children: [
                                  const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Historique des virements',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  if (transactions.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Text(
                                        'Aucun virement pour le moment',
                                        style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14),
                                      ),
                                    )
                                  else
                                    ...transactions.map(
                                        (t) => _buildTransactionCard(t)),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),
                          ],
                        ),
                      ),

                      // Container fixe animé en bas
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
                            offset: _showBottomSummary
                                ? Offset.zero
                                : const Offset(0, 0.15),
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
                                      offset: Offset(0, -2)),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Depuis le $dateInscription, vous avez travaillé',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600]),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${totalTravaille.toStringAsFixed(0)} F',
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B46C1)),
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
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TransactionDetailScreen(transaction: transaction),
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
                offset: const Offset(0, 2)),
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
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${transaction.date.day}/${transaction.date.month}/${transaction.date.year} à ${transaction.date.hour.toString().padLeft(2, '0')}h${transaction.date.minute.toString().padLeft(2, '0')}',
                    style:
                        TextStyle(fontSize: 14, color: Colors.grey[600]),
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

  Future<void> _demanderVirement(
      String uid, double soldeTotal, String nomPrenom) async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      final userRef =
          FirebaseFirestore.instance.collection('users').doc(uid);
      batch.update(userRef, {
        'virementEnCours': true,
        'dateDemandeVirement': FieldValue.serverTimestamp(),
      });

      final paiRef =
          FirebaseFirestore.instance.collection('paiements').doc();
      batch.set(paiRef, {
        'professeurId': uid,
        'montant': soldeTotal,
        'description': 'Virement de paie',
        'destinataire': nomPrenom,
        'statut': 'en_attente',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      if (mounted) {
        SnackBarHelper.showSuccess(
          context,
          message:
              'Demande de virement envoyée. Validation au plus tard le $nextOpenDay',
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, message: 'Erreur : $e');
      }
    }
  }
}

// ── Modèles (identiques à l'original) ────────────────────────────────────────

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