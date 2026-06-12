class UtilisateurModel {
  final int     id;
  final String  nom;
  final String? prenom;
  final String  email;
  final String? role;
  final String? telephone;
  final String? photo;

  const UtilisateurModel({
    required this.id,
    required this.nom,
    this.prenom,
    required this.email,
    this.role,
    this.telephone,
    this.photo,
  });

  String get nomComplet => '${prenom ?? ''} $nom'.trim();

  String get roleLabel {
    return switch (role) {
      'admin'       => 'Administrateur',
      'directeur'   => 'Directeur',
      'censeur'     => 'Censeur',
      'secretaire'  => 'Secrétaire',
      'enseignant'  => 'Enseignant',
      'parent'      => 'Parent',
      'comptable'   => 'Comptable',
      'surveillant' => 'Surveillant',
      _             => 'Inconnu',
    };
  }

  factory UtilisateurModel.fromJson(Map<String, dynamic> json) =>
      UtilisateurModel(
        id:        json['id'],
        nom:       json['nom'] ?? '',
        prenom:    json['prenom'],
        email:     json['email'] ?? '',
        role:      json['role'],
        telephone: json['telephone'],
        photo:     json['photo'],
      );
}
