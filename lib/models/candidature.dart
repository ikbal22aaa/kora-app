class Candidature {
  final String? id;
  final String joueurId;
  final String annonceId;
  final String? message;
  final String status;
  final dynamic createdAt;
  final String? annonceTitre;
  final String? clubNom;

  Candidature({
    this.id,
    required this.joueurId,
    required this.annonceId,
    this.message,
    this.status = 'pending',
    this.createdAt,
    this.annonceTitre,
    this.clubNom,
  });

  Map<String, dynamic> toMap() {
    return {
      'joueur_id': joueurId,
      'annonce_id': annonceId,
      'message': message,
      'status': status,
    };
  }

  factory Candidature.fromMap(Map<String, dynamic> map) {
    return Candidature(
      id: map['id'] as String?,
      joueurId: map['joueur_id'] as String,
      annonceId: map['annonce_id'] as String,
      message: map['message'] as String?,
      status: (map['status'] as String?) ?? 'pending',
      createdAt: map['created_at'],
      annonceTitre: map['annonce_titre'] as String?,
      clubNom: map['club_nom'] as String?,
    );
  }
}
