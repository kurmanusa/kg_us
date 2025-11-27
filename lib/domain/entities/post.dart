class Post {
  final String id;
  final String authorId;
  final String? communityId;
  final String? content;
  final List<String> imageUrls;
  final String? locationCountry;
  final String? locationCity;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  
  // Computed/joined fields (from related tables)
  final String? authorName;
  final String? authorAvatarUrl;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final bool isReposted;
  final String? originalPostId;
  final String? repostedByUserId;

  const Post({
    required this.id,
    required this.authorId,
    this.communityId,
    this.content,
    this.imageUrls = const [],
    this.locationCountry,
    this.locationCity,
    this.isPinned = false,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.authorName,
    this.authorAvatarUrl,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.isReposted = false,
    this.originalPostId,
    this.repostedByUserId,
  });

  Post copyWith({
    String? id,
    String? authorId,
    String? communityId,
    String? content,
    List<String>? imageUrls,
    String? locationCountry,
    String? locationCity,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? authorName,
    String? authorAvatarUrl,
    int? likeCount,
    int? commentCount,
    bool? isLiked,
    bool? isReposted,
    String? originalPostId,
    String? repostedByUserId,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      communityId: communityId ?? this.communityId,
      content: content ?? this.content,
      imageUrls: imageUrls ?? this.imageUrls,
      locationCountry: locationCountry ?? this.locationCountry,
      locationCity: locationCity ?? this.locationCity,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isLiked: isLiked ?? this.isLiked,
      isReposted: isReposted ?? this.isReposted,
      originalPostId: originalPostId ?? this.originalPostId,
      repostedByUserId: repostedByUserId ?? this.repostedByUserId,
    );
  }
}

