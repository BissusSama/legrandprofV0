// 📍 Emplacement : lib/screens/admin/gestion_finance_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/app_theme.dart';

class GestionFinanceScreen extends StatefulWidget {
  const GestionFinanceScreen({Key? key}) : super(key: key);

  @override
  State<GestionFinanceScreen> createState() => _GestionFinanceScreenState();
}

class _GestionFinanceScreenState extends State<GestionFinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
          'Gestion financière',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download, color: Colors.black),
            onPressed: () {
              // TODO: Export data
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () {
              // TODO: Filters
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryPurple,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryPurple,
          tabs: const [
            Tab(text: 'Vue d\'ensemble'),
            Tab(text: 'Paiements'),
            Tab(text: 'Virements'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _VueEnsembleTab(),
          _PaiementsTab(),
          _VirementsTab(),
        ],
      ),
    );
  }
}

// ==================== ONGLET VUE D'ENSEMBLE ====================
class _VueEnsembleTab extends StatelessWidget {
  const _VueEnsembleTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Ligne 1 : CA Mensuel + CA Journalier
          Row(
            children: [
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _getCAMensuelStream(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const _StatCard(
                        icon: Icons.trending_up,
                        iconBg: Color(0xFFDCFCE7),
                        iconColor: Color(0xFF10B981),
                        title: 'CA Mensuel',
                        value: '...',
                        subtitle: 'Chargement...',
                        subtitleColor: Color(0xFF10B981),
                      );
                    }

                    final caMensuel = _calculateCA(snap.data?.docs ?? []);
                    final previousMonthCA = 8500000.0; // TODO: calculer mois précédent
                    final variation = previousMonthCA > 0
                        ? ((caMensuel - previousMonthCA) / previousMonthCA * 100)
                        : 0.0;
                    final variationText = variation >= 0
                        ? '+${variation.toStringAsFixed(0)}% vs mois dernier'
                        : '${variation.toStringAsFixed(0)}% vs mois dernier';

                    return _StatCard(
                      icon: Icons.trending_up,
                      iconBg: const Color(0xFFDCFCE7),
                      iconColor: const Color(0xFF10B981),
                      title: 'CA Mensuel',
                      value: _formatAmount(caMensuel),
                      subtitle: variationText,
                      subtitleColor: const Color(0xFF10B981),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _getCAJournalierStream(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const _StatCard(
                        icon: Icons.calendar_today,
                        iconBg: Color(0xFFDCEEFF),
                        iconColor: Color(0xFF3B82F6),
                        title: 'CA Journalier',
                        value: '...',
                        subtitle: 'Aujourd\'hui',
                        subtitleColor: Color(0xFF3B82F6),
                      );
                    }

                    final caJour = _calculateCA(snap.data?.docs ?? []);

                    return _StatCard(
                      icon: Icons.calendar_today,
                      iconBg: const Color(0xFFDCEEFF),
                      iconColor: const Color(0xFF3B82F6),
                      title: 'CA Journalier',
                      value: _formatAmount(caJour),
                      subtitle: 'Aujourd\'hui',
                      subtitleColor: const Color(0xFF3B82F6),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Ligne 2 : Commission + En attente
          Row(
            children: [
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _getCommissionStream(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const _StatCard(
                        icon: Icons.wallet,
                        iconBg: Color(0xFFEDE9FE),
                        iconColor: Color(0xFF8B5CF6),
                        title: 'Commission',
                        value: '...',
                        subtitle: 'Chargement...',
                        subtitleColor: Color(0xFF8B5CF6),
                      );
                    }

                    final commissions = _calculateCommissions(snap.data?.docs ?? []);
                    final totalCA = 10300000.0; // TODO: calculer depuis CA mensuel
                    final tauxCommission = totalCA > 0 ? (commissions / totalCA * 100) : 0.0;

                    return _StatCard(
                      icon: Icons.wallet,
                      iconBg: const Color(0xFFEDE9FE),
                      iconColor: const Color(0xFF8B5CF6),
                      title: 'Commission',
                      value: _formatAmount(commissions),
                      subtitle: '${tauxCommission.toStringAsFixed(0)}% du CA',
                      subtitleColor: const Color(0xFF8B5CF6),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _getTransactionsEnAttenteStream(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const _StatCard(
                        icon: Icons.pending_actions,
                        iconBg: Color(0xFFFEF3C7),
                        iconColor: Color(0xFFF59E0B),
                        title: 'En attente',
                        value: '...',
                        subtitle: 'Chargement...',
                        subtitleColor: Color(0xFFF59E0B),
                      );
                    }

                    final docs = snap.data?.docs ?? [];
                    final nbTransactions = docs.length;
                    final montantTotal = _calculateTotal(docs);

                    return _StatCard(
                      icon: Icons.pending_actions,
                      iconBg: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFF59E0B),
                      title: 'En attente',
                      value: _formatAmount(montantTotal),
                      subtitle: '$nbTransactions transaction${nbTransactions > 1 ? 's' : ''}',
                      subtitleColor: const Color(0xFFF59E0B),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Stream CA Mensuel : transactions de recharge du mois en cours
  Stream<QuerySnapshot> _getCAMensuelStream() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return FirebaseFirestore.instance
        .collection('transactions')
        .where('type', isEqualTo: 'recharge')
        .where('statut', isEqualTo: 'success')
        .where('createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
        .snapshots();
  }

  /// Stream CA Journalier : transactions de recharge d'aujourd'hui
  Stream<QuerySnapshot> _getCAJournalierStream() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return FirebaseFirestore.instance
        .collection('transactions')
        .where('type', isEqualTo: 'recharge')
        .where('statut', isEqualTo: 'success')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .snapshots();
  }

  /// Stream Commissions : depuis missions validées du mois
  Stream<QuerySnapshot> _getCommissionStream() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    return FirebaseFirestore.instance
        .collection('missions')
        .where('statut', whereIn: ['en_cours', 'terminée'])
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .snapshots();
  }

  /// Stream Transactions en attente (recharges pending)
  Stream<QuerySnapshot> _getTransactionsEnAttenteStream() {
    return FirebaseFirestore.instance
        .collection('transactions')
        .where('type', isEqualTo: 'recharge')
        .where('statut', isEqualTo: 'pending')
        .snapshots();
  }

  /// Calcule le CA total depuis une liste de docs
  double _calculateCA(List<QueryDocumentSnapshot> docs) {
    double total = 0;
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      total += (data['montant'] ?? 0).toDouble();
    }
    return total;
  }

  /// Calcule les commissions depuis missions (20% par défaut)
  double _calculateCommissions(List<QueryDocumentSnapshot> docs) {
    double total = 0;
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final montantTotal = (data['montantTotal'] ?? 0).toDouble();
      // Commission = 20% du montant total (ajuster selon votre logique)
      total += montantTotal * 0.10;
    }
    return total;
  }

  /// Calcule le montant total depuis transactions
  double _calculateTotal(List<QueryDocumentSnapshot> docs) {
    double total = 0;
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      total += (data['montant'] ?? 0).toDouble();
    }
    return total;
  }

  /// Formate un montant en K/M
  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

// ==================== CARTE STATISTIQUE ====================
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;
  final Color subtitleColor;

  const _StatCard({
    Key? key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.subtitleColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icône
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 12),

          // Titre
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),

          // Valeur
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Text(
                  'FCFA',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Sous-titre
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: subtitleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== ONGLET PAIEMENTS ====================
class _PaiementsTab extends StatelessWidget {
  const _PaiementsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .where('type', isEqualTo: 'recharge')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Erreur: ${snap.error}'));
        }

        final docs = snap.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'Aucun paiement',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return _PaymentCard(data: data, docId: docs[index].id);
          },
        );
      },
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const _PaymentCard({Key? key, required this.data, required this.docId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final montant = (data['montant'] ?? 0).toDouble();
    final statut = data['statut'] ?? 'pending';
    final familleId = data['familleId'] ?? '';
    final createdAt = data['createdAt'] as Timestamp?;

    Color statutColor;
    IconData statutIcon;
    switch (statut) {
      case 'success':
        statutColor = const Color(0xFF10B981);
        statutIcon = Icons.check_circle;
        break;
      case 'pending':
        statutColor = const Color(0xFFF59E0B);
        statutIcon = Icons.pending;
        break;
      default:
        statutColor = const Color(0xFFEF4444);
        statutIcon = Icons.cancel;
    }

    String dateStr = 'Date inconnue';
    if (createdAt != null) {
      final dt = createdAt.toDate();
      dateStr =
          '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('familles').doc(familleId).get(),
      builder: (context, famSnap) {
        final nomFamille = famSnap.data?.data() != null
            ? (famSnap.data!.data() as Map<String, dynamic>)['nomFamille'] ?? 'Famille'
            : 'Famille';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(statutIcon, color: statutColor, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${montant.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(nomFamille,
                        style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    Text(dateStr,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==================== ONGLET VIREMENTS ====================
class _VirementsTab extends StatelessWidget {
  const _VirementsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('paiements')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Erreur: ${snap.error}'));
        }

        final docs = snap.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'Aucun virement',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return _VirementCard(data: data, docId: docs[index].id);
          },
        );
      },
    );
  }
}

class _VirementCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const _VirementCard({Key? key, required this.data, required this.docId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final montant = (data['montant'] ?? 0).toDouble();
    final statut = data['statut'] ?? 'pending';
    final professeurId = data['professeurId'] ?? data['profId'] ?? '';
    final createdAt = data['createdAt'] as Timestamp?;

    Color statutColor;
    IconData statutIcon;
    switch (statut) {
      case 'completed':
      case 'success':
      case 'paid':
        statutColor = const Color(0xFF10B981);
        statutIcon = Icons.check_circle;
        break;
      case 'pending':
        statutColor = const Color(0xFFF59E0B);
        statutIcon = Icons.pending;
        break;
      default:
        statutColor = const Color(0xFFEF4444);
        statutIcon = Icons.cancel;
    }

    String dateStr = 'Date inconnue';
    if (createdAt != null) {
      final dt = createdAt.toDate();
      dateStr =
          '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(professeurId)
          .get(),
      builder: (context, profSnap) {
        final nomProf = profSnap.data?.data() != null
            ? '${(profSnap.data!.data() as Map<String, dynamic>)['prenom'] ?? ''} ${(profSnap.data!.data() as Map<String, dynamic>)['nom'] ?? ''}'
                .trim()
            : 'Professeur';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(statutIcon, color: statutColor, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${montant.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(nomProf,
                        style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    Text(dateStr,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}