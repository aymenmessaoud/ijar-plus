/// Represents a direct message between two users regarding a property listing.
class ChatMessage {
  final int id;
  final String propertyId;
  final String propertyTitle;
  final int senderId;
  final String senderName;
  final int receiverId;
  final String receiverName;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.content,
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: (map['id'] as num?)?.toInt() ?? 0,
      propertyId: map['property_id']?.toString() ?? '',
      propertyTitle: map['property_title']?.toString() ?? '',
      senderId: (map['sender_id'] as num?)?.toInt() ?? 0,
      senderName: map['sender_name']?.toString() ?? '',
      receiverId: (map['receiver_id'] as num?)?.toInt() ?? 0,
      receiverName: map['receiver_name']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ?? DateTime.now(),
      isRead: map['is_read'] == 1 || map['is_read'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'sender_id': senderId,
      'sender_name': senderName,
      'receiver_id': receiverId,
      'receiver_name': receiverName,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead ? 1 : 0,
    };
  }
}
