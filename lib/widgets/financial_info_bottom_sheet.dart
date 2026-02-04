// 📍 Emplacement : lib/widgets/financial_info_bottom_sheet.dart
// Bottom sheet pour afficher les informations explicatives des indicateurs financiers

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class FinancialInfoBottomSheet extends StatelessWidget {
  final String titre;

  const FinancialInfoBottomSheet({
    Key? key,
    required this.titre,
  }) : super(key: key);

  static Future<void> show(BuildContext context, String titre) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FinancialInfoBottomSheet(titre: titre),
    );
  }

  Map<String, Map<String, String>> get _infoData => {
    'Total versements': {
      'definition': '"Total versements" représente le total en FCFA d\'heures d\'achats (factures) effectuées durant la période sélectionnée. Ceci comprend à la fois les heures déjà consommées (cours effectués) et même celle qui ne le sont pas encore.',
      'cmh': 'Le CMH (Coût Moyen Horaire) est le rapport entre le total des versements et le nombre d\'heures achetées durant la période donnée.',
    },
    'Versements consommés': {
      'definition': '"Versements consommés" représente le total en FCFA d\'achats d\'heures (factures) qui ont été consommées (cours validés) durant la période sélectionnée.',
      'cmh': 'Le CMH (Coût Moyen Horaire) est le rapport entre les versements consommés et le nombre d\'heures consommées durant la période donnée.',
    },
    'Total dû': {
      'definition': '"Total dû" représente le total en FCFA de la valeur des heures travaillées (cours validés) qui ont été effectuées durant la période sélectionnée. Ceci comprend à la fois les heures déjà payées et celles pas encore payées.',
      'cmh': 'Le CMH (Coût Moyen Horaire) est le rapport entre le total dû et le nombre d\'heures travaillées durant la période donnée.',
    },
    'Total virements': {
      'definition': '"Total virement" représente le total en FCFA des virements constituants la paie des professeurs effectuées durant la période sélectionnée.',
      'mmv': 'Le MMV (Montant Moyen par Virement) est le rapport entre le total de virements et le nombre de virements durant la période donnée.',
    },
    'Marge brute': {
      'definition': '"Marge brute" en FCFA représente la différence entre les versements consommés et le total dû durant la période sélectionnée.',
      'mmh': 'La MMH (Marge Moyenne Horaire) est le rapport entre la Marge brute et le nombre d\'heures consommées durant la période donnée.',
      'tm': 'Le TM (Taux de Marge) est le rapport entre la Marge brute et les versements consommés durant la période donnée.',
    },
  };

  @override
  Widget build(BuildContext context) {
    final info = _infoData[titre];
    
    if (info == null) {
      return Container();
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          
          // Title avec icône
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B46C1).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: Color(0xFF6B46C1),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    titre,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Définition
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    info['definition']!,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // CMH / MMV / MMH / TM
                if (info.containsKey('cmh'))
                  _buildInfoCard(
                    'CMH',
                    info['cmh']!,
                    const Color(0xFF38B7FF),
                  ),
                
                if (info.containsKey('mmv'))
                  _buildInfoCard(
                    'MMV',
                    info['mmv']!,
                    const Color(0xFF38B7FF),
                  ),
                
                if (info.containsKey('mmh'))
                  _buildInfoCard(
                    'MMH',
                    info['mmh']!,
                    const Color(0xFF10B981),
                  ),
                
                if (info.containsKey('tm'))
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _buildInfoCard(
                      'TM',
                      info['tm']!,
                      const Color(0xFF10B981),
                    ),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Bouton Fermer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Fermer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
