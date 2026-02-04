// 📍 Emplacement : lib/screens/admin/admin_family_profile_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'admin_child_profile_screen.dart';

class AdminFamilyProfileScreen extends StatelessWidget {
  final Map<String, dynamic> family;

  const AdminFamilyProfileScreen({
    Key? key,
    required this.family,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final children = family['children'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          family['name'],
          style: const TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Stack pour le container blanc et le bouton superposé
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Container blanc pour les éléments principaux
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 25),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Parent
                        Text(
                          'Parent : ${family['parentName']}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Photo parent avec superposition du badge ville
                        Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: const Icon(Icons.person, size: 60, color: Colors.grey),
                            ),
                            // Badge ville superposé
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF60A5FA),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                family['city'] ?? 'Ville',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Téléphone
                        Text(
                          family['phone'] ?? '+237 XXX XXX XXX',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF6B46C1),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 30), // Espace pour le bouton
                      ],
                    ),
                  ),
                ),

                // Bouton Profil complet (superposé)
                _buildProfileButton(),
              ],
            ),

            // Section Enfants (hors du container blanc)
            Container(
              margin: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      'Enfants',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  if (children.isEmpty)
                    _buildEmptyList()
                  else
                    ...children.map((child) => _buildChildCard(context, child)).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileButton() {
    return Container(
      margin: const EdgeInsets.only(left: 50, right: 50),
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Ouvrir le profil complet
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B4CE6),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 5,
        ),
        child: const Text(
          'Profil complet',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyList() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.family_restroom,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun enfant enregistré',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cette famille n\'a pas encore enregistré d\'enfant',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildCard(BuildContext context, Map<String, dynamic> child) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminChildProfileScreen(
              child: child,
              family: family,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar de l'enfant - Carré avec border radius
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Icon(
                  Icons.person,
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // Informations de l'enfant
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom et classe
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: child['name'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: ', ${child['grade'] ?? child['status']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (child['missions'] != null)
                    Text(
                      '${child['missions']} mission${child['missions'] > 1 ? 's' : ''} active${child['missions'] > 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            
            // Flèche
            Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}