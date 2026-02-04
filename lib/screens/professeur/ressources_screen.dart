import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/snackbar_helper.dart';

class RessourcesScreen extends StatefulWidget {
  const RessourcesScreen({Key? key}) : super(key: key);

  @override
  State<RessourcesScreen> createState() => _RessourcesScreenState();
}

class _RessourcesScreenState extends State<RessourcesScreen> {
  bool _showBottomContainer = false;
  final PageController _pageController = PageController();
  int _currentVideoPage = 0;

  // Liste des vidéos utiles
  final List<Map<String, dynamic>> _videos = [
    {
      'title': 'Ce qui est requis pour enseigner',
      'duration': '12:45',
      'thumbnail': 'https://via.placeholder.com/300x180/6B46C1/FFFFFF?text=Video+1',
      'color': const Color(0xFF6B46C1),
    },
    {
      'title': '1er contact avec la famille: on en parle.',
      'duration': '15:30',
      'thumbnail': 'https://via.placeholder.com/300x180/38B7FF/FFFFFF?text=Video+2',
      'color': const Color(0xFF38B7FF),
    },
    {
      'title': 'Comment bien réussir son premier cours',
      'duration': '18:20',
      'thumbnail': 'https://via.placeholder.com/300x180/10B981/FFFFFF?text=Video+3',
      'color': const Color(0xFF10B981),
    },
    {
      'title': 'Comment déclarer ses heures de cours',
      'duration': '10:15',
      'thumbnail': 'https://via.placeholder.com/300x180/F59E0B/FFFFFF?text=Video+4',
      'color': const Color(0xFFF59E0B),
    },
    {
      'title': 'L\'importance de la communication',
      'duration': '10:15',
      'thumbnail': 'https://via.placeholder.com/300x180/F59E0B/FFFFFF?text=Video+4',
      'color': const Color(0xFFF59E0B),
    },
  ];

  @override
  void initState() {
    super.initState();
    // Démarrer l'animation après la construction
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _showBottomContainer = true;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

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
          'Ressources',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Contenu scrollable
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section Vidéos utiles
                  const Text(
                    'Vidéos utiles',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Carrousel de vidéos
                  SizedBox(
                    height: 220,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentVideoPage = index;
                        });
                      },
                      itemCount: _videos.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: _buildVideoCard(_videos[index]),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Indicateurs de page
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _videos.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _currentVideoPage == index ? 21 : 10,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentVideoPage == index
                              ? const Color(0xFF6B46C1)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Section Programmes scolaires
                  const Text(
                    'Programmes scolaires',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Cartes de programmes
                  _buildProgrammeCard(
                    'Mathématiques',
                    'Programme officiel du Ministère',
                    Icons.calculate,
                    const Color(0xFF6B46C1),
                    () => _downloadFile('programme_maths.pdf'),
                  ),
                  
                  _buildProgrammeCard(
                    'Physique-Chimie',
                    'Programme PCT complet',
                    Icons.science,
                    const Color(0xFF38B7FF),
                    () => _downloadFile('programme_pct.pdf'),
                  ),
                  
                  _buildProgrammeCard(
                    'Français',
                    'Programme de français',
                    Icons.menu_book,
                    const Color(0xFF10B981),
                    () => _downloadFile('programme_francais.pdf'),
                  ),

                  const SizedBox(height: 30),

                  // Section Outils pédagogiques
                  const Text(
                    'Outils pédagogiques',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Cartes d'outils
                  _buildOutilCard(
                    'Planification de séance',
                    'Créez des plans de cours structurés',
                    Icons.calendar_today,
                    const Color(0xFFF59E0B),
                    () => _openPlanningTool(),
                  ),
                  
                  _buildOutilCard(
                    'Exercices interactifs',
                    'Banque d\'exercices par matière',
                    Icons.quiz,
                    const Color(0xFFEF4444),
                    () => _openExercicesTool(),
                  ),
                  
                  _buildOutilCard(
                    'Suivi des élèves',
                    'Tableau de bord personnalisé',
                    Icons.people_alt,
                    const Color(0xFF8B5CF6),
                    () => _openSuiviTool(),
                  ),

                  const SizedBox(height: 30),

                  // Section Supports de cours
                  const Text(
                    'Supports de cours',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Cartes de supports
                  _buildSupportCard(
                    'Fiches de révision',
                    'PDF à télécharger',
                    Icons.description,
                    const Color(0xFF6B46C1),
                    () => _downloadFile('fiches_revision.pdf'),
                  ),
                  
                  _buildSupportCard(
                    'Vidéos pédagogiques',
                    'Accès à la médiathèque',
                    Icons.play_circle,
                    const Color(0xFF38B7FF),
                    () => _openVideos(),
                  ),
                  
                  _buildSupportCard(
                    'Évaluations types',
                    'Sujets et corrigés',
                    Icons.assignment,
                    const Color(0xFF10B981),
                    () => _downloadFile('evaluations_types.pdf'),
                  ),
                ],
              ),
            ),
          ),

          // Container fixe animé en bas
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              opacity: _showBottomContainer ? 1 : 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                offset: _showBottomContainer ? Offset.zero : const Offset(0, 0.15),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Besoin d\'aide ?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Contactez notre équipe pédagogique',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _contactSupport,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6B46C1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: const Text(
                                'Contacter le support',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _shareApp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF38B7FF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Icon(
                              Icons.share,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(Map<String, dynamic> video) {
    return GestureDetector(
      onTap: () => _playVideo(video['title']),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail avec icône play
            Stack(
              children: [
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: video['color'].withOpacity(0.2),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        video['color'].withOpacity(0.3),
                        video['color'].withOpacity(0.1),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 40,
                        color: video['color'],
                      ),
                    ),
                  ),
                ),
                // Badge durée
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      video['duration'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Titre de la vidéo
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.play_circle_outline,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Regarder maintenant',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _playVideo(String videoTitle) {
    HapticFeedback.lightImpact();
    SnackBarHelper.showInfo(
      context,
      message: 'Lecture de "$videoTitle"...',
      duration: const Duration(seconds: 2),
    );
  }

  Widget _buildProgrammeCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color,
            size: 28,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        trailing: const Icon(
          Icons.download,
          color: Color(0xFF6B46C1),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildOutilCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color,
            size: 28,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Color(0xFF6B46C1),
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSupportCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color,
            size: 28,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        trailing: const Icon(
          Icons.visibility,
          color: Color(0xFF6B46C1),
        ),
        onTap: onTap,
      ),
    );
  }

  void _downloadFile(String filename) {
    HapticFeedback.lightImpact();
    SnackBarHelper.showInfo(
      context,
      message: 'Téléchargement de $filename...',
      actionLabel: 'Annuler',
      onActionPressed: () {},
    );
  }

  void _openPlanningTool() {
    HapticFeedback.lightImpact();
    SnackBarHelper.showWarning(
      context,
      message: 'Outil de planification bientôt disponible',
    );
  }

  void _openExercicesTool() {
    HapticFeedback.lightImpact();
    SnackBarHelper.showWarning(
      context,
      message: 'Banque d\'exercices bientôt disponible',
    );
  }

  void _openSuiviTool() {
    HapticFeedback.lightImpact();
    SnackBarHelper.showInfo(
      context,
      message: 'Tableau de bord de suivi bientôt disponible',
    );
  }

  void _openVideos() {
    HapticFeedback.lightImpact();
    SnackBarHelper.showInfo(
      context,
      message: 'Médiathèque bientôt disponible',
    );
  }

  void _contactSupport() async {
    HapticFeedback.lightImpact();
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@legrandprof.com',
      queryParameters: {
        'subject': 'Demande de support - Ressources',
        'body': 'Bonjour, je vous contacte concernant...',
      },
    );

    try {
      await launchUrl(emailLaunchUri);
    } catch (e) {
      SnackBarHelper.showError(
        context,
        message: 'Impossible d\'ouvrir l\'application email',
      );
    }
  }

  void _shareApp() {
    HapticFeedback.lightImpact();
    Clipboard.setData(const ClipboardData(
      text: 'Découvrez LeGrandProf - l\'application pour les professeurs particuliers !',
    ));
    SnackBarHelper.showSuccess(
      context,
      message: 'Texte copié dans le presse-papiers !',
      duration: const Duration(seconds: 2),
    );
  }
}
