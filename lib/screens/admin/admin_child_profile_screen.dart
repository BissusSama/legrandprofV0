// 📍 Emplacement : lib/screens/admin/admin_child_profile_screen.dart

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/admin_mock_data.dart';
import 'admin_course_detail_screen.dart';

class AdminChildProfileScreen extends StatelessWidget {
  final Map<String, dynamic> child;
  final Map<String, dynamic> family;

  const AdminChildProfileScreen({
    Key? key,
    required this.child,
    required this.family,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final courses = AdminMockData.courses[child['id']] ?? [];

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
          child['name'],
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
                        // Famille
                        Text(
                          'Famille : ${family['name']}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Photo élève avec superposition du badge niveau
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
                              child: const Center(
                                child: Icon(
                                  Icons.person,
                                  size: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            // Badge niveau superposé
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF60A5FA),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                child['grade'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Statut ou info supplémentaire
                        if (child['status'] != null)
                          Text(
                            child['status'],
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

                // Bouton Nouvelle demande (superposé)
                _buildNewRequestButton(),
              ],
            ),

            // Section Cours (hors du container blanc)
            Container(
              margin: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      'Cours',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  _buildCoursesList(context, courses),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewRequestButton() {
    return Container(
      margin: const EdgeInsets.only(left: 50, right: 50),
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Créer nouvelle demande
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B4CE6),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 5,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Nouvelle demande',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoursesList(BuildContext context, List<Map<String, dynamic>> courses) {
    if (courses.isEmpty) {
      return _buildEmptyList();
    }

    return Column(
      children: courses.map((course) => _buildCourseCard(context, course)).toList(),
    );
  }

  Widget _buildEmptyList() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun cours en cours',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cet enfant n\'a pas encore de cours actif',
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

  Widget _buildCourseCard(BuildContext context, Map<String, dynamic> course) {
    final isLowCredit = course['credit'] == '2 hrs';
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AdminCourseDetailScreen(
              course: course,
              child: child,
              family: family,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête : Nom élève + statut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nom et niveau
                Expanded(
                  child: RichText(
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
                          text: ', ${child['grade']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Badge statut
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF38B7FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      course['status'],
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF38B7FF),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
           
            
            // Matière en violet
            Text(
              course['subject'],
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4CE6),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Ligne avec flèche cyan à gauche
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Flèche cyan
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  child: const Icon(
                    Icons.subdirectory_arrow_right,
                    color: Color(0xFF38B7FF),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 4),
                
                // Encadré professeur
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F4FD),
                      border: Border.all(
                        color: const Color(0xFF38B7FF),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        // Photo professeur
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.person,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Nom professeur
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Prof.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF38B7FF),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                course['teacherName'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Badge crédit
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isLowCredit ? const Color(0xFFDE2525) : const Color(0xFF38B7FF),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Crédit',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        course['credit'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}