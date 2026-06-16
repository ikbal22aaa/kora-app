class Club {
  final String? id;
  final String userId;
  final String nomClub;
  final String? ville;
  final String? wilaya;
  final String? niveau;
  final String? description;
  final String? logoUrl;
  final String? siteWeb;
  final String? telephone;
  final String? email;

  Club({
    this.id,
    required this.userId,
    required this.nomClub,
    this.ville,
    this.wilaya,
    this.niveau,
    this.description,
    this.logoUrl,
    this.siteWeb,
    this.telephone,
    this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'nom_club': nomClub,
      'ville': ville,
      'wilaya': wilaya,
      'niveau': niveau,
      'description': description,
      'logo_url': logoUrl,
      'site_web': siteWeb,
      'telephone': telephone,
      'email': email,
    };
  }

  factory Club.fromMap(Map<String, dynamic> map) {
    return Club(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      nomClub: map['nom_club'] as String,
      ville: map['ville'] as String?,
      wilaya: map['wilaya'] as String?,
      niveau: map['niveau'] as String?,
      description: map['description'] as String?,
      logoUrl: map['logo_url'] as String?,
      siteWeb: map['site_web'] as String?,
      telephone: map['telephone'] as String?,
      email: map['email'] as String?,
    );
  }
}
