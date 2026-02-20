import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Services
import 'services/auth_service.dart';
import 'services/messaging_service.dart'; // 🆕 Service de messagerie
import 'services/paiement_service.dart'; // 🆕 Service de paiement

// Configuration Firestore
import 'config/init_firestore_data.dart';
import 'config/init_admin.dart'; // 🆕 Script d'initialisation admin

// Écrans de base
import 'screens/splash_screen.dart';
import 'screens/profile_selection_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';

// Écrans Parent/Famille
import 'screens/famille/parent_find_teacher_flow.dart';
import 'screens/famille/mes_enfants_screen.dart';
import 'screens/famille/messages_parent_screen_improved.dart'; // 🆕 Nouveau système de messagerie
import 'screens/famille/parent_profile_complete.dart';
import 'screens/famille/parent_home_screen_new.dart'; // ParentHomeScreenRealData
import 'screens/famille/parent_profile_screen.dart';
import 'screens/famille/parent_teacher_profile_screen.dart' as TeacherProfile;

// 🆕 NOUVEAUX ÉCRANS - Demandes
import 'screens/famille/mes_demandes_screen.dart';
import 'screens/famille/demande_detail_screen.dart';

// Nouvelles interfaces
import 'screens/famille/student_behavior_screen.dart';
import 'screens/famille/course_reports_screen.dart';
import 'screens/famille/teacher_search_screen.dart';
import 'screens/famille/payments_screen.dart'; // 🆕 Écran de paiements
import 'screens/famille/recharge_screen_complete.dart'; // 🆕 Nouveau système de recharge

// Écrans Recherche & Demandes
import 'recherche&demandes/demande_cours_screen.dart';
import 'recherche&demandes/recherche_prof_screen.dart';

// Écrans Professeur - Base
import 'screens/professeur/prof_home_screen.dart';
import 'screens/professeur/missions_prof_screen.dart';
import 'screens/professeur/teacher_demands_list_screen.dart';
import 'screens/professeur/accepted_demands_screen.dart';
import 'screens/professeur/propositions_screen.dart';
import 'screens/professeur/declarer_seance_screen.dart';
import 'screens/professeur/remuneration_screen.dart';
import 'screens/professeur/notes_avis_screen.dart';
import 'screens/professeur/ressources_screen.dart';

// Écrans Professeur - Système missions
import 'screens/professeur/mission_detail_screen.dart' as MissionDetail;
import 'screens/professeur/messages_screen.dart' as ProfMessages;
import 'screens/professeur/chat_screen.dart' as ProfChat;
import 'screens/professeur/programme_cours_screen.dart';
import 'screens/professeur/rapports_screen.dart';
import 'screens/professeur/declarer_cours_screen.dart';

// Écrans Professeur - Profil et évaluation
import 'screens/professeur/ma_paie_screen.dart';
import 'screens/professeur/transaction_detail_screen.dart';
import 'screens/professeur/modifier_profil_screen.dart';
import 'screens/professeur/matieres_enseignees_screen.dart';
import 'screens/professeur/matiere_detail_screen.dart';
import 'screens/professeur/evaluation_screen.dart';

// Écrans Professeur - Nouveaux
import 'screens/professeur/rapport_seance_screen.dart';
import 'screens/professeur/programme_cours_form_screen.dart';
import 'screens/professeur/date_premier_cours_screen.dart';

// Écrans Admin
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_panel_screen.dart';
import 'screens/admin/gestion_utilisateurs_screen.dart';
import 'screens/admin/gestion_demandes_screen.dart';
import 'screens/admin/gestion_missions_screen.dart';
import 'screens/admin/gestion_finance_screen.dart';
import 'screens/admin/attribution_prof_screen.dart';

// 🆕 Helpers
import 'helpers/conversation_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // 🧪 Décommentez pour initialiser les données (UNE SEULE FOIS)
  // print('🔥 Initialisation des données Firestore...');
  // await runFirestoreInit();
  // print('✅ Initialisation terminée !');
  
  // 🔐 INITIALISATION SUPERADMIN - EXÉCUTER UNE SEULE FOIS PUIS COMMENTER !
  // print('🔐 Création du compte superadmin...');
  // await AdminInitializer.createSuperAdmin();
  // print('✅ Superadmin créé ! Email: superadmin@legrandprof.com | Mot de passe: 123456789');
  
  runApp(const LeGrandProfApp());
}

class LeGrandProfApp extends StatelessWidget {
  const LeGrandProfApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        // 🆕 Service de messagerie disponible partout
        Provider<MessagingService>(
          create: (_) => MessagingService(),
        ),
        // 🆕 Service de paiement disponible partout
        Provider<PaiementService>(
          create: (_) => PaiementService(),
        ),
        // 🆕 Helper pour les conversations
        Provider<ConversationHelper>(
          create: (_) => ConversationHelper(),
        ),
      ],
      child: MaterialApp(
        title: 'LeGrandProf',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('fr', 'FR'),
        ],
        locale: const Locale('fr', 'FR'),
        theme: ThemeData(
          primarySwatch: Colors.purple,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF7C3AED),
            primary: const Color(0xFF7C3AED),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F5F7),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
        ),
        initialRoute: '/',
        routes: _buildRoutes(),
        onGenerateRoute: _generateRoute,
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => Scaffold(
              appBar: AppBar(
                title: const Text('Page non trouvée'),
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      'Route ${settings.name} non trouvée',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
                      child: const Text('Retour à l\'accueil'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      '/': (context) => SplashScreen(),
      '/profile-selection': (context) => ProfileSelectionScreen(),
      '/login': (context) => LoginScreen(role: 'parent'),
      '/signup': (context) => SignupScreen(role: 'parent'),
      
      '/parent': (context) => ParentHomeScreenRealData(),
      '/parent/home': (context) => ParentHomeScreenRealData(),
      '/parent/mes-enfants': (context) => MesEnfantsScreen(),
      // 🆕 Nouveau système de messagerie
      '/parent/messages': (context) => MessagesParentScreenImproved(),
      '/parent/profil': (context) => ParentProfileScreen(),
      '/parent/profil-complete': (context) => ParentProfileCompleteScreen(),
      '/parent/recherche': (context) => TeacherSearchScreen(),
      '/parent/recherche-prof': (context) => TeacherSearchScreen(),
      '/teacher-search': (context) => TeacherSearchScreen(),
      
      // 🆕 Routes Demandes
      '/parent/mes-demandes': (context) => MesDemandesScreen(),
      
      // 🆕 Routes Paiements
      '/parent/payments': (context) => const PaymentsScreen(),
      
      '/parent/demande-cours-old': (context) => DemandeCoursScreen(),
      '/recherche-prof-old': (context) => RechercheProfScreen(),
      
      '/prof': (context) => ProfHomeScreen(),
      '/prof/missions': (context) => MissionsProfScreen(),
      '/prof/messages': (context) => ProfMessages.MessagesScreen(),
      '/prof/propositions': (context) => PropositionsScreen(),
      '/prof/demands-list': (context) => TeacherDemandsListScreen(),
      '/prof/accepted-demands': (context) => AcceptedDemandsScreen(),
      '/prof/modifier-profil': (context) => ModifierProfilScreen(
            fieldKey: 'prenom',
            label: 'Prénom',
            initialValue: '',
          ),
      '/prof/matieres': (context) => MatieresEnseigneesScreen(),
      '/prof/notes-avis': (context) => NotesAvisScreen(),
      '/prof/remuneration': (context) => RemunerationScreen(),
      '/prof/declarer-seance': (context) => DeclarerSeanceScreen(),
      '/prof/rapport-seance': (context) => const DeclarerSeanceScreen(),
      '/prof/programme-cours': (context) => ProgrammeCoursFormScreen(),
      '/prof/date-premier-cours': (context) => DatePremierCoursScreen(),
      '/prof/ressources': (context) => RessourcesScreen(),
      
      '/admin': (context) => AdminDashboardScreen(),
      '/admin/panel': (context) => AdminPanelScreen(),
      '/admin/utilisateurs': (context) => GestionUtilisateursScreen(),
      '/admin/demandes': (context) => GestionDemandesScreen(),
      '/admin/missions': (context) => GestionMissionsScreen(),
      '/admin/finance': (context) => GestionFinanceScreen(),
    };
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    // Route pour la connexion avec arguments
    if (settings.name == '/login') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => LoginScreen(
          role: args?['role'] ?? 'parent',
        ),
      );
    }
    
    // Route pour l'inscription avec arguments
    if (settings.name == '/signup') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => SignupScreen(
          role: args?['role'] ?? 'parent',
        ),
      );
    }
    
    // 🆕 Route pour le détail d'une demande
    if (settings.name == '/parent/demande-detail') {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args != null && args['demandeId'] != null) {
        return MaterialPageRoute(
          builder: (context) => DemandeDetailScreen(
            demandeId: args['demandeId'],
          ),
        );
      }
    }
    
    // 🆕 Route pour le chat amélioré
    if (settings.name == '/parent/chat') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => ParentChatScreenImproved(
            conversationId: args['conversationId'] ?? '',
            teacherName: args['teacherName'] ?? 'Professeur',
            teacherRole: args['teacherRole'] ?? 'Matière',
            teacherId: args['teacherId'] ?? '',
            studentName: args['studentName'] ?? 'Élève',
          ),
        );
      }
    }
    
    if (settings.name == '/parent/profil-prof') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => TeacherProfile.ParentTeacherProfileScreen(
            teacherId: args['teacherId'] ?? '1',
            teacherName: args['teacherName'] ?? 'Professeur',
            teacherAge: args['teacherAge'] ?? '30 ans',
            subject: args['subject'] ?? 'Matière',
            photoUrl: args['photoUrl'] ?? '',
          ),
        );
      }
    }
    
    if (settings.name == '/parent/comportement-eleve' || settings.name == '/student-behavior') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => StudentBehaviorScreen(
            studentName: args['childName'] ?? args['studentName'] ?? 'Élève',
            studentClass: args['class'] ?? args['studentClass'] ?? 'Classe',
            subject: args['subject'] ?? 'Matière',
          ),
        );
      }
      
      return MaterialPageRoute(
        builder: (context) => StudentBehaviorScreen(
          studentName: 'Élève',
          studentClass: 'Classe',
          subject: 'Matière',
        ),
      );
    }
    
    if (settings.name == '/parent/disponibilites') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => AvailabilitySelectionScreen(
            studentName: args['studentName'] ?? 'Élève',
          ),
        );
      }
      
      return MaterialPageRoute(
        builder: (context) => AvailabilitySelectionScreen(
          studentName: 'Élève',
        ),
      );
    }
    
    if (settings.name == '/parent/confirmation-demande') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => RequestConfirmationScreen(
            parentName: args['parentName'] ?? 'Parent',
            studentName: args['studentName'] ?? 'Élève',
            eleveId: args['eleveId'],
            eleveClasse: args['eleveClasse'],
            matiere: args['matiere'],
            frequence: args['frequence'],
            dateDebut: args['dateDebut'],
            lieu: args['lieu'],
            montant: args['montant'],
            disponibilites: args['disponibilites'],
          ),
        );
      }
      
      return MaterialPageRoute(
        builder: (context) => RequestConfirmationScreen(
          parentName: 'Parent',
          studentName: 'Élève',
        ),
      );
    }
    
    if (settings.name == '/parent/rapports') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => CourseReportsScreen(
            studentName: args['studentName'] ?? 'Élève',
            studentClass: args['studentClass'] ?? 'Classe',
            subject: args['subject'] ?? 'Matière',
          ),
        );
      }
      
      return MaterialPageRoute(
        builder: (context) => CourseReportsScreen(
          studentName: 'Élève',
          studentClass: 'Classe',
          subject: 'Matière',
        ),
      );
    }
    
    if (settings.name == '/parent/validation-rapport') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null && args['seanceId'] != null) {
        return MaterialPageRoute(
          builder: (context) => ReportValidationScreen(
            seanceId: args['seanceId'],
            dateLabel: args['dateLabel'] ?? '',
            duree: args['duree'] ?? '',
            rapport: args['rapport'] ?? '',
          ),
        );
      }
    }
    
    // 🆕 Route pour le nouveau système de recharge complet
    if (settings.name == '/parent/recharge' || settings.name == '/parent/recharge-complete') {
      final args = settings.arguments as Map<String, dynamic>?;
      
      if (args != null) {
        return MaterialPageRoute(
          builder: (context) => RechargeScreenComplete(
            eleveId: args['eleveId'] ?? '',
            eleveNom: args['eleveNom'] ?? args['childName'] ?? 'Élève',
            eleveClasse: args['eleveClasse'] ?? args['childInfo'] ?? 'Classe',
          ),
        );
      }
      
      return MaterialPageRoute(
        builder: (context) => RechargeScreenComplete(
          eleveId: '',
          eleveNom: 'Élève',
          eleveClasse: 'Classe',
        ),
      );
    }
    
    if (settings.name == '/prof/mission-detail') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => MissionDetail.MissionDetailScreen(
          mission: args?['mission'] ?? {},
        ),
      );
    }
    
    if (settings.name == '/prof/chat') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => ProfChat.ChatScreen(
          conversation: args?['conversation'],
        ),
      );
    }
    
    if (settings.name == '/prof/matiere-detail') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => MatiereDetailScreen(
          matiere: args?['matiere'] ?? {},
        ),
      );
    }
    
    if (settings.name == '/prof/evaluation') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => EvaluationScreen(
          matiere: args?['matiere'] ?? 'Matière',
          cycle: args?['cycle'] ?? 'Secondaire',
          niveau: args?['niveau'] ?? '',
        ),
      );
    }
    
    if (settings.name == '/prof/ma-paie') {
      return MaterialPageRoute(
        builder: (context) => MaPaieScreen(),
      );
    }
    
    if (settings.name == '/admin/attribution-prof') {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (context) => AttributionProfScreen(
          demande: args?['demande'],
        ),
      );
    }
    
    return null;
  }
}