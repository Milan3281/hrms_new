class Conversation {
  final int id;
  final String type;
  final String? name;
  final DateTime createdAt;
  final Message? lastMessage;

  Conversation({
    required this.id,
    required this.type,
    this.name,
    required this.createdAt,
    this.lastMessage,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] ?? 0,
      type: json['type'] ?? 'direct',
      name: json['name'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastMessage: json['last_message'] != null ? Message.fromJson(json['last_message']) : null,
    );
  }
}

class Message {
  final int id;
  final int conversationId;
  final int senderId;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? 0,
      conversationId: json['conversation_id'] ?? json['conversationId'] ?? 0,
      senderId: json['sender_id'] ?? json['senderId'] ?? 0,
      message: json['message'] ?? '',
      type: json['type'] ?? 'text',
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
