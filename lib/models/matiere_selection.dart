class MatiereSelection {
  final String nom;
  int nombreHeures;
  int nombreSeances;

  MatiereSelection({
    required this.nom,
    this.nombreHeures = 1,
    this.nombreSeances = 1,
  });

  // Validation
  bool get isValid => nombreSeances >= 1 && nombreHeures >= 1;

  // Calcul du total d'heures par semaine
  double get heuresParSemaine => nombreHeures * nombreSeances.toDouble();

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'nombreHeures': nombreHeures,
      'nombreSeances': nombreSeances,
    };
  }

  factory MatiereSelection.fromJson(Map<String, dynamic> json) {
    return MatiereSelection(
      nom: json['nom'] as String,
      nombreHeures: json['nombreHeures'] as int? ?? 1,
      nombreSeances: json['nombreSeances'] as int? ?? 1,
    );
  }

  MatiereSelection copyWith({
    String? nom,
    int? nombreHeures,
    int? nombreSeances,
  }) {
    return MatiereSelection(
      nom: nom ?? this.nom,
      nombreHeures: nombreHeures ?? this.nombreHeures,
      nombreSeances: nombreSeances ?? this.nombreSeances,
    );
  }
}
