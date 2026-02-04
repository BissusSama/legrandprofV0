import 'package:flutter/material.dart';
import 'transaction_detail_screen.dart';
// Import de l'interface de recharge existante
// TODO: Décommenter et ajuster selon ton fichier existant
// import 'recharge_screen.dart';

// ============================================================================
// ÉCRAN PAIEMENTS (Design identique à l'image 1)
// ============================================================================
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cartes enfants avec heures restantes
              Row(
                children: [
                  Expanded(
                    child: _buildChildCard(
                      context,
                      'Chloé',
                      '4ème - Français',
                      '2 Heures',
                      true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildChildCard(
                      context,
                      'Anaë',
                      '3ème',
                      '12,5 Heures',
                      false,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Titre historique
              const Text(
                'Historique des paiements',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 16),

              // Liste des transactions
              _buildTransactionItem(
                context,
                'Herman',
                'Terminale C - Mathématiques',
                '2000 FCFA - 2hrs',
                '3 octobre 2025',
              ),
              _buildTransactionItem(
                context,
                'Junior',
                '3ème - Anglais',
                '24000 FCFA - 12hrs',
                '30 septembre 2025',
              ),
              _buildTransactionItem(
                context,
                'Anaë',
                '3ème - Mathématiques',
                '24000 FCFA - 12hrs',
                '26 septembre 2025',
              ),
              _buildTransactionItem(
                context,
                'Chloé',
                '4ème - Français',
                '24000 FCFA - 12hrs',
                '30 septembre 2025',
              ),
              _buildTransactionItem(
                context,
                'Chloé',
                '4ème - Français',
                '24000 FCFA - 12hrs',
                '30 septembre 2025',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChildCard(
    BuildContext context,
    String name,
    String info,
    String hours,
    bool isLowHours,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nom et info
          Text(
            '$name, $info',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 8),

          // Heures restantes
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isLowHours ? const Color(0xFFFFE5E5) : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Heures restantes',
                  style: TextStyle(
                    fontSize: 10,
                    color: isLowHours ? const Color(0xFFD32F2F) : Colors.grey[600],
                  ),
                ),
                Text(
                  hours,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isLowHours ? const Color(0xFFD32F2F) : Colors.black,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Bouton Recharger
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // ✅ Redirection directe vers l'interface de recharge
                Navigator.pushNamed(
                  context,
                  '/recharge',
                  arguments: {
                    'childName': name,
                    'childInfo': info,
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B4D8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Recharger',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context,
    String name,
    String info,
    String amount,
    String date,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionDetailScreen(
              name: name,
              info: info,
              amount: amount,
              date: date,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        info,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}