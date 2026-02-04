import 'package:cloud_firestore/cloud_firestore.dart';

// Modèle User
class UserModel {
  final String uid;
  final String role; // famille, professeur, admin, conseiller, finance
  final String nom;
  final String prenom;
  final String email;
  final String phone;
  final String? fcmToken;
  final Map<String, dynamic>? familleInfo;
  final Map<String, dynamic>? profInfo;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.role,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.phone,
    this.fcmToken,
    this.familleInfo,
    this.profInfo,
    required this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      role: data['role'] ?? '',
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      fcmToken: data['fcmToken'],
      familleInfo: data['familleInfo'],
      profInfo: data['profInfo'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'role': role,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'phone': phone,
      'fcmToken': fcmToken,
      'familleInfo': familleInfo,
      'profInfo': profInfo,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

// Modèle Élève
class EleveModel {
  final String eleveId;
  final String familleId;
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final String classeId;
  final Map<String, dynamic> profil;
  final Map<String, dynamic> disponibilites;
  final DateTime createdAt;

  EleveModel({
    required this.eleveId,
    required this.familleId,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.classeId,
    required this.profil,
    required this.disponibilites,
    required this.createdAt,
  });

  factory EleveModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return EleveModel(
      eleveId: doc.id,
      familleId: data['familleId'] ?? '',
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      dateNaissance: (data['dateNaissance'] as Timestamp).toDate(),
      classeId: data['classeId'] ?? '',
      profil: data['profil'] ?? {},
      disponibilites: data['disponibilites'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'familleId': familleId,
      'nom': nom,
      'prenom': prenom,
      'dateNaissance': Timestamp.fromDate(dateNaissance),
      'classeId': classeId,
      'profil': profil,
      'disponibilites': disponibilites,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

// Modèle Mission
class MissionModel {
  final String missionId;
  final String familleId;
  final String eleveId;
  final Map<String, dynamic> eleveSnapshot;
  final Map<String, dynamic> profilEleveSnapshot;
  final Map<String, dynamic> disponibilitesSnapshot;
  final List<Map<String, dynamic>> sujets;
  final String? profId;
  final String? conseillerId;
  final double tarifHoraire;
  final double nbHeuresRestantes;
  final double totalHeuresDeclared;
  final double totalHeuresValidated;
  final double totalMontantAPayer;
  final double totalMontantVerseProf;
  final double commissionPlateforme;
  final String statut; // en_attente, active, suspendue, terminee
  final DateTime createdAt;

  MissionModel({
    required this.missionId,
    required this.familleId,
    required this.eleveId,
    required this.eleveSnapshot,
    required this.profilEleveSnapshot,
    required this.disponibilitesSnapshot,
    required this.sujets,
    this.profId,
    this.conseillerId,
    required this.tarifHoraire,
    required this.nbHeuresRestantes,
    required this.totalHeuresDeclared,
    required this.totalHeuresValidated,
    required this.totalMontantAPayer,
    required this.totalMontantVerseProf,
    required this.commissionPlateforme,
    required this.statut,
    required this.createdAt,
  });

  factory MissionModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return MissionModel(
      missionId: doc.id,
      familleId: data['familleId'] ?? '',
      eleveId: data['eleveId'] ?? '',
      eleveSnapshot: data['eleveSnapshot'] ?? {},
      profilEleveSnapshot: data['profilEleveSnapshot'] ?? {},
      disponibilitesSnapshot: data['disponibilitesSnapshot'] ?? {},
      sujets: List<Map<String, dynamic>>.from(data['sujets'] ?? []),
      profId: data['profId'],
      conseillerId: data['conseillerId'],
      tarifHoraire: (data['tarifHoraire'] ?? 0).toDouble(),
      nbHeuresRestantes: (data['nbHeuresRestantes'] ?? 0).toDouble(),
      totalHeuresDeclared: (data['totalHeuresDeclared'] ?? 0).toDouble(),
      totalHeuresValidated: (data['totalHeuresValidated'] ?? 0).toDouble(),
      totalMontantAPayer: (data['totalMontantAPayer'] ?? 0).toDouble(),
      totalMontantVerseProf: (data['totalMontantVerseProf'] ?? 0).toDouble(),
      commissionPlateforme: (data['commissionPlateforme'] ?? 0).toDouble(),
      statut: data['statut'] ?? 'en_attente',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'familleId': familleId,
      'eleveId': eleveId,
      'eleveSnapshot': eleveSnapshot,
      'profilEleveSnapshot': profilEleveSnapshot,
      'disponibilitesSnapshot': disponibilitesSnapshot,
      'sujets': sujets,
      'profId': profId,
      'conseillerId': conseillerId,
      'tarifHoraire': tarifHoraire,
      'nbHeuresRestantes': nbHeuresRestantes,
      'totalHeuresDeclared': totalHeuresDeclared,
      'totalHeuresValidated': totalHeuresValidated,
      'totalMontantAPayer': totalMontantAPayer,
      'totalMontantVerseProf': totalMontantVerseProf,
      'commissionPlateforme': commissionPlateforme,
      'statut': statut,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

// Modèle Cours (séance)
class CoursModel {
  final String coursId;
  final String missionId;
  final DateTime dateCours;
  final double duree;
  final String miniRapport;
  final String? fichierJoint;
  final bool valideParParent;
  final DateTime? valideAutoAt;
  final DateTime createdAt;

  CoursModel({
    required this.coursId,
    required this.missionId,
    required this.dateCours,
    required this.duree,
    required this.miniRapport,
    this.fichierJoint,
    required this.valideParParent,
    this.valideAutoAt,
    required this.createdAt,
  });

  factory CoursModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return CoursModel(
      coursId: doc.id,
      missionId: data['missionId'] ?? '',
      dateCours: (data['dateCours'] as Timestamp).toDate(),
      duree: (data['duree'] ?? 0).toDouble(),
      miniRapport: data['miniRapport'] ?? '',
      fichierJoint: data['fichierJoint'],
      valideParParent: data['valideParParent'] ?? false,
      valideAutoAt: data['valideAutoAt'] != null 
          ? (data['valideAutoAt'] as Timestamp).toDate() 
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'missionId': missionId,
      'dateCours': Timestamp.fromDate(dateCours),
      'duree': duree,
      'miniRapport': miniRapport,
      'fichierJoint': fichierJoint,
      'valideParParent': valideParParent,
      'valideAutoAt': valideAutoAt != null 
          ? Timestamp.fromDate(valideAutoAt!) 
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

// Modèle Paiement
class PaiementModel {
  final String paiementId;
  final String familleId;
  final String missionId;
  final double montant;
  final double nbHeuresAchetees;
  final DateTime date;
  final String modePaiement; // orange_money, mtn_momo
  final String statut; // pending, success, failed
  final String? referenceTransaction;

  PaiementModel({
    required this.paiementId,
    required this.familleId,
    required this.missionId,
    required this.montant,
    required this.nbHeuresAchetees,
    required this.date,
    required this.modePaiement,
    required this.statut,
    this.referenceTransaction,
  });

  factory PaiementModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return PaiementModel(
      paiementId: doc.id,
      familleId: data['familleId'] ?? '',
      missionId: data['missionId'] ?? '',
      montant: (data['montant'] ?? 0).toDouble(),
      nbHeuresAchetees: (data['nbHeuresAchetees'] ?? 0).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      modePaiement: data['modePaiement'] ?? '',
      statut: data['statut'] ?? 'pending',
      referenceTransaction: data['referenceTransaction'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'familleId': familleId,
      'missionId': missionId,
      'montant': montant,
      'nbHeuresAchetees': nbHeuresAchetees,
      'date': Timestamp.fromDate(date),
      'modePaiement': modePaiement,
      'statut': statut,
      'referenceTransaction': referenceTransaction,
    };
  }
}

// Modèle Virement Prof
class VirementProfModel {
  final String virementId;
  final String missionId;
  final String profId;
  final DateTime dateVirement;
  final double montant;
  final String modeVirement;
  final String statutVirement; // pending, success, failed

  VirementProfModel({
    required this.virementId,
    required this.missionId,
    required this.profId,
    required this.dateVirement,
    required this.montant,
    required this.modeVirement,
    required this.statutVirement,
  });

  factory VirementProfModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return VirementProfModel(
      virementId: doc.id,
      missionId: data['missionId'] ?? '',
      profId: data['profId'] ?? '',
      dateVirement: (data['dateVirement'] as Timestamp).toDate(),
      montant: (data['montant'] ?? 0).toDouble(),
      modeVirement: data['modeVirement'] ?? '',
      statutVirement: data['statutVirement'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'missionId': missionId,
      'profId': profId,
      'dateVirement': Timestamp.fromDate(dateVirement),
      'montant': montant,
      'modeVirement': modeVirement,
      'statutVirement': statutVirement,
    };
  }
}