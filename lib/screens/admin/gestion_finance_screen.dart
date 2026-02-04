import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';

class GestionFinanceScreen extends StatefulWidget {
  const GestionFinanceScreen({Key? key}) : super(key: key);

  @override
  State<GestionFinanceScreen> createState() => _GestionFinanceScreenState();
}

class _GestionFinanceScreenState extends State<GestionFinanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  final Map<String, dynamic> _stats = {
    'ca_mensuel': 10300000, // FCFA
    'ca_journalier': 847000,
    'paiements_en_attente': 2450000,
    'virements_a_faire': 1890000,
    'commission_mois': 1030000,
    'nb_paiements': 542,
    'nb_virements': 156,
  };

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Gestion financière',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.textPrimary),
            onPressed: _exportData,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Vue d\'ensemble'),
            Tab(text: 'Paiements'),
            Tab(text: 'Virements'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildPaiementsTab(),
          _buildVirementsTab(),
        ],
      ),
    );
  }

  // ==================== VUE D'ENSEMBLE ====================
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPIs principaux
          Row(
            children: [
              Expanded(
                child: _buildFinanceCard(
                  'CA Mensuel',
                  '${(_stats['ca_mensuel'] / 1000000).toStringAsFixed(1)}M',
                  'FCFA',
                  AppColors.success,
                  Icons.trending_up,
                  '+12% vs mois dernier',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFinanceCard(
                  'CA Journalier',
                  '${(_stats['ca_journalier'] / 1000).toStringAsFixed(0)}K',
                  'FCFA',
                  AppColors.info,
                  Icons.calendar_today,
                  'Aujourd\'hui',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildFinanceCard(
                  'Commission',
                  '${(_stats['commission_mois'] / 1000).toStringAsFixed(0)}K',
                  'FCFA',
                  AppColors.primary,
                  Icons.account_balance_wallet,
                  '10% du CA',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFinanceCard(
                  'En attente',
                  '${(_stats['paiements_en_attente'] / 1000).toStringAsFixed(0)}K',
                  'FCFA',
                  AppColors.warning,
                  Icons.pending,
                  '${_stats['nb_paiements']} transactions',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Graphique (placeholder)
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.bar_chart, size: 48, color: AppColors.border),
                  SizedBox(height: 8),
                  Text(
                    'Graphique des revenus',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Actions rapides
          const Text(
            'Actions rapides',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Valider virements',
                  Icons.check_circle_outline,
                  AppColors.success,
                  () => _handleValidateVirements(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Export Excel',
                  Icons.download,
                  AppColors.primary,
                  () => _exportData(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== PAIEMENTS ====================
  Widget _buildPaiementsTab() {
    final paiements = [
      {
        'id': 'PAY001',
        'famille': 'TEDONFACK',
        'montant': 20000,
        'date': '17/10/2025 14:32',
        'mode': 'Orange Money',
        'statut': 'success',
        'mission': 'Herman - Mathématiques',
      },
      {
        'id': 'PAY002',
        'famille': 'FOUDA',
        'montant': 32800,
        'date': '16/10/2025 10:15',
        'mode': 'MTN MoMo',
        'statut': 'success',
        'mission': 'Anaë - Français',
      },
      {
        'id': 'PAY003',
        'famille': 'KOUODJIP',
        'montant': 21300,
        'date': '15/10/2025 16:45',
        'mode': 'Orange Money',
        'statut': 'pending',
        'mission': 'Chloé - Physiques',
      },
      {
        'id': 'PAY004',
        'famille': 'MBIDA',
        'montant': 18000,
        'date': '14/10/2025 09:20',
        'mode': 'MTN MoMo',
        'statut': 'failed',
        'mission': 'Junior - Anglais',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: paiements.length,
      itemBuilder: (context, index) {
        return _buildPaiementCard(paiements[index]);
      },
    );
  }

  // ==================== VIREMENTS ====================
  Widget _buildVirementsTab() {
    final virements = [
      {
        'id': 'VIR001',
        'prof': 'Daniel TOUKEA',
        'montant': 42800,
        'date': '15/10/2025',
        'statut': 'pending',
        'heures': 24.5,
        'missions': 2,
      },
      {
        'id': 'VIR002',
        'prof': 'Carmen KANMEGNE',
        'montant': 38900,
        'date': '12/10/2025',
        'statut': 'success',
        'heures': 21.5,
        'missions': 3,
      },
      {
        'id': 'VIR003',
        'prof': 'Elysée DJIELE',
        'montant': 28600,
        'date': '10/10/2025',
        'statut': 'success',
        'heures': 15.0,
        'missions': 1,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: virements.length,
      itemBuilder: (context, index) {
        return _buildVirementCard(virements[index]);
      },
    );
  }

  // ==================== WIDGETS ====================
  
  Widget _buildFinanceCard(
    String label,
    String value,
    String unit,
    Color color,
    IconData icon,
    String subtitle,
  ) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildPaiementCard(Map<String, dynamic> paiement) {
    Color statutColor;
    String statutLabel;
    
    switch (paiement['statut']) {
      case 'success':
        statutColor = AppColors.success;
        statutLabel = 'Réussi';
        break;
      case 'pending':
        statutColor = AppColors.warning;
        statutLabel = 'En attente';
        break;
      case 'failed':
        statutColor = AppColors.error;
        statutLabel = 'Échoué';
        break;
      default:
        statutColor = AppColors.textSecondary;
        statutLabel = 'Inconnu';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                paiement['id'],
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
          const SizedBox(height: 12),
          Text(
            '${paiement['montant']} FCFA',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Famille ${paiement['famille']}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            paiement['mission'],
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.payment, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                paiement['mode'],
                style: const TextStyle(fontSize: 13),
              ),
              const Spacer(),
              Text(
                paiement['date'],
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVirementCard(Map<String, dynamic> virement) {
    Color statutColor = virement['statut'] == 'success' 
        ? AppColors.success 
        : AppColors.warning;
    String statutLabel = virement['statut'] == 'success' 
        ? 'Effectué' 
        : 'En attente';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                virement['id'],
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
          const SizedBox(height: 12),
          Text(
            '${virement['montant']} FCFA',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            virement['prof'],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatChip('${virement['heures']}h', Icons.access_time),
              const SizedBox(width: 8),
              _buildStatChip('${virement['missions']} missions', Icons.work_outline),
              const Spacer(),
              Text(
                virement['date'],
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
          if (virement['statut'] == 'pending') ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _validateVirement(virement),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                child: const Text('Valider le virement'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _handleValidateVirements() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Valider les virements'),
        content: const Text('Valider tous les virements en attente ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              SnackBarHelper.showSuccess(
                context,
                message: 'Virements validés avec succès',
              );
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void _validateVirement(Map<String, dynamic> virement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Valider le virement'),
        content: Text(
          'Valider le virement de ${virement['montant']} FCFA pour ${virement['prof']} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                virement['statut'] = 'success';
              });
              SnackBarHelper.showSuccess(
                context,
                message: 'Virement validé',
              );
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exporter les données'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Export Excel'),
              onTap: () {
                Navigator.pop(context);
                SnackBarHelper.showInfo(
                  context,
                  message: 'Export Excel en cours...',
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Export PDF'),
              onTap: () {
                Navigator.pop(context);
                SnackBarHelper.showInfo(
                  context,
                  message: 'Export PDF en cours...',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}