enum NotificationType {
  follow,
  like,
  comment,
}

class Notification {
  final String id;
  final NotificationType type;
  final String userId;
  final String? relatedUserId;
  final String? relatedPostId;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  const Notification({
    required this.id,
    required this.type,
    required this.userId,
    this.relatedUserId,
    this.relatedPostId,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.toString() == json['type'],
      ),
      userId: json['userId'] as String,
      relatedUserId: json['relatedUserId'] as String?,
      relatedPostId: json['relatedPostId'] as String?,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString(),
      'userId': userId,
      'relatedUserId': relatedUserId,
      'relatedPostId': relatedPostId,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  Notification copyWith({
    String? id,
    NotificationType? type,
    String? userId,
    String? relatedUserId,
    String? relatedPostId,
    String? message,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return Notification(
      id: id ?? this.id,
      type: type ?? this.type,
      userId: userId ?? this.userId,
      relatedUserId: relatedUserId ?? this.relatedUserId,
      relatedPostId: relatedPostId ?? this.relatedPostId,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

