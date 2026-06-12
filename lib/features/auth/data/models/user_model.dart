class UserModel {
  final int    id;
  final String nom;
  final String prenom;
  final String email;
  final String role;
  final String? photo;

  const UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    this.photo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:     json['id'],
    nom:    json['nom']    ?? '',
    prenom: json['prenom'] ?? '',
    email:  json['email']  ?? '',
    role:   json['role']   ?? 'parent',
    photo:  json['photo'],
  );

  String get nomComplet => '$prenom $nom';

  Map<String, dynamic> toJson() => {
    'id':     id,
    'nom':    nom,
    'prenom': prenom,
    'email':  email,
    'role':   role,
    'photo':  photo,
  };
}