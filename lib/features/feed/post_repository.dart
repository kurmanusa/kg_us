import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'post_model.dart';
import '../auth/auth_state.dart';
import '../notifications/notification_repository.dart';
import '../../common/repositories/user_repository.dart';
import '../../data/datasources/remote/supabase_post_data_source.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../data/mappers/post_legacy_adapter.dart';

class PostRepository {
  PostRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabasePostDataSource(client);
      _impl = PostRepositoryImpl(dataSource, client);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
      _initializeMockPosts();
    }
  }
  
  static final PostRepository instance = PostRepository._internal();

  PostRepositoryImpl? _impl;
  final List<Post> _posts = [];

  void _initializeMockPosts() {
    final now = DateTime.now();
    final userRepo = UserRepository.instance;

    _posts.addAll([
      Post(
        id: '1',
        userId: 'user_aizada',
        authorName: 'Aizada',
        authorAvatarUrl: userRepo.getById('user_aizada')?.avatarUrl ?? '',
        content: 'Welcome to the Kyrgyz Community in the US! 🎉',
        createdAt: now.subtract(const Duration(minutes: 5)),
        imageUrls: const [],
        likeCount: 12,
        commentCount: 3,
        repostCount: 2,
        isLiked: false,
        isReposted: false,
      ),
      Post(
        id: '2',
        userId: 'user_ulan',
        authorName: 'Ulan',
        authorAvatarUrl: userRepo.getById('user_ulan')?.avatarUrl ?? '',
        content:
            'Looking for a roommate in Brooklyn, NY. 2-bed apartment, near subway.',
        createdAt: now.subtract(const Duration(hours: 1)),
        imageUrls: const [],
        likeCount: 7,
        commentCount: 5,
        repostCount: 1,
        isLiked: false,
        isReposted: false,
      ),
      Post(
        id: '3',
        userId: 'user_aigerim',
        authorName: 'Aigerim',
        authorAvatarUrl: userRepo.getById('user_aigerim')?.avatarUrl ?? '',
        content: 'Photos from yesterday\'s community picnic in Seattle 🥘🇰🇬',
        createdAt: now.subtract(const Duration(hours: 3)),
        imageUrls: const [
          'https://via.placeholder.com/600x400',
        ],
        likeCount: 23,
        commentCount: 10,
        repostCount: 5,
        isLiked: false,
        isReposted: false,
      ),
    ]);
  }

  List<Post> get posts {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return List.unmodifiable(_posts);
  }

  Future<void> addPost(Post post) async {
    if (_impl != null) {
      // Filter out local file paths - images need to be uploaded first
      final imageUrls = post.imageUrls.where((url) => !url.startsWith('/data/') && !url.startsWith('file://')).toList();
      
      // Use async createPost
      await _impl!.createPost(
        content: post.content,
        imageUrls: imageUrls,
        communityId: null,
        locationCountry: null,
        locationCity: null,
      );
      return;
    }
    _posts.insert(0, post);
  }

  Future<void> toggleLike(String postId) async {
    if (_impl != null) {
      await _impl!.toggleLike(postId);
      
      // Send notification
      final currentUser = AuthState.instance.currentUser;
      if (currentUser != null) {
        final domainPost = await _impl!.getPost(postId);
        if (domainPost != null && domainPost.isLiked) {
          await NotificationRepository.instance.notifyLike(
            postId,
            domainPost.authorId,
            currentUser.id,
          );
        }
      }
      return;
    }

    // Mock implementation
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = _posts[index];
    final currentIsLiked = post.isLiked;
    final newIsLiked = !currentIsLiked;
    final updated = post.copyWith(
      isLiked: newIsLiked,
      likeCount: currentIsLiked ? post.likeCount - 1 : post.likeCount + 1,
    );

    _posts[index] = updated;

    if (newIsLiked) {
      final currentUser = AuthState.instance.currentUser;
      if (currentUser != null) {
        await NotificationRepository.instance.notifyLike(postId, post.userId, currentUser.id);
      }
    }
  }

  Post? getPost(String postId) {
    if (_impl != null) {
      // Force async usage - return null, use getPostAsync instead
      return null;
    }
    try {
      return _posts.firstWhere((p) => p.id == postId);
    } catch (e) {
      return null;
    }
  }

  Future<Post?> getPostAsync(String postId) async {
    if (_impl != null) {
      final domainPost = await _impl!.getPost(postId);
      return domainPost != null ? PostLegacyAdapter.toLegacy(domainPost) : null;
    }
    return getPost(postId);
  }

  List<Post> getPostsByUser(String userId) {
    if (_impl != null) {
      // Force async usage
      return [];
    }
    return _posts.where((p) => p.userId == userId).toList();
  }

  Future<List<Post>> getPostsByUserAsync(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    if (_impl != null) {
      final domainPosts = await _impl!.getPostsByUser(
        userId,
        limit: limit,
        offset: offset,
      );
      return PostLegacyAdapter.toLegacyList(domainPosts);
    }
    // For mock data, apply pagination manually
    final allPosts = getPostsByUser(userId);
    return allPosts.skip(offset).take(limit).toList();
  }

  void updatePost(Post updated) {
    if (_impl != null) {
      // Use async updatePost instead
      _impl!.updatePost(
        postId: updated.id,
        content: updated.content,
        imageUrls: updated.imageUrls,
      );
      return;
    }
    final index = _posts.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    _posts[index] = updated;
  }

  Future<void> updatePostAsync(
    String postId, {
    String? content,
    List<String>? imageUrls,
  }) async {
    if (_impl != null) {
      await _impl!.updatePost(
        postId: postId,
        content: content,
        imageUrls: imageUrls,
      );
      return;
    }
    // Fallback to sync method for mock data
    final post = getPost(postId);
    if (post != null) {
      final updated = post.copyWith(
        content: content ?? post.content,
        imageUrls: imageUrls ?? post.imageUrls,
      );
      updatePost(updated);
    }
  }

  Future<void> deletePost(String postId) async {
    if (_impl != null) {
      await _impl!.deletePost(postId);
      return;
    }
    _posts.removeWhere((p) => p.id == postId);
  }

  void toggleRepost(String postId) {
    if (_impl != null) {
      // Use async repostPost instead
      _impl!.repostPost(postId);
      return;
    }
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = _posts[index];
    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) return;

    final currentIsReposted = post.isReposted;
    final newIsReposted = !currentIsReposted;
    final updated = post.copyWith(
      isReposted: newIsReposted,
      repostCount: currentIsReposted ? post.repostCount - 1 : post.repostCount + 1,
      repostedByUserId: newIsReposted ? currentUser.id : null,
    );

    _posts[index] = updated;
  }

  Post repostPost(String postId) {
    if (_impl != null) {
      // Use async repostPost instead
      _impl!.repostPost(postId);
      // Return a placeholder - actual repost will be created async
      throw Exception('Use async repostPost method');
    }
    final originalPost = getPost(postId);
    if (originalPost == null) {
      throw Exception('Post not found');
    }

    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    final now = DateTime.now();
    final repost = Post(
      id: now.millisecondsSinceEpoch.toString(),
      userId: currentUser.id,
      authorName: currentUser.name,
      authorAvatarUrl: currentUser.avatarUrl,
      content: originalPost.content,
      createdAt: now,
      imageUrls: originalPost.imageUrls,
      likeCount: 0,
      commentCount: 0,
      repostCount: 0,
      isLiked: false,
      isReposted: false,
      originalPostId: originalPost.id,
      repostedByUserId: currentUser.id,
    );

    addPost(repost);
    toggleRepost(postId);

    return repost;
  }

  Future<List<Post>> getFeed({
    String? communityId,
    int limit = 20,
    int offset = 0,
  }) async {
    if (_impl != null) {
      final domainPosts = await _impl!.getFeed(
        communityId: communityId,
        limit: limit,
        offset: offset,
      );
      return PostLegacyAdapter.toLegacyList(domainPosts);
    }
    // For mock data, implement pagination
    final allPosts = List<Post>.unmodifiable(_posts);
    if (offset >= allPosts.length) return <Post>[];
    final end = (offset + limit > allPosts.length) ? allPosts.length : offset + limit;
    return allPosts.sublist(offset, end);
  }
}
