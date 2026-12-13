/// Represents an in-app notification for order or chat updates.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type; // 'order', 'chat', 'system'
  final bool isRead;
  final DateTime createdAt;
  final String routePath;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.routePath = '/notifications',
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    String? routePath,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      routePath: routePath ?? this.routePath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'isRead': isRead ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'routePath': routePath,
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      type: map['type'] as String,
      isRead: map['isRead'] == 1 || map['isRead'] == true,
      createdAt: DateTime.parse(map['createdAt'] as String),
      routePath: (map['routePath'] as String?) ?? '/notifications',
    );
  }
}
