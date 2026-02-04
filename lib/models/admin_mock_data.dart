// 📍 Emplacement : lib/models/admin_mock_data.dart

class AdminMockData {
  // Familles
  static final List<Map<String, dynamic>> families = [
    {
      'id': '1',
      'name': 'TEDONFACK',
      'parentName': 'Nathalie KOUMONO TEDONFACK',
      'missions': 3,
      'city': 'Yaoundé',
      'children': [
        {
          'id': '1',
          'name': 'Herman',
          'grade': 'Terminale',
          'status': 'En traitement',
          'photo': '👧',
          'courses': [],
        },
        {
          'id': '2',
          'name': 'Anaë',
          'grade': '3ème',
          'missions': 2,
          'photo': '👧',
          'courses': ['math', 'french'],
        },
        {
          'id': '3',
          'name': 'Chloé',
          'grade': '6ème',
          'missions': 1,
          'photo': '👧',
          'courses': ['math'],
        },
        {
          'id': '4',
          'name': 'Junior',
          'grade': '3ème',
          'missions': 1,
          'photo': '👦',
          'courses': ['math'],
        },
      ],
    },
    {
      'id': '2',
      'name': 'FOUDA',
      'parentName': 'Cynthia Laure FOUDA',
      'missions': 0,
      'city': 'Yaoundé',
      'children': [],
    },
    {
      'id': '3',
      'name': 'MOUDI MOUDI',
      'parentName': 'Appolinaire MOUDI MOUDI',
      'missions': 1,
      'city': 'Douala',
      'children': [],
    },
    {
      'id': '4',
      'name': 'DASSI',
      'parentName': 'Séraphine DASSI',
      'missions': 2,
      'city': 'Yaoundé',
      'children': [],
    },
  ];

  // Cours
  static final Map<String, List<Map<String, dynamic>>> courses = {
    '2': [
      {
        'id': '1',
        'subject': 'Mathématiques',
        'teacherId': '1',
        'teacherName': 'Daniel',
        'teacherAge': 30,
        'teacherPhoto': '👨‍🏫',
        'credit': '12.5 hrs',
        'schedule': 'Lun. 17h00-18h30 ; Mer. 16h-17h30 ; Sam. 9h00-11h00',
        'status': 'En cours',
        'location': 'Biyem assi Lac, Yaoundé',
        'creditRemaining': '12,5 heures',
        'creditInitial': '20 heures',
        'parentRate': '2000 FCFA/H',
        'teacherRate': '1800 FCFA/H',
        'commission': '10%',
        'commissionAmount': '200 FCFA/H',
        'startDate': '7 octobre 2025',
        'frequency': '2 séances d\'1h30 par semaine',
        'availability':
            'Mercredi de 15h00 à 20h00\nVendredi de 17h30 à 20h30',
      },
      {
        'id': '2',
        'subject': 'Français',
        'teacherId': '2',
        'teacherName': 'Carmen',
        'teacherAge': 26,
        'teacherPhoto': '👩‍🏫',
        'credit': '2 hrs',
        'schedule': 'Lun. 17h00-18h30 ; Mer. 16h-17h30 ; Sam. 9h00-11h00',
        'status': 'En cours',
        'location': 'Biyem assi Lac, Yaoundé',
        'creditRemaining': '2 heures',
        'creditInitial': '15 heures',
        'parentRate': '2000 FCFA/H',
        'teacherRate': '1800 FCFA/H',
        'commission': '10%',
        'commissionAmount': '200 FCFA/H',
        'startDate': '7 octobre 2025',
        'frequency': '2 séances d\'1h30 par semaine',
        'availability':
            'Mercredi de 15h00 à 20h00\nVendredi de 17h30 à 20h30',
      },
    ],
  };

  // Professeurs
  static final Map<String, Map<String, dynamic>> teachers = {
    '1': {
      'id': '1',
      'name': 'Daniel TOUKEA DJOU',
      'location': 'Yaoundé',
      'since': '12 mai 2024',
      'rating': 4.0,
      'missions': 16,
      'hours': 422.5,
      'notesCount': 56,
      'subjects': [
        {
          'name': 'Aide aux devoirs',
          'level': 'Primaire',
          'evaluated': true
        },
        {
          'name': 'Mathématiques',
          'level': '1er cycle\n2nd cycle',
          'evaluated': true
        },
        {'name': 'Physiques', 'level': '1er cycle', 'evaluated': false},
        {
          'name': 'Chimie',
          'level': '1er cycle\n2nd cycle',
          'evaluated': false
        },
      ],
    },
    '2': {
      'id': '2',
      'name': 'Carmen GODWIN',
      'location': 'Yaoundé',
      'since': '15 mars 2024',
      'rating': 4.5,
      'missions': 12,
      'hours': 280.0,
      'notesCount': 42,
      'subjects': [],
    },
  };

  // Détails des matières
  static final Map<String, Map<String, List<Map<String, dynamic>>>>
      subjectDetails = {
    '1': {
      'Mathématiques': [
        {
          'cycle': '1er cycle',
          'date': '12/09/2025',
          'scoreTest': '17/20',
          'scoreSimulation': '3/4',
          'evaluated': true,
        },
        {
          'cycle': '2nd cycle',
          'date': '12/09/2025',
          'scoreTest': '14/20',
          'scoreSimulation': '2/4',
          'evaluated': true,
        },
      ],
    },
  };

  // Paiements
  static final Map<String, Map<String, dynamic>> payments = {
    '1': {
      'total': '32.800 F',
      'transactions': [
        {
          'id': '1',
          'amount': '10.300 FCFA',
          'date': 'Succès | 3 octobre 2025',
          'status': 'Succès'
        },
        {
          'id': '2',
          'amount': '32.800 FCFA',
          'date': 'Succès | 22 septembre 2025',
          'status': 'Succès'
        },
        {
          'id': '3',
          'amount': '21.300 FCFA',
          'date': 'Echec | 13 août 2025',
          'status': 'Echec'
        },
        {
          'id': '4',
          'amount': '21.300 FCFA',
          'date': 'Echec | 13 août 2025',
          'status': 'Echec'
        },
        {
          'id': '5',
          'amount': '21.300 FCFA',
          'date': 'Echec | 13 août 2025',
          'status': 'Echec'
        },
      ],
      'totalPeriod': '597.200 F',
      'periodStart': '12 mai 2024',
    },
  };

  // Détails des transactions
  static final Map<String, Map<String, dynamic>> transactionDetails = {
    '1': {
      'status': 'Succès',
      'type': 'Achat d\'heures',
      'amount': '10.300 FCFA',
      'beneficiary': 'Herman TEDONFACK',
      'reference': '343921EU2',
      'phone': '+237 677213849',
      'date': '3/10/2025 à 12:32:43',
      'transactionRef': '42942D94RF',
    },
  };
}