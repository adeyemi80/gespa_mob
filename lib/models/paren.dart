class Paren {
  final int id;
  final String? nomParent;
  final String? prenomParent;
  final String? telephoneParent;
  final String? adresseParent;
  final int? userId;

  Paren({
    required this.id,
    this.nomParent,
    this.prenomParent,
    this.telephoneParent,
    this.adresseParent,
    this.userId,
  });

  String get nomComplet => '$prenomParent $nomParent';

  factory Paren.fromJson(Map<String, dynamic> json) {
    return Paren(
      id:               json['id'],
      nomParent:        json['nom_parent'],
      prenomParent:     json['prenom_parent'],
      telephoneParent:  json['telephone_parent'],
      adresseParent:    json['adresse_parent'],
      userId:           json['user_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id':               id,
    'nom_parent':       nomParent,
    'prenom_parent':    prenomParent,
    'telephone_parent': telephoneParent,
    'adresse_parent':   adresseParent,
    'user_id':          userId,
  };
}