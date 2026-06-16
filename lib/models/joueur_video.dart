class JoueurVideo {
  final String? id;
  final String joueurId;
  final String title;
  final String? description;
  final String? videoType;
  final bool isPublic;
  final String? videoUrl;
  final String? videoFile;
  final String? thumbnailUrl;
  final dynamic createdAt;

  JoueurVideo({
    this.id,
    required this.joueurId,
    required this.title,
    this.description,
    this.videoType,
    this.isPublic = true,
    this.videoUrl,
    this.videoFile,
    this.thumbnailUrl,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'joueur_id': joueurId,
      'title': title,
      'description': description,
      'video_type': videoType,
      'is_public': isPublic,
      'video_url': videoUrl,
      'video_file': videoFile,
      'thumbnail_url': thumbnailUrl,
    };
  }

  factory JoueurVideo.fromMap(Map<String, dynamic> map) {
    return JoueurVideo(
      id: map['id'] as String?,
      joueurId: map['joueur_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      videoType: map['video_type'] as String?,
      isPublic: map['is_public'] == true,
      videoUrl: map['video_url'] as String?,
      videoFile: map['video_file'] as String?,
      thumbnailUrl: map['thumbnail_url'] as String?,
      createdAt: map['created_at'],
    );
  }
}
