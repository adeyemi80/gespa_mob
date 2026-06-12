class Enfant {
  final int id;
  final String nom;
  final String prenom;
  final String matricule;
  final String sexe;
  final String statut;
  final String? dateNaissance;
  final String? lieuNaissance;
  final String? nationalite;
  final String? photo;
  final String? numeducmaster;
  final int? numeroOrdre;
  final int classeId;
  final int anneeId;
  final int? parenId;

  Enfant({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.matricule,
    required this.sexe,
    required this.statut,
    this.dateNaissance,
    this.lieuNaissance,
    this.nationalite,
    this.photo,
    this.numeducmaster,
    this.numeroOrdre,
    required this.classeId,
    required this.anneeId,
    this.parenId,
  });

  String get nomComplet => '$prenom $nom';

  factory Enfant.fromJson(Map<String, dynamic> json) {
    return Enfant(
      id:             json['id'],
      nom:            json['nom'],
      prenom:         json['prenom'],
      matricule:      json['matricule'],
      sexe:           json['sexe'],
      statut:         json['statut'],
      dateNaissance:  json['date_naissance'],
      lieuNaissance:  json['lieu_naissance'],
      nationalite:    json['nationalite'],
      photo:          json['photo'],
      numeducmaster:  json['numeducmaster'],
      numeroOrdre:    json['numero_ordre'],
      classeId:       json['classe_id'],
      anneeId:        json['annee_id'],
      parenId:        json['paren_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id':             id,
    'nom':            nom,
    'prenom':         prenom,
    'matricule':      matricule,
    'sexe':           sexe,
    'statut':         statut,
    'date_naissance': dateNaissance,
    'lieu_naissance': lieuNaissance,
    'nationalite':    nationalite,
    'photo':          photo,
    'numeducmaster':  numeducmaster,
    'numero_ordre':   numeroOrdre,
    'classe_id':      classeId,
    'annee_id':       anneeId,
    'paren_id':       parenId,
  };
}