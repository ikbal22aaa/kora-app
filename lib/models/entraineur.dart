class Entraineur {
  final String? id;
  final String userId;
  final String? nationalite;
  final String? langues;
  final String? experience;
  final String? anciensClubs;
  final String? specialite;
  final String? diplomes;
  final double rating;

  Entraineur({
    this.id,
    required this.userId,
    this.nationalite,
    this.langues,
    this.experience,
    this.anciensClubs,
    this.specialite,
    this.diplomes,
    this.rating = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'nationalite': nationalite,
      'langues': langues,
      'experience': experience,
      'anciens_clubs': anciensClubs,
      'specialite': specialite,
      'diplomes': diplomes,
      'rating': rating,
    };
  }

  factory Entraineur.fromMap(Map<String, dynamic> map) {
    return Entraineur(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      nationalite: map['nationalite'] as String?,
      langues: map['langues'] as String?,
      experience: map['experience'] as String?,
      anciensClubs: map['anciens_clubs'] as String?,
      specialite: map['specialite'] as String?,
      diplomes: map['diplomes'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Entraineur copyWith({
    String? id,
    String? userId,
    String? nationalite,
    String? langues,
    String? experience,
    String? anciensClubs,
    String? specialite,
    String? diplomes,
    double? rating,
  }) {
    return Entraineur(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nationalite: nationalite ?? this.nationalite,
      langues: langues ?? this.langues,
      experience: experience ?? this.experience,
      anciensClubs: anciensClubs ?? this.anciensClubs,
      specialite: specialite ?? this.specialite,
      diplomes: diplomes ?? this.diplomes,
      rating: rating ?? this.rating,
    );
  }
}
