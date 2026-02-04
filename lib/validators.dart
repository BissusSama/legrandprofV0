import 'constants.dart';

class Validators {
  // ==================== EMAIL ====================
  
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre email';
    }
    
    if (!AppConstants.emailRegex.hasMatch(value)) {
      return 'Adresse email invalide';
    }
    
    return null;
  }
  
  // ==================== MOT DE PASSE ====================
  
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre mot de passe';
    }
    
    if (value.length < AppConstants.passwordMinLength) {
      return 'Le mot de passe doit contenir au moins ${AppConstants.passwordMinLength} caractères';
    }
    
    return null;
  }
  
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Veuillez confirmer votre mot de passe';
    }
    
    if (value != password) {
      return 'Les mots de passe ne correspondent pas';
    }
    
    return null;
  }
  
  // ==================== TÉLÉPHONE ====================
  
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre numéro de téléphone';
    }
    
    // Nettoyer le numéro (enlever espaces et tirets)
    String cleaned = value.replaceAll(RegExp(r'[\s-]'), '');
    
    // Vérifier le format camerounais
    if (!AppConstants.phoneRegex.hasMatch(cleaned)) {
      return 'Numéro de téléphone invalide (ex: +237 6XX XXX XXX)';
    }
    
    return null;
  }
  
  static String formatPhoneNumber(String phone) {
    // Nettoyer
    String cleaned = phone.replaceAll(RegExp(r'[\s-+]'), '');
    
    // Si commence par 237, enlever
    if (cleaned.startsWith('237')) {
      cleaned = cleaned.substring(3);
    }
    
    // Formater : 6XX XXX XXX
    if (cleaned.length == 9) {
      return '${cleaned.substring(0, 3)} ${cleaned.substring(3, 6)} ${cleaned.substring(6)}';
    }
    
    return phone;
  }
  
  // ==================== NOM & PRÉNOM ====================
  
  static String? validateName(String? value, {String fieldName = 'nom'}) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre $fieldName';
    }
    
    if (value.length < 2) {
      return 'Le $fieldName doit contenir au moins 2 caractères';
    }
    
    // Vérifier que c'est bien des lettres (avec accents)
    if (!RegExp(r'^[a-zA-ZÀ-ÿ\s\-]+$').hasMatch(value)) {
      return 'Le $fieldName ne peut contenir que des lettres';
    }
    
    return null;
  }
  
  // ==================== MONTANT ====================
  
  static String? validateMontant(String? value, {double? min, double? max}) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un montant';
    }
    
    double? montant = double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), ''));
    
    if (montant == null) {
      return 'Montant invalide';
    }
    
    if (min != null && montant < min) {
      return 'Le montant minimum est de $min FCFA';
    }
    
    if (max != null && montant > max) {
      return 'Le montant maximum est de $max FCFA';
    }
    
    return null;
  }
  
  static String formatMontant(double montant) {
    return '${montant.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    )} FCFA';
  }
  
  // ==================== DATE ====================
  
  static String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez sélectionner une date';
    }
    
    // Vérifier format JJ/MM/AAAA
    if (!RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(value)) {
      return 'Format de date invalide (JJ/MM/AAAA)';
    }
    
    return null;
  }
  
  static String? validateDateNaissance(DateTime? date) {
    if (date == null) {
      return 'Veuillez sélectionner une date de naissance';
    }
    
    // Vérifier que la personne a au moins 3 ans
    DateTime now = DateTime.now();
    int age = now.year - date.year;
    if (now.month < date.month || (now.month == date.month && now.day < date.day)) {
      age--;
    }
    
    if (age < 3) {
      return 'L\'élève doit avoir au moins 3 ans';
    }
    
    if (age > 25) {
      return 'Veuillez vérifier la date de naissance';
    }
    
    return null;
  }
  
  // ==================== DURÉE ====================
  
  static String? validateDuree(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez sélectionner une durée';
    }
    
    // Extraire les minutes (ex: "1 heure 30 minutes" -> 90)
    int? minutes = _extractMinutesFromDuree(value);
    
    if (minutes == null) {
      return 'Durée invalide';
    }
    
    if (minutes < AppConstants.dureeCoursMini) {
      return 'La durée minimale est de ${AppConstants.dureeCoursMini} minutes';
    }
    
    if (minutes > AppConstants.dureeCoursMaxi) {
      return 'La durée maximale est de ${AppConstants.dureeCoursMaxi} minutes';
    }
    
    return null;
  }
  
  static int? _extractMinutesFromDuree(String duree) {
    // Ex: "1 heure 30 minutes" ou "2 heures" ou "30 minutes"
    int minutes = 0;
    
    // Chercher les heures
    RegExp heuresRegex = RegExp(r'(\d+)\s*heure');
    Match? heuresMatch = heuresRegex.firstMatch(duree);
    if (heuresMatch != null) {
      minutes += int.parse(heuresMatch.group(1)!) * 60;
    }
    
    // Chercher les minutes
    RegExp minutesRegex = RegExp(r'(\d+)\s*minute');
    Match? minutesMatch = minutesRegex.firstMatch(duree);
    if (minutesMatch != null) {
      minutes += int.parse(minutesMatch.group(1)!);
    }
    
    return minutes > 0 ? minutes : null;
  }
  
  // ==================== TEXTE LIBRE ====================
  
  static String? validateText(String? value, {
    String fieldName = 'champ',
    int minLength = 1,
    int? maxLength,
  }) {
    if (value == null || value.isEmpty) {
      return 'Veuillez remplir ce $fieldName';
    }
    
    if (value.length < minLength) {
      return 'Le $fieldName doit contenir au moins $minLength caractères';
    }
    
    if (maxLength != null && value.length > maxLength) {
      return 'Le $fieldName ne peut pas dépasser $maxLength caractères';
    }
    
    return null;
  }
  
  // ==================== RAPPORT / COMMENTAIRE ====================
  
  static String? validateRapport(String? value) {
    return validateText(
      value,
      fieldName: 'rapport',
      minLength: 50,
      maxLength: 2000,
    );
  }
  
  static String? validateCommentaire(String? value) {
    return validateText(
      value,
      fieldName: 'commentaire',
      minLength: 10,
      maxLength: 500,
    );
  }
  
  // ==================== CNI ====================
  
  static String? validateCNI(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre numéro de CNI';
    }
    
    // Format CNI camerounaise: 8 chiffres - code - date
    // Ex: 12345678-CE06-13/05/2022
    if (!RegExp(r'^\d{8}-[A-Z]{2}\d{2}-\d{2}/\d{2}/\d{4}$').hasMatch(value)) {
      return 'Format CNI invalide (ex: 12345678-CE06-13/05/2022)';
    }
    
    return null;
  }
  
  // ==================== SÉLECTION MULTIPLE ====================
  
  static String? validateMultipleSelection(
    List<dynamic>? values, {
    int minSelection = 1,
    String fieldName = 'éléments',
  }) {
    if (values == null || values.isEmpty) {
      return 'Veuillez sélectionner au moins $minSelection $fieldName';
    }
    
    if (values.length < minSelection) {
      return 'Veuillez sélectionner au moins $minSelection $fieldName';
    }
    
    return null;
  }
  
  // ==================== NOTE ====================
  
  static String? validateNote(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer une note';
    }
    
    double? note = double.tryParse(value);
    
    if (note == null) {
      return 'Note invalide';
    }
    
    if (note < 0 || note > 20) {
      return 'La note doit être entre 0 et 20';
    }
    
    return null;
  }
  
  // ==================== HELPERS ====================
  
  // Vérifier si une chaîne est vide ou null
  static bool isEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }
  
  // Nettoyer un texte (enlever espaces inutiles)
  static String cleanText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
  
  // Capitaliser la première lettre
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
  
  // Capitaliser chaque mot
  static String capitalizeWords(String text) {
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }
}