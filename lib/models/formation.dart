class Formation {
  final String? id;
  final String entraineurId;
  final String titre;
  final String? description;
  final String? duree;
  final String? niveau;
  final String? prix;
  final dynamic createdAt;

  Formation({
    this.id,
    required this.entraineurId,
    required this.titre,
    this.description,
    this.duree,
    this.niveau,
    this.prix,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'entraineur_id': entraineurId,
      'titre': titre,
      'description': description,
      'duree': duree,
      'niveau': niveau,
      'prix': prix,
    };
  }

  factory Formation.fromMap(Map<String, dynamic> map) {
    return Formation(
      id: map['id'] as String?,
      entraineurId: map['entraineur_id'] as String,
      titre: map['titre'] as String,
      description: map['description'] as String?,
      duree: map['duree'] as String?,
      niveau: map['niveau'] as String?,
      prix: map['prix'] as String?,
      createdAt: map['created_at'],
    );
  }
}
