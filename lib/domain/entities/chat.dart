class Chat {
  final String id;
  final bool isGroup;
  final String? title;
  final DateTime createdAt;
  final String? createdBy;

  const Chat({
    required this.id,
    this.isGroup = false,
    this.title,
    required this.createdAt,
    this.createdBy,
  });

  Chat copyWith({
    String? id,
    bool? isGroup,
    String? title,
    DateTime? createdAt,
    String? createdBy,
  }) {
    return Chat(
      id: id ?? this.id,
      isGroup: isGroup ?? this.isGroup,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}
