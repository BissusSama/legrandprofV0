import 'package:flutter/material.dart';
import '../../services/famille_service.dart';
import '../../utils/snackbar_helper.dart';
import 'edit_profile_field_screen.dart';
import 'change_password_screen.dart';

class ParentProfileDetailScreen extends StatelessWidget {
  final Famille? famille;

  const ParentProfileDetailScreen({
    Key? key,
    this.famille,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FamilleService familleService = FamilleService();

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
          'Mon profil',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<Famille?>(
        stream: famille != null ? Stream.value(famille) : familleService.getCurrentFamille(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7C3AED)),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final currentFamille = snapshot.data;

          if (currentFamille == null) {
            return const Center(
              child: Text('Profil non trouvé'),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // Prénom
                  _buildProfileField(
                    context,
                    'Prénom',
                    currentFamille.prenomParent,
                    'text',
                    familleService,
                    (value) async {
                      await familleService.updateInfosPersonnelles(prenomParent: value);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Nom
                  _buildProfileField(
                    context,
                    'Nom',
                    currentFamille.nomParent,
                    'text',
                    familleService,
                    (value) async {
                      await familleService.updateInfosPersonnelles(nomParent: value);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Nom de famille
                  _buildProfileField(
                    context,
                    'Nom de famille',
                    currentFamille.nomFamille,
                    'text',
                    familleService,
                    (value) async {
                      await familleService.updateNomFamille(value);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Téléphone
                  _buildProfileField(
                    context,
                    'Téléphone',
                    currentFamille.telephone,
                    'phone',
                    familleService,
                    (value) async {
                      await familleService.updateInfosPersonnelles(telephone: value);
                    },
                  ),

                  const SizedBox(height: 16),

                  // Quartier
                  _buildProfileField(
                    context,
                    'Quartier',
                    currentFamille.quartier,
                    'text',
                    familleService,
                    (value) async {
                      await familleService.updateAdresse(
                        quartier: value,
                        ville: currentFamille.ville,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Ville
                  _buildProfileField(
                    context,
                    'Ville',
                    currentFamille.ville,
                    'text',
                    familleService,
                    (value) async {
                      await familleService.updateAdresse(
                        quartier: currentFamille.quartier,
                        ville: value,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Adresse mail (non modifiable)
                  _buildProfileField(
                    context,
                    'Adresse mail',
                    currentFamille.email,
                    'email',
                    familleService,
                    null, // Non modifiable
                    isEditable: false,
                  ),

                  const SizedBox(height: 32),

                  // Modifier mot de passe
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ChangePasswordScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Modifier mot de passe',
                        style: TextStyle(
                          color: Color(0xFF7C3AED),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileField(
    BuildContext context,
    String label,
    String value,
    String fieldType,
    FamilleService familleService,
    Future<void> Function(String)? onSave, {
    bool isEditable = true,
  }) {
    return InkWell(
      onTap: !isEditable
          ? null
          : () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileFieldScreen(
                    fieldName: label,
                    currentValue: value,
                    fieldType: fieldType,
                  ),
                ),
              );

              if (result != null && result is String && onSave != null) {
                try {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );

                  await onSave(result);

                  Navigator.pop(context); // Fermer le dialog de chargement
                  SnackBarHelper.showSuccess(
                    context,
                    message: '$label mis à jour avec succès',
                  );
                } catch (e) {
                  Navigator.pop(context);
                  SnackBarHelper.showError(
                    context,
                    message: 'Erreur: $e',
                  );
                }
              }
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value.isEmpty ? 'Non renseigné' : value,
                    style: TextStyle(
                      fontSize: 15,
                      color: value.isEmpty ? Colors.grey : Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isEditable)
              Icon(
                Icons.edit_outlined,
                size: 20,
                color: Colors.grey[400],
              )
            else
              Icon(
                Icons.lock_outline,
                size: 20,
                color: Colors.grey[300],
              ),
          ],
        ),
      ),
    );
  }
}