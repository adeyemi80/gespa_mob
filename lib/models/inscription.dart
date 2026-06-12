class Inscription {
  final int id;
  final int classeId;
  final int anneeId;
  final int? eleveId;
  final int? noteId;
  final int? ancienneClasseId;
  final String? decision;
  final String? dateInscription;
  final double? moyenneAnnuelle;
  final bool passageAuto;

  Inscription({
    required this.id,
    required this.classeId,
    required this.anneeId,
    this.eleveId,
    this.noteId,
    this.ancienneClasseId,
    this.decision,
    this.dateInscription,
    this.moyenneAnnuelle,
    required this.passageAuto,
  });

  factory Inscription.fromJson(Map<String, dynamic> json) {
    return Inscription(
      id:               json['id'],
      classeId:         json['classe_id'],
      anneeId:          json['annee_id'],
      eleveId:          json['eleve_id'],
      noteId:           json['note_id'],
      ancienneClasseId: json['ancienne_classe_id'],
      decision:         json['decision'],
      dateInscription:  json['date_inscription'],
      moyenneAnnuelle:  json['moyenne_annuelle'] != null
                          ? double.tryParse(json['moyenne_annuelle'].toString())
                          : null,
      passageAuto:      json['passage_auto'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':                 id,
    'classe_id':          classeId,
    'annee_id':           anneeId,
    'eleve_id':           eleveId,
    'note_id':            noteId,
    'ancienne_classe_id': ancienneClasseId,
    'decision':           decision,
    'date_inscription':   dateInscription,
    'moyenne_annuelle':   moyenneAnnuelle,
    'passage_auto':       passageAuto,
  };
}