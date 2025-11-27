import '../entities/post.dart';

abstract class PostRepository {
  /// Get feed of posts, optionally filtered by community
  Future<List<Post>> getFeed({
    String? communityId,
    int limit = 20,
    int offset = 0,
  });

  /// Get a single post by ID
  Future<Post?> getPost(String postId);

  /// Get posts by a specific user
  Future<List<Post>> getPostsByUser(String userId, {int limit = 20, int offset = 0});

  /// Create a new post
  Future<Post> createPost({
    required String? content,
    List<String> imageUrls = const [],
    String? communityId,
    String? locationCountry,
    String? locationCity,
  });

  /// Update an existing post (only by author)
  Future<Post> updatePost({
    required String postId,
    String? content,
    List<String>? imageUrls,
  });

  /// Delete a post (soft delete)
  Future<void> deletePost(String postId);

  /// Like a post
  Future<void> likePost(String postId);

  /// Unlike a post
  Future<void> unlikePost(String postId);

  /// Toggle like status (like if not liked, unlike if liked)
  Future<void> toggleLike(String postId);

  /// Repost a post
  Future<void> repostPost(String postId);

  /// Get all posts (for admin/moderator use)
  List<Post> get posts;
}

