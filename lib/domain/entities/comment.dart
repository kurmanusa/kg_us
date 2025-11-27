class Comment {
  final String id;
  final String postId;
  final String authorId;
  final String? parentId;
  final String content;
  final DateTime createdAt;
  final DateTime? deletedAt;
  
  // Computed/joined fields (from related tables)
  final String? authorName;
  final String? authorAvatarUrl;

  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    this.parentId,
    required this.content,
    required this.createdAt,
    this.deletedAt,
    this.authorName,
    this.authorAvatarUrl,
  });

  Comment copyWith({
    String? id,
    String? postId,
    String? authorId,
    String? parentId,
    String? content,
    DateTime? createdAt,
    DateTime? deletedAt,
    String? authorName,
    String? authorAvatarUrl,
  }) {
    return Comment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      parentId: parentId ?? this.parentId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
    );
  }
}
