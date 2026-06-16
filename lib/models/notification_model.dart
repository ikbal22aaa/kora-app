class AppNotification {
  final String? id;
  final String userId;
  final String title;
  final String message;
  final String? type;
  final bool isRead;
  final dynamic createdAt;

  AppNotification({
    this.id,
    required this.userId,
    required this.title,
    required this.message,
    this.type,
    this.isRead = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'is_read': isRead,
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      type: map['type'] as String?,
      isRead: map['is_read'] == true,
      createdAt: map['created_at'],
    );
  }
}
