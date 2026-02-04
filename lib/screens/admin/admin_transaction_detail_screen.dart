// 📍 Emplacement : lib/screens/admin/admin_transaction_detail_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

enum TransactionType { entree, sortie }

class TransactionDetail {
  final String id;
  final TransactionType type;
  final String nom;
  final String ville;
  final double montant;
  final DateTime date;
  final String statut;
  final String? telephone;
  final String? modePayment;
  final String? referenceTransaction;
  final String? referenceMission;
  final String? description;

  TransactionDetail({
    required this.id,
    required this.type,
    required this.nom,
    required this.ville,
    required this.montant,
    required this.date,
    this.statut = 'Succès',
    this.telephone,
    this.modePayment,
    this.referenceTransaction,
    this.referenceMission,
    this.description,
  });
}

class AdminTransactionDetailScreen extends StatelessWidget {
  final String transactionId;

  const AdminTransactionDetailScreen({
    Key? key,
    required this.transactionId,
  }) : super(key: key);

  // Mock data pour les détails des transactions
  static final Map<String, TransactionDetail> _transactionDetails = {
    'TRX001': TransactionDetail(
      id: 'TRX001',
      type: TransactionType.entree,
      nom: 'Famille TEDONFACK',
      ville: 'Yaoundé',
      montant: 10300,
      date: DateTime(2025, 10, 3, 12, 32, 43),
      statut: 'Succès',
      telephone: '+237 677 21 38 49',
      modePayment: 'Orange Money',
      referenceTransaction: '42942D94RF',
      referenceMission: '343921EU2',
      description: 'Achat de 10 heures de cours',
    ),
    'TRX002': TransactionDetail(
      id: 'TRX002',
      type: TransactionType.entree,
      nom: 'Famille FOUDA',
      ville: 'Douala',
      montant: 32800,
      date: DateTime(2025, 10, 2, 20, 17, 15),
      statut: 'Succès',
      telephone: '+237 699 45 67 89',
      modePayment: 'MTN Mobile Money',
      referenceTransaction: 'MTN8392KL',
      referenceMission: '445821EU5',
      description: 'Achat de 30 heures de cours',
    ),
    'TRX003': TransactionDetail(
      id: 'TRX003',
      type: TransactionType.entree,
      nom: 'Famille KOUODJIP',
      ville: 'Yaoundé',
      montant: 21300,
      date: DateTime(2025, 10, 1, 10, 44, 22),
      statut: 'Succès',
      telephone: '+237 655 12 34 56',
      modePayment: 'Orange Money',
      referenceTransaction: 'OM7483JK',
      referenceMission: '556732EU8',
      description: 'Achat de 20 heures de cours',
    ),
    'TRX004': TransactionDetail(
      id: 'TRX004',
      type: TransactionType.entree,
      nom: 'Famille MBIDA',
      ville: 'Bafoussam',
      montant: 18000,
      date: DateTime(2025, 9, 30, 15, 20, 10),
      statut: 'Succès',
      telephone: '+237 670 98 76 54',
      modePayment: 'Virement bancaire',
      referenceTransaction: 'VB9283HD',
      referenceMission: '667843EU9',
      description: 'Achat de 15 heures de cours',
    ),
    'TRX005': TransactionDetail(
      id: 'TRX005',
      type: TransactionType.entree,
      nom: 'Famille NOUMENI',
      ville: 'Yaoundé',
      montant: 25000,
      date: DateTime(2025, 9, 29, 9, 15, 30),
      statut: 'Succès',
      telephone: '+237 677 55 44 33',
      modePayment: 'Orange Money',
      referenceTransaction: 'OM5647PL',
      referenceMission: '778954EU1',
      description: 'Achat de 25 heures de cours',
    ),
    'TRX006': TransactionDetail(
      id: 'TRX006',
      type: TransactionType.sortie,
      nom: 'Daniel TOUKEA DJOU',
      ville: 'Yaoundé',
      montant: 42800,
      date: DateTime(2025, 10, 3, 14, 0, 0),
      statut: 'Succès',
      telephone: '+237 690 12 34 56',
      modePayment: 'Orange Money',
      referenceTransaction: 'OM9384KL',
      referenceMission: '889065PR2',
      description: 'Virement pour 40 heures validées',
    ),
    'TRX007': TransactionDetail(
      id: 'TRX007',
      type: TransactionType.sortie,
      nom: 'Carmen KANMEGNE',
      ville: 'Douala',
      montant: 38900,
      date: DateTime(2025, 10, 2, 11, 30, 45),
      statut: 'Succès',
      telephone: '+237 677 88 99 00',
      modePayment: 'MTN Mobile Money',
      referenceTransaction: 'MTN7392JK',
      referenceMission: '990176PR3',
      description: 'Virement pour 35 heures validées',
    ),
    'TRX008': TransactionDetail(
      id: 'TRX008',
      type: TransactionType.sortie,
      nom: 'Elysée DJIELE',
      ville: 'Yaoundé',
      montant: 28600,
      date: DateTime(2025, 10, 1, 16, 45, 20),
      statut: 'Succès',
      telephone: '+237 655 77 66 55',
      modePayment: 'Orange Money',
      referenceTransaction: 'OM6483PL',
      referenceMission: '101287PR4',
      description: 'Virement pour 28 heures validées',
    ),
    'TRX009': TransactionDetail(
      id: 'TRX009',
      type: TransactionType.sortie,
      nom: 'Marie FOTSO',
      ville: 'Bafoussam',
      montant: 35000,
      date: DateTime(2025, 9, 30, 10, 0, 0),
      statut: 'Succès',
      telephone: '+237 699 44 33 22',
      modePayment: 'Virement bancaire',
      referenceTransaction: 'VB8273HD',
      referenceMission: '212398PR5',
      description: 'Virement pour 32 heures validées',
    ),
    'TRX010': TransactionDetail(
      id: 'TRX010',
      type: TransactionType.sortie,
      nom: 'Jean KAMGA',
      ville: 'Yaoundé',
      montant: 29500,
      date: DateTime(2025, 9, 29, 13, 20, 15),
      statut: 'Succès',
      telephone: '+237 670 11 22 33',
      modePayment: 'Orange Money',
      referenceTransaction: 'OM5392KL',
      referenceMission: '323409PR6',
      description: 'Virement pour 30 heures validées',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final transaction = _transactionDetails[transactionId];

    if (transaction == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              const Expanded(
                child: Center(
                  child: Text(
                    'Transaction introuvable',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isEntree = transaction.type == TransactionType.entree;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            
            // Contenu
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Carte de statut avec icône
                    Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isEntree 
                            ? const Color(0xFF10B981).withOpacity(0.1)
                            : const Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isEntree 
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isEntree ? Icons.arrow_downward : Icons.arrow_upward,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isEntree ? 'Entrée' : 'Sortie',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isEntree 
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${transaction.montant.toStringAsFixed(0)} FCFA',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Détails de la transaction
                    _buildDetailField('Statut', transaction.statut, isSuccess: true),
                    _buildDetailField(
                      'Type',
                      isEntree ? 'Paiement famille' : 'Virement professeur',
                    ),
                    _buildDetailField(
                      isEntree ? 'Famille' : 'Professeur',
                      transaction.nom,
                    ),
                    _buildDetailField('Ville', transaction.ville),
                    if (transaction.description != null)
                      _buildDetailField('Description', transaction.description!),
                    if (transaction.modePayment != null)
                      _buildDetailField('Mode de paiement', transaction.modePayment!),
                    if (transaction.telephone != null)
                      _buildDetailField(
                        isEntree ? 'N° Téléphone émetteur' : 'N° Téléphone bénéficiaire',
                        transaction.telephone!,
                      ),
                    if (transaction.referenceMission != null)
                      _buildDetailField('Référence Mission', transaction.referenceMission!),
                    _buildDetailField(
                      'Date',
                      '${transaction.date.day}/${transaction.date.month}/${transaction.date.year} à ${transaction.date.hour.toString().padLeft(2, '0')}:${transaction.date.minute.toString().padLeft(2, '0')}:${transaction.date.second.toString().padLeft(2, '0')}',
                    ),
                    if (transaction.referenceTransaction != null)
                      _buildDetailField('N° référence', transaction.referenceTransaction!),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.greyLight, width: 1),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppColors.textDark,
                size: 20,
              ),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Détails transaction',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 40), // Pour équilibrer le layout
        ],
      ),
    );
  }

  Widget _buildDetailField(String label, String value, {bool isSuccess = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.greyLight, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textLight,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isSuccess ? const Color(0xFF10B981) : AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}