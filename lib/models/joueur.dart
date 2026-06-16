class Joueur {
  final String? id;
  final String userId;
  final int? age;
  final String? position;
  final String? objectif;
  final String? wilaya;
  final String? niveau;
  final double? taille;
  final double? poids;
  final String? piedFort;
  final String? videoUrl;
  final String? description;
  final double rating;

  Joueur({
    this.id,
    required this.userId,
    this.age,
    this.position,
    this.objectif,
    this.wilaya,
    this.niveau,
    this.taille,
    this.poids,
    this.piedFort,
    this.videoUrl,
    this.description,
    this.rating = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'age': age,
      'position': position,
      'objectif': objectif,
      'wilaya': wilaya,
      'niveau': niveau,
      'taille': taille,
      'poids': poids,
      'pied_fort': piedFort,
      'video_url': videoUrl,
      'description': description,
      'rating': rating,
    };
  }

  factory Joueur.fromMap(Map<String, dynamic> map) {
    return Joueur(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      age: map['age'] as int?,
      position: map['position'] as String?,
      objectif: map['objectif'] as String?,
      wilaya: map['wilaya'] as String?,
      niveau: map['niveau'] as String?,
      taille: (map['taille'] as num?)?.toDouble(),
      poids: (map['poids'] as num?)?.toDouble(),
      piedFort: map['pied_fort'] as String?,
      videoUrl: map['video_url'] as String?,
      description: map['description'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Joueur copyWith({
    String? id,
    String? userId,
    int? age,
    String? position,
    String? objectif,
    String? wilaya,
    String? niveau,
    double? taille,
    double? poids,
    String? piedFort,
    String? videoUrl,
    String? description,
    double? rating,
  }) {
    return Joueur(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      age: age ?? this.age,
      position: position ?? this.position,
      objectif: objectif ?? this.objectif,
      wilaya: wilaya ?? this.wilaya,
      niveau: niveau ?? this.niveau,
      taille: taille ?? this.taille,
      poids: poids ?? this.poids,
      piedFort: piedFort ?? this.piedFort,
      videoUrl: videoUrl ?? this.videoUrl,
      description: description ?? this.description,
      rating: rating ?? this.rating,
    );
  }
}
