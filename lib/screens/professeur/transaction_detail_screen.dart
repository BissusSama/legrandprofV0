import 'package:flutter/material.dart';
import 'ma_paie_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetailScreen({Key? key, required this.transaction}) : super(key: key);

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
          'Détails transaction',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Statut', transaction.statut == TransactionStatut.succes ? 'Succès' : 'En cours',
                isStatus: true),
            const SizedBox(height: 20),
            _buildInfoRow('Type', transaction.type),
            const SizedBox(height: 20),
            _buildInfoRow('Montant', '${transaction.montant.toStringAsFixed(0)} FCFA',
                isBold: true),
            const SizedBox(height: 20),
            _buildInfoRow('Destinataire', transaction.destinataire),
            const SizedBox(height: 20),
            _buildInfoRow('N° Téléphone bénéficiaire', transaction.telephone),
            const SizedBox(height: 20),
            _buildInfoRow('Date',
                '${transaction.date.day}/${transaction.date.month}/${transaction.date.year} à ${transaction.date.hour}:${transaction.date.minute.toString().padLeft(2, '0')}:${transaction.date.second.toString().padLeft(2, '0')}'),
            const SizedBox(height: 20),
            _buildInfoRow('N° référence', transaction.id),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {bool isStatus = false, bool isBold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        if (isStatus)
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          )
        else
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
      ],
    );
  }
}