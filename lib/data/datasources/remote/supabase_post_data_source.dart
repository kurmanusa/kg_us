import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/post.dart';
import '../../mappers/post_mapper.dart';

class SupabasePostDataSource {
  final SupabaseClient _client;

  SupabasePostDataSource(this._client);

  /// Get feed of posts with author info and like status
  Future<List<Post>> getFeed({
    String? communityId,
    int limit = 20,
    int offset = 0,
    String? currentUserId,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      final userId = currentUserId ?? currentUser?.id;

      // Build query with joins
      var query = _client
          .from('posts')
          .select('''
            id,
            author_id,
            community_id,
            content,
            image_urls,
            location_country,
            location_city,
            is_pinned,
            created_at,
            updated_at,
            deleted_at,
            profiles!posts_author_id_fkey (
              id,
              full_name,
              avatar_url
            ),
            post_likes (
              user_id
            )
          ''');

      if (communityId != null) {
        query = query.eq('community_id', communityId);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);


      // Transform response to include author info and like counts
      final List<Post> posts = [];
      final List<Map<String, dynamic>> validRows = [];
      
      // Filter deleted posts first
      for (final row in response) {
        if (row['deleted_at'] == null) {
          validRows.add(row);
        }
      }
      
      if (validRows.isEmpty) {
        return posts;
      }
      
      // Optimized: Batch fetch all counts in 3 queries total (not N queries)
      final postIds = validRows.map((row) => row['id'] as String).toList();
      
      final commentCountsMap = <String, int>{};
      final repostCountsMap = <String, int>{};
      final repostedByUserMap = <String, bool>{};
      
      if (postIds.isNotEmpty) {
        // Optimized: Fetch all counts in parallel with individual queries per post
        // This is faster than sequential and works reliably with Supabase
        final stopwatch = Stopwatch()..start();
        
        await Future.wait([
          // Fetch all comment counts in parallel
          Future.wait(postIds.map((postId) => _getCommentCount(postId).then((count) {
            if (count > 0) commentCountsMap[postId] = count;
          }))),
          // Fetch all repost counts in parallel
          Future.wait(postIds.map((postId) => _getRepostCount(postId).then((count) {
            if (count > 0) repostCountsMap[postId] = count;
          }))),
          // Fetch all repost statuses in parallel (only if user is logged in)
          if (userId != null)
            Future.wait(postIds.map((postId) => _isReposted(postId, userId).then((isReposted) {
              if (isReposted) repostedByUserMap[postId] = true;
            }))),
        ]);
        
        stopwatch.stop();
        if (kDebugMode) {
          debugPrint('Fetched counts for ${postIds.length} posts in ${stopwatch.elapsedMilliseconds}ms');
        }
      }
      
      // Process all posts
      for (final row in validRows) {
        final profile = (row['profiles'] as Map<String, dynamic>?);
        final likes = (row['post_likes'] as List<dynamic>?) ?? [];
        
        // Check if current user liked this post
        final isLiked = userId != null &&
            likes.any((like) => (like as Map<String, dynamic>)['user_id'] == userId);

        final postId = row['id'] as String;
        final commentCount = commentCountsMap[postId] ?? 0;
        final repostCount = repostCountsMap[postId] ?? 0;
        final isReposted = repostedByUserMap[postId] ?? false;

        final postRow = <String, dynamic>{
          'id': postId,
          'author_id': row['author_id'],
          'community_id': row['community_id'],
          'content': row['content'],
          'image_urls': row['image_urls'],
          'location_country': row['location_country'],
          'location_city': row['location_city'],
          'is_pinned': row['is_pinned'],
          'created_at': row['created_at'],
          'updated_at': row['updated_at'],
          'deleted_at': row['deleted_at'],
          'author_name': profile?['full_name'] as String?,
          'author_avatar_url': profile?['avatar_url'] as String?,
          'like_count': likes.length,
          'comment_count': commentCount,
          'is_liked': isLiked,
          'repost_count': repostCount,
          'is_reposted': isReposted,
        };

        posts.add(PostMapper.fromRow(postRow, currentUserId: userId));
      }

      return posts;
    } catch (e) {
      throw Exception('Failed to fetch feed: $e');
    }
  }

  /// Get a single post by ID
  Future<Post?> getPost(String postId, {String? currentUserId}) async {
    try {
      final currentUser = _client.auth.currentUser;
      final userId = currentUserId ?? currentUser?.id;

      final response = await _client
          .from('posts')
          .select('''
            id,
            author_id,
            community_id,
            content,
            image_urls,
            location_country,
            location_city,
            is_pinned,
            created_at,
            updated_at,
            deleted_at,
            profiles!posts_author_id_fkey (
              id,
              full_name,
              avatar_url
            )
          ''')
          .eq('id', postId)
          .single();

      // Check if post is deleted
      if (response['deleted_at'] != null) {
        return null;
      }

      // Get like count and check if liked
      final likes = await _client
          .from('post_likes')
          .select('user_id')
          .eq('post_id', postId);

      final isLiked = userId != null &&
          likes.any((like) => (like['user_id'] as String?) == userId);

      final commentCount = await _getCommentCount(postId);

      final profile = (response['profiles'] as Map<String, dynamic>?);

      final postRow = <String, dynamic>{
        'id': response['id'],
        'author_id': response['author_id'],
        'community_id': response['community_id'],
        'content': response['content'],
        'image_urls': response['image_urls'],
        'location_country': response['location_country'],
        'location_city': response['location_city'],
        'is_pinned': response['is_pinned'],
        'created_at': response['created_at'],
        'updated_at': response['updated_at'],
        'deleted_at': response['deleted_at'],
        'author_name': profile?['full_name'] as String?,
        'author_avatar_url': profile?['avatar_url'] as String?,
        'like_count': likes.length,
        'comment_count': commentCount,
        'is_liked': isLiked,
      };

      return PostMapper.fromRow(postRow, currentUserId: userId);
    } catch (e) {
      if (e.toString().contains('PGRST116')) {
        // Not found
        return null;
      }
      throw Exception('Failed to fetch post: $e');
    }
  }

  /// Get posts by user
  Future<List<Post>> getPostsByUser(
    String userId, {
    int limit = 20,
    int offset = 0,
    String? currentUserId,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      final viewerId = currentUserId ?? currentUser?.id;

      final response = await _client
          .from('posts')
          .select('''
            id,
            author_id,
            community_id,
            content,
            image_urls,
            location_country,
            location_city,
            is_pinned,
            created_at,
            updated_at,
            deleted_at,
            profiles!posts_author_id_fkey (
              id,
              full_name,
              avatar_url
            )
          ''')
          .eq('author_id', userId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final List<Post> posts = [];

      for (final row in response) {
        // Filter out deleted posts
        if (row['deleted_at'] != null) {
          continue;
        }

        final profile = (row['profiles'] as Map<String, dynamic>?);
        final postId = row['id'] as String;

        final likes = await _client
            .from('post_likes')
            .select('user_id')
            .eq('post_id', postId);

        final isLiked = viewerId != null &&
            likes.any((like) => (like['user_id'] as String?) == viewerId);

        final commentCount = await _getCommentCount(postId);
        final repostCount = await _getRepostCount(postId);
        final isReposted = await _isReposted(postId, viewerId);

        final postRow = <String, dynamic>{
          'id': row['id'],
          'author_id': row['author_id'],
          'community_id': row['community_id'],
          'content': row['content'],
          'image_urls': row['image_urls'],
          'location_country': row['location_country'],
          'location_city': row['location_city'],
          'is_pinned': row['is_pinned'],
          'created_at': row['created_at'],
          'updated_at': row['updated_at'],
          'deleted_at': row['deleted_at'],
          'author_name': profile?['full_name'] as String?,
          'author_avatar_url': profile?['avatar_url'] as String?,
          'like_count': likes.length,
          'comment_count': commentCount,
          'is_liked': isLiked,
          'repost_count': repostCount,
          'is_reposted': isReposted,
        };

        posts.add(PostMapper.fromRow(postRow, currentUserId: viewerId));
      }

      return posts;
    } catch (e) {
      throw Exception('Failed to fetch user posts: $e');
    }
  }

  /// Create a new post
  Future<Post> createPost({
    required String? content,
    List<String> imageUrls = const [],
    String? communityId,
    String? locationCountry,
    String? locationCity,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Validate content
      if ((content == null || content.trim().isEmpty) && imageUrls.isEmpty) {
        throw Exception('Post content or image is required');
      }

      final now = DateTime.now().toUtc();

      final response = await _client.from('posts').insert({
        'author_id': currentUser.id,
        'community_id': communityId,
        'content': content?.trim(),
        'image_urls': imageUrls,
        'location_country': locationCountry,
        'location_city': locationCity,
        'created_at': now.toIso8601String(),
      }).select('''
        id,
        author_id,
        community_id,
        content,
        image_urls,
        location_country,
        location_city,
        is_pinned,
        created_at,
        updated_at,
        deleted_at
      ''').single();

      // Get author profile
      final profile = await _client
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', currentUser.id)
          .single();

      final postRow = <String, dynamic>{
        ...response,
        'author_name': profile['full_name'] as String?,
        'author_avatar_url': profile['avatar_url'] as String?,
        'like_count': 0,
        'comment_count': 0,
        'is_liked': false,
      };

      return PostMapper.fromRow(postRow, currentUserId: currentUser.id);
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  /// Update a post
  Future<Post> updatePost({
    required String postId,
    String? content,
    List<String>? imageUrls,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

      if (content != null) {
        updateData['content'] = content;
      }
      if (imageUrls != null) {
        updateData['image_urls'] = imageUrls;
      }

      final response = await _client
          .from('posts')
          .update(updateData)
          .eq('id', postId)
          .eq('author_id', currentUser.id) // Ensure user owns the post
          .select()
          .single();

      // Get author profile
      final profile = await _client
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', currentUser.id)
          .single();

      // Get like count and status
      final likes = await _client
          .from('post_likes')
          .select('user_id')
          .eq('post_id', postId);

      final isLiked = likes.any(
          (like) => (like['user_id'] as String?) == currentUser.id);

      final commentCount = await _getCommentCount(postId);

      final postRow = <String, dynamic>{
        ...response,
        'author_name': profile['full_name'] as String?,
        'author_avatar_url': profile['avatar_url'] as String?,
        'like_count': likes.length,
        'comment_count': commentCount,
        'is_liked': isLiked,
      };

      return PostMapper.fromRow(postRow, currentUserId: currentUser.id);
    } catch (e) {
      throw Exception('Failed to update post: $e');
    }
  }

  /// Delete a post (soft delete)
  Future<void> deletePost(String postId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('posts')
          .update({
            'deleted_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', postId)
          .eq('author_id', currentUser.id); // Ensure user owns the post
    } catch (e) {
      throw Exception('Failed to delete post: $e');
    }
  }

  /// Like a post
  Future<void> likePost(String postId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client.from('post_likes').insert({
        'post_id': postId,
        'user_id': currentUser.id,
      });
    } catch (e) {
      // Ignore duplicate key errors (already liked)
      if (!e.toString().contains('duplicate') && !e.toString().contains('unique')) {
        throw Exception('Failed to like post: $e');
      }
    }
  }

  /// Unlike a post
  Future<void> unlikePost(String postId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('post_likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', currentUser.id);
    } catch (e) {
      throw Exception('Failed to unlike post: $e');
    }
  }

  /// Toggle like status
  Future<void> toggleLike(String postId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Check if already liked
      final existing = await _client
          .from('post_likes')
          .select()
          .eq('post_id', postId)
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (existing != null) {
        await unlikePost(postId);
      } else {
        await likePost(postId);
      }
    } catch (e) {
      throw Exception('Failed to toggle like: $e');
    }
  }

  /// Repost a post
  Future<void> repostPost(String postId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Check if post exists and is not deleted
      final postResponse = await _client
          .from('posts')
          .select('id, deleted_at')
          .eq('id', postId)
          .maybeSingle();
      
      if (postResponse == null || postResponse['deleted_at'] != null) {
        throw Exception('Post not found');
      }

      // Check if already reposted
      final existing = await _client
          .from('post_reposts')
          .select()
          .eq('original_post_id', postId)
          .eq('reposted_by_id', currentUser.id)
          .maybeSingle();

      if (existing != null) {
        // Already reposted, remove repost (unrepost)
        await _client
            .from('post_reposts')
            .delete()
            .eq('original_post_id', postId)
            .eq('reposted_by_id', currentUser.id);
      } else {
        // Create repost
        await _client.from('post_reposts').insert({
          'original_post_id': postId,
          'reposted_by_id': currentUser.id,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        });
      }
    } catch (e) {
      // Ignore duplicate key errors (already reposted)
      if (!e.toString().contains('duplicate') && !e.toString().contains('unique')) {
        throw Exception('Failed to repost: $e');
      }
    }
  }

  /// Unrepost a post
  Future<void> unrepostPost(String postId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('post_reposts')
          .delete()
          .eq('original_post_id', postId)
          .eq('reposted_by_id', currentUser.id);
    } catch (e) {
      throw Exception('Failed to unrepost: $e');
    }
  }

  /// Get repost count for a post
  Future<int> _getRepostCount(String postId) async {
    try {
      final response = await _client
          .from('post_reposts')
          .select('id')
          .eq('original_post_id', postId);

      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  /// Check if current user has reposted a post
  Future<bool> _isReposted(String postId, String? userId) async {
    if (userId == null) return false;
    try {
      final response = await _client
          .from('post_reposts')
          .select()
          .eq('original_post_id', postId)
          .eq('reposted_by_id', userId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }

  /// Helper: Get comment count for a post
  Future<int> _getCommentCount(String postId) async {
    try {
      final response = await _client
          .from('comments')
          .select('id')
          .eq('post_id', postId);

      // Filter out deleted comments
      final validComments = (response as List)
          .where((comment) => (comment as Map<String, dynamic>)['deleted_at'] == null)
          .toList();

      return validComments.length;
    } catch (e) {
      return 0;
    }
  }
}

