// Liste des villes du Cameroun
class CameroonCities {
  static const List<String> cities = [
    'Yaoundé',
    'Douala',
    'Bafoussam',
    'Bamenda',
    'Garoua',
    'Maroua',
    'Kribi',
    'Buea',
    'Limbe',
    'Ebolowa',
    'Kousseri',
    'Nkongsamba',
    'Foumban',
    'Dschang',
    'Bafang',
    'Mbalmayo',
    'Bertoua',
    'Edea',
    'Kumba',
    'Sangmélima',
    'Ngaoundéré',
    'Bafia',
    'Foumbot',
    'Loum',
    'Mbouda',
    'Obala',
    'Melong',
    'Tiko',
    'Bangangté',
    'Wum',
    'Kribi',
    'Mamfe',
    'Nkambe',
    'Kumbo',
    'Fontem',
    'Bamessing',
    'Bali',
    'Bamunka',
    'Bamessing',
    'Bamenda',
  ];

  // Retourne la liste triée et sans doublons
  static List<String> getSortedCities() {
    final uniqueCities = cities.toSet().toList();
    uniqueCities.sort();
    return uniqueCities;
  }
}

