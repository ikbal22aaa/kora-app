class Message {
  final String? id;
  final String senderId;
  final String receiverId;
  final String? subject;
  final String message;
  final bool isRead;
  final dynamic createdAt;
  final String? senderName;
  final String? senderType;
  final String? receiverName;
  final String? receiverType;

  Message({
    this.id,
    required this.senderId,
    required this.receiverId,
    this.subject,
    required this.message,
    this.isRead = false,
    this.createdAt,
    this.senderName,
    this.senderType,
    this.receiverName,
    this.receiverType,
  });

  Map<String, dynamic> toMap() {
    return {
      'sender_id': senderId,
      'receiver_id': receiverId,
      'subject': subject,
      'message': message,
      'is_read': isRead,
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] as String?,
      senderId: map['sender_id'] as String,
      receiverId: map['receiver_id'] as String,
      subject: map['subject'] as String?,
      message: map['message'] as String,
      isRead: map['is_read'] == true,
      createdAt: map['created_at'],
      senderName: map['sender_nom'] as String?,
      senderType: map['sender_type'] as String?,
      receiverName: map['receiver_nom'] as String?,
      receiverType: map['receiver_type'] as String?,
    );
  }
}
