import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/remote/supabase_post_data_source.dart';

class PostRepositoryImpl implements PostRepository {
  final SupabasePostDataSource _dataSource;
  final SupabaseClient _client;

  PostRepositoryImpl(this._dataSource, this._client);

  @override
  Future<List<Post>> getFeed({
    String? communityId,
    int limit = 20,
    int offset = 0,
  }) async {
    final currentUserId = _client.auth.currentUser?.id;
    return _dataSource.getFeed(
      communityId: communityId,
      limit: limit,
      offset: offset,
      currentUserId: currentUserId,
    );
  }

  @override
  Future<Post?> getPost(String postId) async {
    final currentUserId = _client.auth.currentUser?.id;
    return _dataSource.getPost(postId, currentUserId: currentUserId);
  }

  @override
  Future<List<Post>> getPostsByUser(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final currentUserId = _client.auth.currentUser?.id;
    return _dataSource.getPostsByUser(
      userId,
      limit: limit,
      offset: offset,
      currentUserId: currentUserId,
    );
  }

  @override
  Future<Post> createPost({
    required String? content,
    List<String> imageUrls = const [],
    String? communityId,
    String? locationCountry,
    String? locationCity,
  }) async {
    return _dataSource.createPost(
      content: content,
      imageUrls: imageUrls,
      communityId: communityId,
      locationCountry: locationCountry,
      locationCity: locationCity,
    );
  }

  @override
  Future<Post> updatePost({
    required String postId,
    String? content,
    List<String>? imageUrls,
  }) async {
    return _dataSource.updatePost(
      postId: postId,
      content: content,
      imageUrls: imageUrls,
    );
  }

  @override
  Future<void> deletePost(String postId) async {
    return _dataSource.deletePost(postId);
  }

  @override
  Future<void> likePost(String postId) async {
    return _dataSource.likePost(postId);
  }

  @override
  Future<void> unlikePost(String postId) async {
    return _dataSource.unlikePost(postId);
  }

  @override
  Future<void> toggleLike(String postId) async {
    return _dataSource.toggleLike(postId);
  }

  @override
  Future<void> repostPost(String postId) async {
    return _dataSource.repostPost(postId);
  }

  @override
  List<Post> get posts {
    // This is a legacy getter - should be removed or made async
    // For now, return empty list and force async usage
    return [];
  }
}

