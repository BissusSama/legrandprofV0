import 'package:flutter/material.dart';
import 'package:legrandprof/services/famille_service.dart';
import 'package:legrandprof/services/profile_photo_service.dart';
import 'package:legrandprof/services/famille_service_extended.dart';
import 'package:legrandprof/utils/snackbar_helper.dart';
import 'edit_profile_field_screen.dart';
import 'change_password_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ParentProfileDetailScreen extends StatefulWidget {
  final Famille? famille;

  const ParentProfileDetailScreen({
    Key? key,
    this.famille,
  }) : super(key: key);

  @override
  State<ParentProfileDetailScreen> createState() => _ParentProfileDetailScreenState();
}

class _ParentProfileDetailScreenState extends State<ParentProfileDetailScreen> {
  final _photoService = ProfilePhotoService();
  final _familleServiceExtended = FamilleServiceExtended();
  bool _isUploadingPhoto = false;

  @override
  Widget build(BuildContext context) {
    final familleService = FamilleService();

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
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: StreamBuilder<Famille?>(
        stream: widget.famille != null
            ? Stream.value(widget.famille)
            : familleService.getCurrentFamille(),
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
                  Text('Erreur: ${snapshot.error}', textAlign: TextAlign.center),
                ],
              ),
            );
          }

          final currentFamille = snapshot.data;

          if (currentFamille == null) {
            return const Center(child: Text('Profil non trouvé'));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Photo de profil
                _buildPhotoSection(currentFamille),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Informations personnelles
                      _buildProfileField(
                        context,
                        'Prénom',
                        currentFamille.prenomParent,
                        'text',
                        familleService,
                        (value) async {
                          await familleService.updateInfosPersonnelles(
                              prenomParent: value);
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildProfileField(
                        context,
                        'Nom',
                        currentFamille.nomParent,
                        'text',
                        familleService,
                        (value) async {
                          await familleService.updateInfosPersonnelles(
                              nomParent: value);
                        },
                      ),
                      const SizedBox(height: 16),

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

                      _buildProfileField(
                        context,
                        'Téléphone',
                        currentFamille.telephone,
                        'phone',
                        familleService,
                        (value) async {
                          await familleService.updateInfosPersonnelles(
                              telephone: value);
                        },
                      ),
                      const SizedBox(height: 16),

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

                      _buildProfileField(
                        context,
                        'Adresse mail',
                        currentFamille.email,
                        'email',
                        familleService,
                        null,
                        isEditable: false,
                      ),

                      const SizedBox(height: 32),

                      // Co-parents
                      _buildCoParentsSection(),

                      const SizedBox(height: 24),

                      // Modifier mot de passe
                      Center(
                        child: TextButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ChangePasswordScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Modifier mot de passe',
                            style: TextStyle(
                              color: Color(0xFF7C3AED),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ============================================================================
  // PHOTO DE PROFIL
  // ============================================================================

  Widget _buildPhotoSection(Famille famille) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: const BoxDecoration(
        color: Color(0xFF7C3AED),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              // Photo
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                backgroundImage: famille.photoUrl != null && famille.photoUrl!.isNotEmpty
                    ? NetworkImage(famille.photoUrl!)
                    : null,
                child: famille.photoUrl == null || famille.photoUrl!.isEmpty
                    ? Text(
                        famille.prenomParent[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 48,
                          color: Color(0xFF7C3AED),
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              // Bouton modifier
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _showPhotoOptions,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: _isUploadingPhoto
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.camera_alt,
                            size: 20,
                            color: Color(0xFF7C3AED),
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${famille.prenomParent} ${famille.nomParent}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Famille ${famille.nomFamille}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir depuis la galerie'),
              onTap: () {
                Navigator.pop(context);
                _uploadPhoto(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(context);
                _uploadPhoto(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Supprimer la photo',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deletePhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadPhoto({required bool fromCamera}) async {
    setState(() => _isUploadingPhoto = true);

    try {
      final image = fromCamera
          ? await _photoService.pickImageFromCamera()
          : await _photoService.pickImageFromGallery();

      if (image != null) {
        await _photoService.uploadParentPhoto(image);
        if (mounted) {
          SnackBarHelper.showSuccess(context, message: 'Photo mise à jour');
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, message: 'Erreur: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  Future<void> _deletePhoto() async {
    setState(() => _isUploadingPhoto = true);

    try {
      await _photoService.deleteParentPhoto();
      if (mounted) {
        SnackBarHelper.showSuccess(context, message: 'Photo supprimée');
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, message: 'Erreur: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  // ============================================================================
  // CO-PARENTS
  // ============================================================================

  Widget _buildCoParentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Co-parents',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: _addCoParent,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF7C3AED)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _familleServiceExtended.getCoParents(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final coParents = snapshot.data!;

            if (coParents.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.people_outline, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Aucun co-parent ajouté',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: coParents.map((coParent) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: coParent['photoUrl'] != null
                            ? NetworkImage(coParent['photoUrl'])
                            : null,
                        child: coParent['photoUrl'] == null
                            ? Text((coParent['prenom']?[0] ?? 'C').toUpperCase())
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${coParent['prenom']} ${coParent['nom']}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              coParent['email'] ?? '',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () => _removeCoParent(coParent['id']),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  void _addCoParent() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un co-parent'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Entrez l\'email du co-parent :'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = controller.text.trim();
              if (email.isNotEmpty) {
                try {
                  await _familleServiceExtended.addCoParent(email);
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {});
                    SnackBarHelper.showSuccess(context, message: 'Co-parent ajouté');
                  }
                } catch (e) {
                  if (mounted) {
                    SnackBarHelper.showError(context, message: 'Erreur: $e');
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED)),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _removeCoParent(String coParentId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirer ce co-parent ?'),
        content: const Text('Cette personne n\'aura plus accès à votre famille.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _familleServiceExtended.removeCoParent(coParentId);
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {});
                  SnackBarHelper.showSuccess(context, message: 'Co-parent retiré');
                }
              } catch (e) {
                if (mounted) {
                  SnackBarHelper.showError(context, message: 'Erreur: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // DÉCONNEXION
  // ============================================================================

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // CHAMPS PROFIL
  // ============================================================================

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

                  Navigator.pop(context);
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
              Icon(Icons.edit_outlined, size: 20, color: Colors.grey[400])
            else
              Icon(Icons.lock_outline, size: 20, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }
}