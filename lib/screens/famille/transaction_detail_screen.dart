import 'package:flutter/material.dart';

// ============================================================================
// ÉCRAN DÉTAILS TRANSACTION (Design identique à l'image 2)
// ============================================================================
class TransactionDetailScreen extends StatelessWidget {
  final String name;
  final String info;
  final String amount;
  final String date;

  const TransactionDetailScreen({
    Key? key,
    required this.name,
    required this.info,
    required this.amount,
    required this.date,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Détails transaction',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic_outlined, color: Colors.black),
            onPressed: () {
              // Action support
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statut
            _buildDetailItem(
              'Statut',
              'Succès',
              valueColor: const Color(0xFF4CAF50),
              isBold: true,
            ),

            const SizedBox(height: 20),

            // Type
            _buildDetailItem(
              'Type',
              'Achat d\'heures',
              isBold: true,
            ),

            const SizedBox(height: 20),

            // Montant
            _buildDetailItem(
              'Montant',
              '10.300 FCFA',
              isBold: true,
            ),

            const SizedBox(height: 20),

            // Bénéficiaire
            _buildDetailItem(
              'Bénéficiaire',
              'Herman TEDONFACK',
              isBold: true,
            ),

            const SizedBox(height: 20),

            // Référence Mission
            _buildDetailItem(
              'Référence Mission',
              '343921EU2',
            ),

            const SizedBox(height: 20),

            // N° Téléphone émetteur
            _buildDetailItem(
              'N° Téléphone émetteur',
              '+237 677213849',
            ),

            const SizedBox(height: 20),

            // Date
            _buildDetailItem(
              'Date',
              '3/10/2025 à 12:32:43',
            ),

            const SizedBox(height: 20),

            // N° référence
            _buildDetailItem(
              'N° référence',
              '42942D94RF',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[500],
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            color: valueColor ?? Colors.black,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}