import 'package:cloud_firestore/cloud_firestore.dart';

/// Test simple pour vérifier que Firestore fonctionne
Future<void> testFirestoreConnection() async {
  print('🧪 Test de connexion Firestore...');
  
  try {
    final firestore = FirebaseFirestore.instance;
    
    // Test 1 : Créer un document simple
    print('📝 Test 1 : Création d\'un document test...');
    await firestore.collection('test').doc('test1').set({
      'message': 'Hello Firestore',
      'timestamp': FieldValue.serverTimestamp(),
    });
    print('✅ Document test créé avec succès !');
    
    // Test 2 : Lire le document
    print('📖 Test 2 : Lecture du document...');
    final doc = await firestore.collection('test').doc('test1').get();
    if (doc.exists) {
      print('✅ Document lu avec succès : ${doc.data()}');
    }
    
    // Test 3 : Créer une matière simple
    print('📚 Test 3 : Création d\'une matière...');
    await firestore.collection('matieres').doc('test-math').set({
      'nom': 'Mathématiques Test',
      'code': 'MATH',
      'actif': true,
    });
    print('✅ Matière test créée avec succès !');
    
    print('🎉 Tous les tests réussis !');
    
  } catch (e, stackTrace) {
    print('❌ Erreur lors des tests : $e');
    print('Stack trace : $stackTrace');
    rethrow;
  }
}