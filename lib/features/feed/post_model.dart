class Post {
  final String id;
  final String userId;
  final String authorName;
  final String authorAvatarUrl;
  final String content;
  final DateTime createdAt;
  final List<String> imageUrls;
  final int likeCount;
  final int commentCount;
  final int repostCount;
  final bool isLiked;
  final bool isReposted;
  final String? originalPostId;
  final String? repostedByUserId;

  const Post({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.content,
    required this.createdAt,
    this.imageUrls = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.repostCount = 0,
    this.isLiked = false,
    this.isReposted = false,
    this.originalPostId,
    this.repostedByUserId,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as String,
      userId: json['userId'] as String,
      authorName: json['authorName'] as String,
      authorAvatarUrl: json['authorAvatarUrl'] as String? ?? '',
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      imageUrls: (json['imageUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      repostCount: json['repostCount'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      isReposted: json['isReposted'] as bool? ?? false,
      originalPostId: json['originalPostId'] as String?,
      repostedByUserId: json['repostedByUserId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'imageUrls': imageUrls,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'repostCount': repostCount,
      'isLiked': isLiked,
      'isReposted': isReposted,
      'originalPostId': originalPostId,
      'repostedByUserId': repostedByUserId,
    };
  }

  Post copyWith({
    String? id,
    String? userId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    DateTime? createdAt,
    List<String>? imageUrls,
    int? likeCount,
    int? commentCount,
    int? repostCount,
    bool? isLiked,
    bool? isReposted,
    String? originalPostId,
    String? repostedByUserId,
  }) {
    final bool finalIsLiked;
    if (isLiked != null) {
      finalIsLiked = isLiked;
    } else {
      finalIsLiked = this.isLiked;
    }
    
    final bool finalIsReposted;
    if (isReposted != null) {
      finalIsReposted = isReposted;
    } else {
      finalIsReposted = this.isReposted;
    }
    
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      imageUrls: imageUrls ?? this.imageUrls,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      repostCount: repostCount ?? this.repostCount,
      isLiked: finalIsLiked,
      isReposted: finalIsReposted,
      originalPostId: originalPostId ?? this.originalPostId,
      repostedByUserId: repostedByUserId ?? this.repostedByUserId,
    );
  }
}
