class Bulletin {
  final int id;
  final int eleveId;
  final int classeId;
  final int anneeId;
  final int trimestreId;
  final int? inscriptionId;

  final double? moyenneScientifique;
  final double? moyenneLitteraire;
  final double? moyenneTrimestrielle;
  final double? moyenneAnnuelle;
  final double? rangTrimestre;
  final double? rangAnnuel;

  // Relations éventuellement chargées
  final String? trimestreNom;
  final String? classeNom;

  Bulletin({
    required this.id,
    required this.eleveId,
    required this.classeId,
    required this.anneeId,
    required this.trimestreId,
    this.inscriptionId,
    this.moyenneScientifique,
    this.moyenneLitteraire,
    this.moyenneTrimestrielle,
    this.moyenneAnnuelle,
    this.rangTrimestre,
    this.rangAnnuel,
    this.trimestreNom,
    this.classeNom,
  });

  String get mention {
    if (moyenneTrimestrielle == null) return '-';
    if (moyenneTrimestrielle! >= 16) return 'Très Bien';
    if (moyenneTrimestrielle! >= 14) return 'Bien';
    if (moyenneTrimestrielle! >= 12) return 'Assez Bien';
    if (moyenneTrimestrielle! >= 10) return 'Passable';
    return 'Insuffisant';
  }

  factory Bulletin.fromJson(Map<String, dynamic> json) {
    return Bulletin(
      id:                    json['id'],
      eleveId:               json['eleve_id'],
      classeId:              json['classe_id'],
      anneeId:               json['annee_id'],
      trimestreId:           json['trimestre_id'],
      inscriptionId:         json['inscription_id'],
      moyenneScientifique:   _toDouble(json['moyenne_scientifique']),
      moyenneLitteraire:     _toDouble(json['moyenne_litteraire']),
      moyenneTrimestrielle:  _toDouble(json['moyenne_trimestrielle']),
      moyenneAnnuelle:       _toDouble(json['moyenne_annuelle']),
      rangTrimestre:         _toDouble(json['rang_trimestre']),
      rangAnnuel:            _toDouble(json['rang_annuel']),
      trimestreNom:          json['trimestre']?['nom'],
      classeNom:             json['classe']?['nom'],
    );
  }

  static double? _toDouble(dynamic val) =>
      val != null ? double.tryParse(val.toString()) : null;

  Map<String, dynamic> toJson() => {
    'id':                    id,
    'eleve_id':              eleveId,
    'classe_id':             classeId,
    'annee_id':              anneeId,
    'trimestre_id':          trimestreId,
    'inscription_id':        inscriptionId,
    'moyenne_scientifique':  moyenneScientifique,
    'moyenne_litteraire':    moyenneLitteraire,
    'moyenne_trimestrielle': moyenneTrimestrielle,
    'moyenne_annuelle':      moyenneAnnuelle,
    'rang_trimestre':        rangTrimestre,
    'rang_annuel':           rangAnnuel,
  };
}