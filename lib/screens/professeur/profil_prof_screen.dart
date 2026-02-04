import 'package:flutter/material.dart';
import 'modifier_profil_screen.dart';
import 'modifier_diplome_screen.dart';
import 'modifier_telephone_screen.dart';
import 'modifier_adresse_screen.dart';
import 'modifier_piece_identite_screen.dart';

class ProfilProfScreen extends StatelessWidget {
  const ProfilProfScreen({Key? key}) : super(key: key);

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
          'Mon profil',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.support_agent_outlined, color: Colors.black),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        children: [
          _fieldCard(
            context,
            label: 'Prénom',
            value: 'Daniel',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ModifierProfilScreen(
                    fieldKey: 'prenom',
                    label: 'Prénom',
                    initialValue: 'Daniel',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Nom',
            value: 'TOUKEA DJOU',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ModifierProfilScreen(
                    fieldKey: 'nom',
                    label: 'Nom',
                    initialValue: 'TOUKEA DJOU',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Matières enseignées',
            value: 'Voir détails',
            valueStyle: const TextStyle(
              color: Color(0xFF6B4CE6),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            onTap: () => Navigator.pushNamed(context, '/prof/matieres'),
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Diplômes / Niveau',
            value: 'Licence Physiques',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ModifierDiplomeScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Téléphone',
            value: '+237 677212541',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ModifierTelephoneScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Adresse',
            value: 'Biyem-assi, Yaoundé',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ModifierAdresseScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Pièce d\'identité',
            value: '12353214 - CE06 - 13/05/2022',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ModifierPieceIdentiteScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _fieldCard(
            context,
            label: 'Adresse mail',
            value: 'dtoukeadjou@gmail.com',
          ),
          const SizedBox(height: 18),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text(
                'Modifier mot de passe',
                style: TextStyle(
                  color: Color(0xFF6B4CE6),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldCard(
    BuildContext context, {
    required String label,
    required String value,
    TextStyle? valueStyle,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value,
                        overflow: TextOverflow.ellipsis,
                        style: valueStyle ?? const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Colors.grey.shade400,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}