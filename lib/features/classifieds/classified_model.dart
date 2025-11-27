class Classified {
  final String id;
  final String userId;
  final String communityId;
  final String category;
  final String title;
  final String description;
  final List<String> imageUrls;
  final String state;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isPromoted;

  const Classified({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.category,
    required this.title,
    required this.description,
    this.imageUrls = const [],
    required this.state,
    required this.createdAt,
    this.expiresAt,
    this.isPromoted = false,
  });

  factory Classified.fromJson(Map<String, dynamic> json) {
    return Classified(
      id: json['id'] as String,
      userId: json['userId'] as String,
      communityId: json['communityId'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrls: (json['imageUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      state: json['state'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      isPromoted: json['isPromoted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'communityId': communityId,
      'category': category,
      'title': title,
      'description': description,
      'imageUrls': imageUrls,
      'state': state,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'isPromoted': isPromoted,
    };
  }
}
