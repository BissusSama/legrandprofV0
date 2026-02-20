import 'package:flutter/material.dart';
import 'missions_prof_screen.dart';
import 'messages_screen.dart';
import 'programme_cours_screen.dart';
import 'rapports_screen.dart';
import 'declarer_seance_screen.dart';

class MissionDetailScreen extends StatefulWidget {
  final Mission mission;

  const MissionDetailScreen({Key? key, required this.mission}) : super(key: key);

  @override
  State<MissionDetailScreen> createState() => _MissionDetailScreenState();
}

class _MissionDetailScreenState extends State<MissionDetailScreen> {
  bool showContactPopup = false;

  @override
  void initState() {
    super.initState();
    // Afficher le popup automatiquement pour les missions en traitement
    if (widget.mission.status == MissionStatus.traitement) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showContactParentDialog();
      });
    }
  }

  void _showContactParentDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Confirmation requise',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          content: const Text(
            'Veuillez contacter le parent pour confirmer la date du premier cours avant de pouvoir définir le programme.',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Navigation vers la page Messages avec notification
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MessagesScreen(
                        highlightedParent: widget.mission.family,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B46C1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Contacter le parent',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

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
        title: Text(
          widget.mission.studentName,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Famille
                  Text(
                    'Famille : ${widget.mission.family}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Photo élève
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(Icons.person, size: 50, color: Colors.grey),
                        ),
                        if (widget.mission.status == MissionStatus.traitement)
                          Positioned(
                            bottom: 5,
                            right: 5,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Badge niveau
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF60A5FA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.mission.level,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Matière
                  Text(
                    widget.mission.subject,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B46C1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bouton principal selon le statut
                  if (widget.mission.status == MissionStatus.enCours)
                    _buildButtonEnCours()
                  else if (widget.mission.status == MissionStatus.traitement)
                    _buildButtonTraitement(),

                  const SizedBox(height: 24),

                  // Message d'attente pour Traitement
                  if (widget.mission.status == MissionStatus.traitement)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDD5),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Cette mission est en attente de confirmation chez le parent',
                        style: TextStyle(
                          color: Color(0xFFEA580C),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  if (widget.mission.status == MissionStatus.traitement)
                    const SizedBox(height: 24),

                  // Informations de la mission
                  _buildMissionInfo(),
                ],
              ),
            ),

            // Boutons d'action en bas
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MessagesScreen(
                              highlightedParent: widget.mission.family,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Color(0xFF6B46C1), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Écrire au parent',
                        style: TextStyle(
                          color: Color(0xFF6B46C1),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (widget.mission.status == MissionStatus.enCours) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RapportsScreen(mission: widget.mission),
                            ),
                          );
                        } else {
                          // Pour Traitement - Programme
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProgrammeCoursScreen(mission: widget.mission),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B46C1),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        widget.mission.status == MissionStatus.enCours 
                            ? 'Rapports de cours' 
                            : 'Programme',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonEnCours() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DeclarerSeanceScreen(
                missionId: widget.mission.id,
                studentName: widget.mission.studentName,
                subject: widget.mission.subject,
                level: widget.mission.level,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B46C1),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 20),
            SizedBox(width: 8),
            Text(
              'Déclarer des heures',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonTraitement() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProgrammeCoursScreen(mission: widget.mission),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B46C1),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text(
          'Définir la date du 1er cours',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMissionInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Statut
        _buildInfoRow(
          icon: Icons.circle,
          iconColor: widget.mission.status == MissionStatus.enCours 
              ? Colors.green 
              : Colors.orange,
          title: widget.mission.status == MissionStatus.enCours 
              ? 'En cours' 
              : 'Traitement',
          child: widget.mission.schedule != null
              ? Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.mission.schedule!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                )
              : null,
        ),
        const SizedBox(height: 16),

        // Fréquence (pour Traitement)
        if (widget.mission.status == MissionStatus.traitement)
          _buildInfoRow(
            icon: Icons.access_time,
            iconColor: Colors.grey,
            title: 'Fréquence',
            child: Text(
              widget.mission.schedule ?? '',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),

        if (widget.mission.status == MissionStatus.traitement)
          const SizedBox(height: 16),

        // Disponibilité
        if (widget.mission.availability != null)
          _buildAvailabilitySection(),

        const SizedBox(height: 16),

        // Lieu
        if (widget.mission.location != null)
          _buildInfoRow(
            icon: Icons.location_on,
            iconColor: Colors.grey,
            title: null,
            child: Text(
              widget.mission.location!,
              style: const TextStyle(fontSize: 14),
            ),
          ),

        const SizedBox(height: 16),

        // Rémunération
        if (widget.mission.rate != null)
          _buildInfoRow(
            icon: Icons.attach_money,
            iconColor: Colors.grey,
            title: widget.mission.status == MissionStatus.enCours ? null : 'Rémunération',
            child: Text(
              widget.mission.status == MissionStatus.enCours
                  ? '${widget.mission.rate!.toInt()} FCFA/heure'
                  : 'La prochaine heure soit environ 21.600/mois',
              style: TextStyle(
                fontSize: 14,
                fontWeight: widget.mission.status == MissionStatus.enCours 
                    ? FontWeight.w600 
                    : FontWeight.normal,
              ),
            ),
          ),

        const SizedBox(height: 16),

        // Profil de l'élève (pour En cours)
        if (widget.mission.status == MissionStatus.enCours && widget.mission.profileInfo != null)
          _buildProfileSection(),

        // Contact
        _buildInfoRow(
          icon: Icons.phone,
          iconColor: Colors.grey,
          title: null,
          child: const Text(
            'Contact',
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    String? title,
    Widget? child,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (title != null && child != null) const SizedBox(height: 8),
              if (child != null) child,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilitySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Disponibilité de l\'élève',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...widget.mission.availability!.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${entry.key} de ${entry.value}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    final profile = widget.mission.profileInfo!;
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profil de l\'élève',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B46C1),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.lastNote,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            profile.lastEval,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            profile.motivation,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profile.workStyle,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }
}