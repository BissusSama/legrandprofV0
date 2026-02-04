import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/assistance_bottom_sheet.dart';

class DemandeCoursScreen extends StatefulWidget {
  final int nombreMatieres;
  
  const DemandeCoursScreen({
    Key? key,
    this.nombreMatieres = 1,
  }) : super(key: key);

  @override
  State<DemandeCoursScreen> createState() => _DemandeCoursScreenState();
}

class _DemandeCoursScreenState extends State<DemandeCoursScreen> {
  bool _isCreatingAccount = false;
  
  final Map<String, bool> _disponibilites = {
    'Lundi': false,
    'Mardi': false,
    'Mercredi': true,
    'Jeudi': false,
    'Vendredi': true,
    'Samedi': true,
    'Dimanche': true,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Recherche',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          AssistanceIconButton(),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre principal
            const Text(
              'Le prof qu\'il vous faut est chez nous',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Il suffit de demander...',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Infos de la recherche
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Prénom de l\'élève', 'Herman'),
                  const Divider(height: 24),
                  _buildInfoRow('Nom de l\'élève', 'TEDONFACK'),
                  const Divider(height: 24),
                  _buildInfoRow('Date de début des cours souhaités', '13/11/2025'),
                  const Divider(height: 24),
                  _buildInfoRow('Classe', 'Terminale C'),
                  const Divider(height: 24),
                  _buildInfoRow('Matière', 'Mathématiques'),
                  const Divider(height: 24),
                  _buildInfoRow('Lieu', 'Biyem-assi Lac'),
                  const Divider(height: 24),
                  _buildInfoRow('Fréquence', '2 séances d\'1h30 par semaine'),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Disponibilités
            const Text(
              'Quels sont les disponibilités de Herman pour les cours ?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vous devez définir au moins ${widget.nombreMatieres} jour${widget.nombreMatieres > 1 ? 's' : ''} de disponibilité pour ${widget.nombreMatieres > 1 ? 'les' : 'la'} ${widget.nombreMatieres} matière${widget.nombreMatieres > 1 ? 's' : ''} choisie${widget.nombreMatieres > 1 ? 's' : ''}.',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Liste des jours
            ..._disponibilites.keys.map((jour) {
              return _buildDayCheckbox(jour, _disponibilites[jour]!);
            }).toList(),
            
            const SizedBox(height: 24),
            
            // Estimation budget
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondary, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'Prix estimé à :',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '24.000 FCFA/mois',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Soit 2000 FCFA/heure',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Ce prix est pour donner le prix mensuel que cela représente ou une estimation au cas ou le parent veut se décider.Ceci comprend les frais système et autres mis bout en paye et celles pas encore payées.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Bouton confirmer
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _handleConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Trouver le meilleur prof',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildDayCheckbox(String jour, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _disponibilites[jour] = !isSelected;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.secondary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.add_circle_outline,
                  color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  jour,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppColors.secondary : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.secondary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _handleConfirm() {
    // Vérifier qu'au moins n jours sont sélectionnés (n = nombre de matières)
    final joursSelectionnes = _disponibilites.values.where((v) => v).length;
    
    if (joursSelectionnes < widget.nombreMatieres) {
      SnackBarHelper.showError(
            context,
            message: 'Veuillez sélectionner au moins ${widget.nombreMatieres} jour${widget.nombreMatieres > 1 ? 's' : ''}',
          );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Une dernière chose et c\'est tout bon',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Créer un compte ou se connecter gratuitement',
              style: TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _createAccount();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Créer un compte'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigation vers login
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Se connecter'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createAccount() {
    setState(() {
      _isCreatingAccount = true;
    });
    
    // Simulation de création de compte
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isCreatingAccount = false;
        });
        
        // Navigation vers la page de confirmation avec bouton retour
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const DemandeConfirmationScreenSimple(),
          ),
        );
      }
    });
  }
}

// ============================================================================
// PAGE DE CONFIRMATION SIMPLE
// ============================================================================

class DemandeConfirmationScreenSimple extends StatelessWidget {
  const DemandeConfirmationScreenSimple({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icône de succès
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 80,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Titre
              const Text(
                'Demande prise en compte !',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Message
              const Text(
                'Votre demande a été bien reçue.\nNous la traiterons rapidement.',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),
              
              // Bouton retour à l'accueil
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    // Retour à la page d'accueil
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Retour à l\'accueil',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Bouton secondaire
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    SnackBarHelper.showInfo(
                      context,
                      message: 'Fonctionnalité à venir',
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(
                      color: AppColors.secondary,
                      width: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Voir mes demandes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
