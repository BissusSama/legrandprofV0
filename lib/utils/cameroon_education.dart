// Classes et matières de l'enseignement au Cameroun

class CameroonEducation {
  // Classes du premier cycle
  static const List<String> premierCycle = [
    '6ème',
    '5ème',
    '4ème',
    '3ème',
  ];

  // Classes du second cycle - Enseignement général
  static const List<String> secondCycleGeneral = [
    '2nde A',
    '2nde C',
    '1ère A',
    '1ère C',
    '1ère D',
    'Terminale A',
    'Terminale C',
    'Terminale D',
  ];

  // Toutes les classes
  static List<String> get toutesLesClasses {
    return [...premierCycle, ...secondCycleGeneral];
  }

  // Matières par classe
  static List<String> getMatieresPourClasse(String classe) {
    if (premierCycle.contains(classe)) {
      return matieresPremierCycle;
    } else if (classe.contains('A')) {
      return matieresSerieA;
    } else if (classe.contains('C')) {
      return matieresSerieC;
    } else if (classe.contains('D')) {
      return matieresSerieD;
    }
    return matieresCommunes;
  }

  // Matières communes à toutes les classes
  static const List<String> matieresCommunes = [
    'Mathématiques',
    'Français',
    'Anglais',
    'Histoire-Géographie',
    'Éducation Civique et Morale',
    'Éducation Physique et Sportive',
  ];

  // Matières du premier cycle
  static const List<String> matieresPremierCycle = [
    'Mathématiques',
    'Français',
    'Anglais',
    'Histoire-Géographie',
    'Sciences de la Vie et de la Terre (SVT)',
    'Physique-Chimie',
    'Physique',
    'Chimie',
    'Éducation Civique et Morale',
    'Informatique',
    'Éducation Physique et Sportive',
    'Arts Plastiques',
    'Musique',
  ];

  // Matières Série A (Littéraire)
  static const List<String> matieresSerieA = [
    'Français',
    'Philosophie',
    'Histoire-Géographie',
    'Anglais',
    'Espagnol',
    'Allemand',
    'Littérature',
    'Mathématiques',
    'Économie',
    'Éducation Civique et Morale',
    'Informatique',
    'Éducation Physique et Sportive',
  ];

  // Matières Série C (Scientifique - Maths et Physique)
  static const List<String> matieresSerieC = [
    'Mathématiques',
    'Physique-Chimie',
    'Physique',
    'Chimie',
    'Sciences de la Vie et de la Terre (SVT)',
    'Français',
    'Anglais',
    'Philosophie',
    'Histoire-Géographie',
    'Informatique',
    'Éducation Physique et Sportive',
  ];

  // Matières Série D (Scientifique - Biologie)
  static const List<String> matieresSerieD = [
    'Sciences de la Vie et de la Terre (SVT)',
    'Mathématiques',
    'Physique-Chimie',
    'Physique',
    'Chimie',
    'Français',
    'Anglais',
    'Philosophie',
    'Histoire-Géographie',
    'Informatique',
    'Éducation Physique et Sportive',
  ];

  // Toutes les matières (sans doublons)
  static List<String> get toutesLesMatieres {
    final Set<String> matieres = {};
    matieres.addAll(matieresPremierCycle);
    matieres.addAll(matieresSerieA);
    matieres.addAll(matieresSerieC);
    matieres.addAll(matieresSerieD);
    return matieres.toList()..sort();
  }
}
