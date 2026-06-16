class UserModel {
  final String? id;
  final String nom;
  final String email;
  final String userType;
  final String status;
  final dynamic createdAt;
  final dynamic updatedAt;

  UserModel({
    this.id,
    required this.nom,
    required this.email,
    this.userType = 'joueur',
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'email': email,
      'user_type': userType,
      'status': status,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String?,
      nom: map['nom'] as String,
      email: map['email'] as String,
      userType: (map['user_type'] as String?) ?? 'joueur',
      status: (map['status'] as String?) ?? 'pending',
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  UserModel copyWith({
    String? id,
    String? nom,
    String? email,
    String? userType,
    String? status,
    dynamic createdAt,
    dynamic updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get roleLabel {
    switch (userType) {
      case 'admin': return 'Administrateur';
      case 'joueur': return 'Joueur';
      case 'entraineur': return 'Entraîneur';
      case 'club': return 'Club';
      default: return userType;
    }
  }
}
