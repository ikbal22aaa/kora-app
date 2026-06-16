class Annonce {
  final String? id;
  final String clubId;
  final String titre;
  final String description;
  final String? positionRecherchee;
  final String? niveauRequis;
  final int? ageMin;
  final int? ageMax;
  final String? wilaya;
  final String? dateLimite;
  final String status;
  final dynamic createdAt;
  final String? clubNom;
  final String? clubWilaya;

  Annonce({
    this.id,
    required this.clubId,
    required this.titre,
    required this.description,
    this.positionRecherchee,
    this.niveauRequis,
    this.ageMin,
    this.ageMax,
    this.wilaya,
    this.dateLimite,
    this.status = 'active',
    this.createdAt,
    this.clubNom,
    this.clubWilaya,
  });

  Map<String, dynamic> toMap() {
    return {
      'club_id': clubId,
      'titre': titre,
      'description': description,
      'position_recherchee': positionRecherchee,
      'niveau_requis': niveauRequis,
      'age_min': ageMin,
      'age_max': ageMax,
      'wilaya': wilaya,
      'date_limite': dateLimite,
      'status': status,
    };
  }

  factory Annonce.fromMap(Map<String, dynamic> map) {
    return Annonce(
      id: map['id'] as String?,
      clubId: map['club_id'] as String,
      titre: map['titre'] as String,
      description: map['description'] as String,
      positionRecherchee: map['position_recherchee'] as String?,
      niveauRequis: map['niveau_requis'] as String?,
      ageMin: (map['age_min'] as num?)?.toInt(),
      ageMax: (map['age_max'] as num?)?.toInt(),
      wilaya: map['wilaya'] as String?,
      dateLimite: map['date_limite'] as String?,
      status: (map['status'] as String?) ?? 'active',
      createdAt: map['created_at'],
      clubNom: map['club_nom'] as String?,
      clubWilaya: map['club_wilaya'] as String?,
    );
  }
}
