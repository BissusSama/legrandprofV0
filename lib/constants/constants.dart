class AppConstants {
  // ==================== APP INFO ====================
  static const String appName = 'LeGrandProf';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Votre solution de cours de soutien';
  
  // ==================== ROLES ====================
  static const String roleFamille = 'famille';
  static const String roleProfesseur = 'professeur';
  static const String roleConseiller = 'conseiller';
  static const String roleFinance = 'finance';
  static const String roleChargeClientele = 'charge_clientele';
  static const String roleAdmin = 'admin';
  
  // ==================== STATUTS MISSION ====================
  static const String statutEnAttente = 'en_attente';
  static const String statutActive = 'active';
  static const String statutSuspendue = 'suspendue';
  static const String statutTerminee = 'terminee';
  static const String statutAnnulee = 'annulee';
  
  // ==================== STATUTS DEMANDE ====================
  static const String demandeEnAttente = 'en_attente';
  static const String demandeAttribuee = 'attribuee';
  static const String demandeAnnulee = 'annulee';
  static const String demandeRejetee = 'rejetee';
  
  // ==================== STATUTS PAIEMENT ====================
  static const String paiementPending = 'pending';
  static const String paiementSuccess = 'success';
  static const String paiementFailed = 'failed';
  static const String paiementCancelled = 'cancelled';
  
  // ==================== MODES DE PAIEMENT ====================
  static const String modeOrangeMoney = 'orange_money';
  static const String modeMtnMomo = 'mtn_momo';
  static const String modeCash = 'cash';
  static const String modeBankTransfer = 'bank_transfer';
  
  // ==================== TYPES DE NOTIFICATION ====================
  static const String notifNouvelleDemande = 'nouvelle_demande';
  static const String notifMissionAttribuee = 'mission_attribuee';
  static const String notifSeanceDeclaree = 'seance_declaree';
  static const String notifSeanceValidee = 'seance_validee';
  static const String notifPaiementRecu = 'paiement_recu';
  static const String notifVirementEffectue = 'virement_effectue';
  static const String notifNouveauMessage = 'nouveau_message';
  static const String notifRappelSeance = 'rappel_seance';
  
  // ==================== TARIFS ====================
  static const double tarifHoraireMin = 1500.0; // FCFA
  static const double tarifHoraireMax = 5000.0; // FCFA
  static const double tarifHoraireDefaut = 2000.0; // FCFA
  static const double commissionPlateforme = 0.10; // 10%
  static const double montantMinimumVirement = 10000.0; // FCFA
  
  // ==================== DUREES ====================
  static const int dureeCoursMini = 30; // minutes
  static const int dureeCoursStandard = 90; // minutes
  static const int dureeCoursMaxi = 240; // minutes
  
  // ==================== DELAIS ====================
  static const int delaiValidationAutoCours = 7; // jours
  static const int delaiVirement = 48; // heures
  static const int delaiAnnulation = 24; // heures avant le cours
  
  // ==================== LIMITES ====================
  static const int nbMaxEnfantsParFamille = 10;
  static const int nbMaxMatieresParProf = 5;
  static const int nbMaxMissionsActivesParProf = 20;
  static const int nbMaxMessagesNonLus = 100;
  
  // ==================== VALIDATION ====================
  static const int phoneNumberLength = 9;
  static const int phoneNumberLengthWithCode = 12; // +237 + 9 chiffres
  static const int passwordMinLength = 6;
  static const int cniLength = 8;
  
  // ==================== REGEX ====================
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp phoneRegex = RegExp(
    r'^(\+237)?[6][0-9]{8}$',
  );
  
  // ==================== IMAGES & ASSETS ====================
  static const String defaultAvatarPath = 'assets/images/default_avatar.png';
  static const String logoPath = 'assets/images/logo.png';
  static const String emptyStatePath = 'assets/images/empty_state.svg';
  
  // ==================== COLLECTIONS FIRESTORE ====================
  static const String collectionUsers = 'users';
  static const String collectionEleves = 'eleves';
  static const String collectionMissions = 'missions';
  static const String collectionCours = 'cours';
  static const String collectionDemandes = 'demandes_cours';
  static const String collectionPaiements = 'paiements';
  static const String collectionVirements = 'virements_profs';
  static const String collectionNotifications = 'notifications';
  static const String collectionMatieres = 'matieres';
  static const String collectionClasses = 'classes';
  static const String collectionEvaluations = 'evaluations';
  static const String collectionMessages = 'messages';
  
  // ==================== FCM TOPICS ====================
  static const String topicAllUsers = 'all_users';
  static const String topicFamilles = 'familles';
  static const String topicProfesseurs = 'professeurs';
  static const String topicAdmins = 'admins';
  
  // ==================== JOURS DE LA SEMAINE ====================
  static const List<String> joursSemaine = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];
  
  // ==================== MOIS ====================
  static const List<String> mois = [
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
    'Décembre',
  ];
  
  // ==================== CYCLES SCOLAIRES ====================
  static const String cyclePrimaire = 'primaire';
  static const String cycleCollege = 'college';
  static const String cycleLycee = 'lycee';
  
  // ==================== NIVEAUX ====================
  static const List<String> niveauxPrimaire = [
    'SIL',
    'CP',
    'CE1',
    'CE2',
    'CM1',
    'CM2',
  ];
  
  static const List<String> niveauxCollege = [
    '6ème',
    '5ème',
    '4ème',
    '3ème',
  ];
  
  static const List<String> niveauxLycee = [
    'Seconde',
    'Première A',
    'Première C',
    'Première D',
    'Terminale A',
    'Terminale C',
    'Terminale D',
  ];
  
  // ==================== MATIÈRES PRINCIPALES ====================
  static const List<String> matieresGenerales = [
    'Mathématiques',
    'Français',
    'Anglais',
    'Physiques',
    'Chimie',
    'SVT',
    'Histoire',
    'Géographie',
    'Philosophie',
    'Informatique',
  ];
  
  // ==================== MESSAGES D'ERREUR ====================
  static const String erreurConnexion = 'Erreur de connexion. Veuillez réessayer.';
  static const String erreurInconnue = 'Une erreur est survenue. Veuillez réessayer.';
  static const String erreurAuth = 'Identifiants incorrects.';
  static const String erreurEmailInvalide = 'Adresse email invalide.';
  static const String erreurMotDePasse = 'Mot de passe trop court (minimum 6 caractères).';
  static const String erreurTelephoneInvalide = 'Numéro de téléphone invalide.';
  static const String erreurChampsVides = 'Veuillez remplir tous les champs.';
  static const String erreurPaiement = 'Erreur lors du paiement. Veuillez réessayer.';
  static const String erreurReseau = 'Pas de connexion internet.';
  
  // ==================== MESSAGES DE SUCCÈS ====================
  static const String successInscription = 'Inscription réussie !';
  static const String successConnexion = 'Connexion réussie !';
  static const String successPaiement = 'Paiement effectué avec succès !';
  static const String successMiseAJour = 'Mise à jour effectuée avec succès !';
  static const String successDemandeEnvoyee = 'Demande envoyée avec succès !';
  static const String successSeanceDeclaree = 'Séance déclarée avec succès !';
  static const String successSeanceValidee = 'Séance validée avec succès !';
  
  // ==================== URLs & LINKS ====================
  static const String urlSiteWeb = 'https://legrandprof.cm';
  static const String urlFacebook = 'https://facebook.com/legrandprof';
  static const String urlInstagram = 'https://instagram.com/legrandprof';
  static const String urlTwitter = 'https://twitter.com/legrandprof';
  static const String urlLinkedIn = 'https://linkedin.com/company/legrandprof';
  static const String emailSupport = 'support@legrandprof.cm';
  static const String phoneSupport = '+237 6XX XXX XXX';
  
  // ==================== STORAGE PATHS ====================
  static const String storageAvatars = 'avatars';
  static const String storagePiecesJointes = 'pieces_jointes';
  static const String storageDocuments = 'documents';
  static const String storageRapports = 'rapports';
  
  // ==================== PREFERENCES KEYS ====================
  static const String prefKeyUserId = 'user_id';
  static const String prefKeyUserRole = 'user_role';
  static const String prefKeyIsFirstLaunch = 'is_first_launch';
  static const String prefKeyThemeMode = 'theme_mode';
  static const String prefKeyLanguage = 'language';
  static const String prefKeyNotificationsEnabled = 'notifications_enabled';
  
  // ==================== FORMATAGE ====================
  static const String formatDate = 'dd/MM/yyyy';
  static const String formatDateTime = 'dd/MM/yyyy à HH:mm';
  static const String formatHeure = 'HH:mm';
  static const String formatMontant = '#,##0 FCFA';
}