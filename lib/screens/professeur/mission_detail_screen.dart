import 'package:flutter/material.dart';
import 'missions_prof_screen.dart';
import '../../utils/snackbar_helper.dart';

class MissionDetailScreen extends StatefulWidget {
  final Mission mission;

  const MissionDetailScreen({Key? key, required this.mission}) : super(key: key);

  @override
  State<MissionDetailScreen> createState() => _MissionDetailScreenState();
}

class _MissionDetailScreenState extends State<MissionDetailScreen> {
  bool _showBottomActions = false;
  @override
  void initState() {
    super.initState();
    // Afficher le popup automatiquement pour les missions en traitement
    if (widget.mission.status == MissionStatus.traitement) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showContactParentDialog();
      });
    }
    // Animation d'apparition du container bas (avec délai 500ms)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _showBottomActions = true;
          });
        }
      });
    });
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
                'Important !',
                style: TextStyle(
                  fontSize: 24,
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
            'Avant de fixer la date du premier cours, prenez contact avec le parent pour confirmer le créneau le plus adapté à l\'élève.Après accord, indiquez ici la date du premier cours pour lancer officiellement la mission.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Navigation vers Messages
                  Navigator.pushNamed(context, '/prof/messages');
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
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF6B46C1), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "J'ai contacté le parent",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B46C1),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDatePremierCoursBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        DateTime selectedDate = DateTime.now();
        TimeOfDay selectedTime = TimeOfDay.now();

        String getMonthName(int month) {
          const months = [
            'Janvier',
            'Février',
            'Mars',
            'Avril',
            'Mai',
            'Juin',
            'Juillet',
            'Août',
            'Septembre',
            'Octobre',
            'Novembre',
            'Décembre'
          ];
          return months[month - 1];
        }

        String formatDate(DateTime date) {
          return '${date.day.toString().padLeft(2, '0')} ${getMonthName(date.month)} ${date.year}';
        }

        String formatTime(TimeOfDay time) {
          return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
        }

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.5,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Barre de traction
                    Container(
                      width: 50,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    // Titre
                    const Text(
                      'Date et heure du 1er cours',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B4CE6),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Texte explicatif
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'En fonction de la disponibilité de l\'élève. Définissez la date et l\'heure à laquelle vous effectuerez votre 1er cours.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Date et heure sur la même ligne (comme dans Rapport de séance)
                    Row(
                      children: [
                        // Container pour la date (2/3 de l'espace)
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2030),
                                initialEntryMode: DatePickerEntryMode.input, // Mode clavier par défaut
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: Theme.of(context).colorScheme.copyWith(
                                        primary: const Color(0xFF6B4CE6),
                                      ),
                                      textButtonTheme: TextButtonThemeData(
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(0xFF6B4CE6),
                                        ),
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatDate(selectedDate),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B4CE6),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down, color: Color(0xFF6B4CE6)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Container pour l'heure (1/3 de l'espace)
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: () async {
                              final TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: selectedTime,
                                initialEntryMode: TimePickerEntryMode.input, // Mode clavier par défaut
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: Theme.of(context).colorScheme.copyWith(
                                        primary: const Color(0xFF6B4CE6),
                                      ),
                                      textButtonTheme: TextButtonThemeData(
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(0xFF6B4CE6),
                                        ),
                                      ),
                                      timePickerTheme: const TimePickerThemeData(
                                        entryModeIconColor: Color(0xFF6B4CE6),
                                      ),
                                    ),
                                    child: MediaQuery(
                                      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                                      child: child!,
                                    ),
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedTime = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatTime(selectedTime),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B4CE6),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down, color: Color(0xFF6B4CE6)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 60),

                    // Bouton Confirmer
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          SnackBarHelper.showSuccess(
                            context,
                            message: 'Date du 1er cours confirmée : ${formatDate(selectedDate)} à ${formatTime(selectedTime)}',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B4CE6),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                        ),
                        child: const Text(
                          'Confirmer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeclarerHeuresBottomSheet() {
    // Date et heure par défaut
    final now = DateTime.now();
    DateTime selectedDate = DateTime(now.year, now.month, now.day);
    TimeOfDay selectedTime = TimeOfDay(
      hour: now.hour - 2 >= 0 ? now.hour - 2 : now.hour + 22,
      minute: now.minute,
    );

    String duree = '2 heures';
    final TextEditingController rapportController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            String getMonthName(int month) {
              final months = [
                'Janvier',
                'Février',
                'Mars',
                'Avril',
                'Mai',
                'Juin',
                'Juillet',
                'Août',
                'Septembre',
                'Octobre',
                'Novembre',
                'Décembre'
              ];
              return months[month - 1];
            }

            String formatDate(DateTime date) {
              return '${date.day.toString().padLeft(2, '0')} ${getMonthName(date.month)} ${date.year}';
            }

            String formatTime(TimeOfDay time) {
              return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.9,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Barre de traction
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Titre avec nom de l'élève et matière
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'Rapport de séance',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B4CE6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pour ${widget.mission.studentName}, ${widget.mission.subject}, ${widget.mission.level}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Séance du :
                    const Text(
                      'Séance du :',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Date et heure sur la même ligne
                    Row(
                      children: [
                        // Container pour la date (2/3 de l'espace)
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020), // Permet les dates passées
                                lastDate: now, // Limite à aujourd'hui
                                initialEntryMode: DatePickerEntryMode.input, // Mode clavier par défaut
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: Theme.of(context).colorScheme.copyWith(
                                        primary: const Color(0xFF6B4CE6),
                                      ),
                                      textButtonTheme: TextButtonThemeData(
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(0xFF6B4CE6),
                                        ),
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatDate(selectedDate),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B4CE6),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down, color: Color(0xFF6B4CE6)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Container pour l'heure (1/3 de l'espace)
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: () async {
                              final TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: selectedTime,
                                initialEntryMode: TimePickerEntryMode.input, // Mode clavier par défaut
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: Theme.of(context).colorScheme.copyWith(
                                        primary: const Color(0xFF6B4CE6),
                                      ),
                                      textButtonTheme: TextButtonThemeData(
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(0xFF6B4CE6),
                                        ),
                                      ),
                                      timePickerTheme: TimePickerThemeData(
                                        entryModeIconColor: const Color(0xFF6B4CE6),
                                      ),
                                    ),
                                    child: MediaQuery(
                                      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                                      child: child!,
                                    ),
                                  );
                                },
                              );
                              if (picked != null) {
                                // Vérifier si l'heure sélectionnée est valide
                                if (selectedDate.isAtSameMomentAs(now) && 
                                    (picked.hour > now.hour || 
                                     (picked.hour == now.hour && picked.minute > now.minute))) {
                                  // Afficher un message d'erreur si l'heure est dans le futur
                                  SnackBarHelper.showError(
                                    context,
                                    message: 'L\'heure ne peut pas être dans le futur',
                                  );
                                } else {
                                  setState(() {
                                    selectedTime = picked;
                                  });
                                }
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFF6B4CE6), width: 2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatTime(selectedTime),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6B4CE6),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down, color: Color(0xFF6B4CE6)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Durée
                    const Text(
                      'Durée :',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: ['1 heure', '1h30', '2 heures', '2h30', '3 heures']
                          .map((d) => ChoiceChip(
                                label: Text(d),
                                selected: duree == d,
                                onSelected: (selected) {
                                  setState(() {
                                    duree = d;
                                  });
                                },
                                selectedColor: const Color(0xFF6B4CE6),
                                backgroundColor: const Color(0xFFF4EFFF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                labelStyle: TextStyle(
                                  color: duree == d
                                      ? Colors.white
                                      : Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ))
                          .toList(),
                    ),

                    const SizedBox(height: 20),

                    // Rapport
                    const Text(
                      'Rapport de séance :',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: rapportController,
                      maxLines: 7,
                      decoration: InputDecoration(
                        hintText: 'Rédigez ici le rapport de votre séance de cours. Dites ce que vous avez fait pendant la séance, et décrivez la progression de l\'élève. Vous pouvez aussi faire des remarques sur le comportement de l\'élève (distrait, exercice compliqué, mal compris...). Précisez aussi quand l\'élève fait des progrès.',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Color(0xFF6B4CE6),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: Color(0xFF6B4CE6),
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Bouton valider
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          // Validation et envoi
                          Navigator.pop(context);
                          SnackBarHelper.showSuccess(
                            context,
                            message: 'Séance déclarée pour ${widget.mission.studentName}',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B4CE6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Valider la déclaration',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    },
    );
  }

  @override
  Widget build(BuildContext context) {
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
          widget.mission.studentName,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height - AppBar().preferredSize.height - MediaQuery.of(context).padding.top,
        child: Stack(
          children: [
            // Contenu scrollable
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100), // Espace pour le container fixe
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
                                'Famille : ${widget.mission.family}',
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
                                  // Badge niveau superposé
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
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Matière
                              Text(
                                widget.mission.subject,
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

                      // Bouton principal selon le statut (superposé)
                      if (widget.mission.status == MissionStatus.enCours)
                        _buildButtonEnCours()
                      else if (widget.mission.status == MissionStatus.traitement)
                        _buildButtonTraitement(),
                    ],
                  ),

                  // Message d'attente pour Traitement (hors du container blanc)
                  if (widget.mission.status == MissionStatus.traitement)
                    Container(
                      margin: const EdgeInsets.all(16.0),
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

                  // Informations de la mission (hors du container blanc)
                  Container(
                    margin: const EdgeInsets.all(16.0),
                    child: _buildMissionInfo(),
                  ),
                ],
              ),
            ),

            // Container blanc fixe en bas avec les boutons
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                opacity: _showBottomActions ? 1 : 0,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  offset: _showBottomActions ? Offset.zero : const Offset(0, 0.15),
                  child: Container(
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
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                // Navigation vers Messages
                                Navigator.pushNamed(context, '/prof/messages');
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
                                // Navigation selon le statut
                                if (widget.mission.status == MissionStatus.enCours) {
                                  // Rapports de cours → Rapport de séance
                                  Navigator.pushNamed(context, '/prof/rapport-seance');
                                } else {
                                  // Programme → Programme de cours
                                  Navigator.pushNamed(context, '/prof/programme-cours');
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
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      );
  }

  Widget _buildButtonEnCours() {
    return Container(
      margin: const EdgeInsets.only(left: 50, right: 50),
      child: SizedBox(
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            // Afficher la bottom sheet pour déclarer des heures
            _showDeclarerHeuresBottomSheet();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF60A5FA),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: 20, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Déclarer des heures',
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
    );
  }

  Widget _buildButtonTraitement() {
    return Container(
      margin: const EdgeInsets.only(left: 50, right: 50),
      child: SizedBox(
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            // Afficher la bottom sheet pour définir la date du 1er cours
            _showDatePremierCoursBottomSheet();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF60A5FA),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Définir la date du 1er cours',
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
    );
  }

  Widget _buildMissionInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Statut avec horaire
        if (widget.mission.schedule != null)
          _buildInfoBox(
            title: widget.mission.status == MissionStatus.enCours 
                ? 'En cours' 
                : 'En traitement',
            content: widget.mission.schedule!,
            icon: Icons.calendar_today,
            color: widget.mission.status == MissionStatus.enCours 
                ? Colors.green 
                : Colors.orange,
          ),

        // Fréquence (pour Traitement)
        if (widget.mission.status == MissionStatus.traitement && widget.mission.schedule != null)
          _buildInfoBox(
            title: 'Fréquence',
            content: widget.mission.schedule!,
            icon: Icons.repeat,
            color: const Color(0xFF6B46C1),
          ),

        // Disponibilité
        if (widget.mission.availability != null)
          _buildInfoBox(
            title: 'Disponibilité de l\'élève',
            content: widget.mission.availability!.entries
                .map((entry) => '${entry.key} de ${entry.value}')
                .join('\n'),
            icon: Icons.access_time,
            color: const Color(0xFF6B46C1),
          ),

        // Lieu
        if (widget.mission.location != null)
          _buildInfoBox(
            title: 'Lieu',
            content: widget.mission.location!,
            icon: Icons.location_on,
            color: const Color(0xFF6B46C1),
          ),

        // Rémunération
        if (widget.mission.rate != null)
          _buildInfoBox(
            title: 'Rémunération',
            content: widget.mission.status == MissionStatus.enCours
                ? '${widget.mission.rate!.toInt()} FCFA/heure'
                : '${widget.mission.rate!.toInt()} FCFA/heure soit environ 21.600/mois',
            icon: Icons.attach_money,
            color: Colors.green,
          ),

        // Profil de l'élève (pour En cours)
        if (widget.mission.status == MissionStatus.enCours && widget.mission.profileInfo != null)
          _buildProfileSection(),

        // Contact
        _buildInfoBox(
          title: 'Contact',
          content: 'Contacter le parent',
          icon: Icons.phone,
          color: const Color(0xFF6B46C1),
        ),
      ],
    );
  }

  Widget _buildInfoBox({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    final profile = widget.mission.profileInfo!;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profil de l\'élève',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B46C1),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.lastNote,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            profile.lastEval,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            profile.motivation,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profile.workStyle,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }
}
