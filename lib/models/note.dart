class Note {
  final int id;
  final int classeId;
  final int matiereId;
  final int trimestreId;
  final int anneeId;
  final int? inscriptionId;

  // Interrogations
  final double? interrogation1;
  final double? interrogation2;
  final double? interrogation3;
  final double? moyenneInterro;

  // Devoirs
  final double? devoir1;
  final double? devoir2;

  // Résultat
  final double? moyenneMatiere;
  final String? appreciation;

  // Relations éventuellement chargées
  final String? matiereNom;
  final String? trimestreNom;

  Note({
    required this.id,
    required this.classeId,
    required this.matiereId,
    required this.trimestreId,
    required this.anneeId,
    this.inscriptionId,
    this.interrogation1,
    this.interrogation2,
    this.interrogation3,
    this.moyenneInterro,
    this.devoir1,
    this.devoir2,
    this.moyenneMatiere,
    this.appreciation,
    this.matiereNom,
    this.trimestreNom,
  });

  /// Mention calculée côté Flutter
  String get mention {
    if (moyenneMatiere == null) return '-';
    if (moyenneMatiere! >= 16) return 'Très Bien';
    if (moyenneMatiere! >= 14) return 'Bien';
    if (moyenneMatiere! >= 12) return 'Assez Bien';
    if (moyenneMatiere! >= 10) return 'Passable';
    return 'Insuffisant';
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id:              json['id'],
      classeId:        json['classe_id'],
      matiereId:       json['matiere_id'],
      trimestreId:     json['trimestre_id'],
      anneeId:         json['annee_id'],
      inscriptionId:   json['inscription_id'],
      interrogation1:  _toDouble(json['interrogation1']),
      interrogation2:  _toDouble(json['interrogation2']),
      interrogation3:  _toDouble(json['interrogation3']),
      moyenneInterro:  _toDouble(json['moyenne_interro']),
      devoir1:         _toDouble(json['devoir1']),
      devoir2:         _toDouble(json['devoir2']),
      moyenneMatiere:  _toDouble(json['moyenne_matiere']),
      appreciation:    json['appreciation'],
      matiereNom:      json['matiere']?['nom'],
      trimestreNom:    json['trimestre']?['nom'],
    );
  }

  static double? _toDouble(dynamic val) =>
      val != null ? double.tryParse(val.toString()) : null;

  Map<String, dynamic> toJson() => {
    'id':              id,
    'classe_id':       classeId,
    'matiere_id':      matiereId,
    'trimestre_id':    trimestreId,
    'annee_id':        anneeId,
    'inscription_id':  inscriptionId,
    'interrogation1':  interrogation1,
    'interrogation2':  interrogation2,
    'interrogation3':  interrogation3,
    'moyenne_interro': moyenneInterro,
    'devoir1':         devoir1,
    'devoir2':         devoir2,
    'moyenne_matiere': moyenneMatiere,
    'appreciation':    appreciation,
  };
}