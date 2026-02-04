import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'auth_service.dart';

class FCMService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final AuthService _authService = AuthService();

  // Initialiser FCM
  Future<void> initialize() async {
    // Demander la permission pour les notifications
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Permission accordée pour les notifications');
      
      // Récupérer le token FCM
      String? token = await _fcm.getToken();
      if (token != null) {
        print('Token FCM: $token');
        
        // Mettre à jour le token dans Firestore
        String? uid = _authService.currentUser?.uid;
        if (uid != null) {
          await _authService.updateFcmToken(uid, token);
        }
      }

      // Écouter les changements de token
      _fcm.onTokenRefresh.listen((newToken) async {
        print('Nouveau token FCM: $newToken');
        String? uid = _authService.currentUser?.uid;
        if (uid != null) {
          await _authService.updateFcmToken(uid, newToken);
        }
      });

      // Initialiser les notifications locales
      await _initializeLocalNotifications();

      // Configurer les handlers de messages
      _setupMessageHandlers();
    } else {
      print('Permission refusée pour les notifications');
    }
  }

  // Initialiser les notifications locales
  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Gérer le clic sur la notification
        _handleNotificationClick(response.payload);
      },
    );
  }

  // Configurer les handlers de messages
  void _setupMessageHandlers() {
    // Message reçu en foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Message reçu en foreground: ${message.notification?.title}');
      
      if (message.notification != null) {
        _showLocalNotification(message);
      }
    });

    // Message cliqué en background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification cliquée en background: ${message.notification?.title}');
      _handleNotificationClick(message.data.toString());
    });

    // Vérifier si l'app a été ouverte depuis une notification
    _fcm.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('App ouverte depuis une notification: ${message.notification?.title}');
        _handleNotificationClick(message.data.toString());
      }
    });
  }

  // Afficher une notification locale
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'legrandprof_channel', // Channel ID
      'LeGrandProf', // Channel name
      channelDescription: 'Notifications de LeGrandProf',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      notificationDetails,
      payload: message.data.toString(),
    );
  }

  // Gérer le clic sur une notification
  void _handleNotificationClick(String? payload) {
    if (payload == null) return;
    
    print('Notification cliquée avec payload: $payload');
    
    // TODO: Implémenter la navigation selon le type de notification
    // Exemple: naviguer vers la page appropriée selon message.data['type']
  }

  // S'abonner à un topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _fcm.subscribeToTopic(topic);
      print('Abonné au topic: $topic');
    } catch (e) {
      print('Erreur lors de l\'abonnement au topic: $e');
    }
  }

  // Se désabonner d'un topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _fcm.unsubscribeFromTopic(topic);
      print('Désabonné du topic: $topic');
    } catch (e) {
      print('Erreur lors du désabonnement du topic: $e');
    }
  }

  // Récupérer le token FCM
  Future<String?> getToken() async {
    return await _fcm.getToken();
  }
}

// Handler pour les messages en background (doit être une fonction top-level)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Message reçu en background: ${message.notification?.title}');
}