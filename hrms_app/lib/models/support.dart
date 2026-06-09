class SupportTicket {
  final int id;
  final String title;
  final String? description;
  final String category;
  final String priority;
  final String status;
  final DateTime createdAt;

  SupportTicket({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      category: json['category'] ?? 'General',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'open',
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
