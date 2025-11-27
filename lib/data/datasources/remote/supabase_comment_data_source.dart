import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/comment.dart';
import '../../mappers/comment_mapper.dart';

class SupabaseCommentDataSource {
  final SupabaseClient _client;

  SupabaseCommentDataSource(this._client);

  /// Get all comments for a post
  Future<List<Comment>> getComments(String postId) async {
    try {
      final response = await _client
          .from('comments')
          .select('''
            id,
            post_id,
            author_id,
            parent_id,
            content,
            created_at,
            deleted_at,
            profiles!comments_author_id_fkey (
              id,
              full_name,
              avatar_url
            )
          ''')
          .eq('post_id', postId)
          .filter('deleted_at', 'is', null)
          .order('created_at', ascending: true);

      final List<Comment> comments = [];

      for (final row in response) {
        // Filter out deleted comments
        if (row['deleted_at'] != null) {
          continue;
        }

        final profile = (row['profiles'] as Map<String, dynamic>?);

        final commentRow = <String, dynamic>{
          'id': row['id'],
          'post_id': row['post_id'],
          'author_id': row['author_id'],
          'parent_id': row['parent_id'],
          'content': row['content'],
          'created_at': row['created_at'],
          'deleted_at': row['deleted_at'],
          'author_name': profile?['full_name'] as String?,
          'author_avatar_url': profile?['avatar_url'] as String?,
        };

        comments.add(CommentMapper.fromRow(commentRow));
      }

      return comments;
    } catch (e) {
      throw Exception('Failed to fetch comments: $e');
    }
  }

  /// Get a single comment by ID
  Future<Comment?> getComment(String commentId) async {
    try {
      final response = await _client
          .from('comments')
          .select('''
            id,
            post_id,
            author_id,
            parent_id,
            content,
            created_at,
            deleted_at,
            profiles!comments_author_id_fkey (
              id,
              full_name,
              avatar_url
            )
          ''')
          .eq('id', commentId)
          .single();

      // Check if comment is deleted
      if (response['deleted_at'] != null) {
        return null;
      }

      final profile = (response['profiles'] as Map<String, dynamic>?);

      final commentRow = <String, dynamic>{
        'id': response['id'],
        'post_id': response['post_id'],
        'author_id': response['author_id'],
        'parent_id': response['parent_id'],
        'content': response['content'],
        'created_at': response['created_at'],
        'deleted_at': response['deleted_at'],
        'author_name': profile?['full_name'] as String?,
        'author_avatar_url': profile?['avatar_url'] as String?,
      };

      return CommentMapper.fromRow(commentRow);
    } catch (e) {
      if (e.toString().contains('PGRST116')) {
        // Not found
        return null;
      }
      throw Exception('Failed to fetch comment: $e');
    }
  }

  /// Add a new comment
  Future<Comment> addComment({
    required String postId,
    required String content,
    String? parentId,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now().toUtc();

      final response = await _client.from('comments').insert({
        'post_id': postId,
        'author_id': currentUser.id,
        'parent_id': parentId,
        'content': content,
        'created_at': now.toIso8601String(),
      }).select('''
        id,
        post_id,
        author_id,
        parent_id,
        content,
        created_at,
        deleted_at
      ''').single();

      // Get author profile
      final profile = await _client
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', currentUser.id)
          .single();

      final commentRow = <String, dynamic>{
        ...response,
        'author_name': profile['full_name'] as String?,
        'author_avatar_url': profile['avatar_url'] as String?,
      };

      return CommentMapper.fromRow(commentRow);
    } catch (e) {
      throw Exception('Failed to create comment: $e');
    }
  }

  /// Update a comment
  Future<Comment> updateComment({
    required String commentId,
    required String content,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final response = await _client
          .from('comments')
          .update({
            'content': content,
          })
          .eq('id', commentId)
          .eq('author_id', currentUser.id) // Ensure user owns the comment
          .select()
          .single();

      // Get author profile
      final profile = await _client
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', currentUser.id)
          .single();

      final commentRow = <String, dynamic>{
        ...response,
        'author_name': profile['full_name'] as String?,
        'author_avatar_url': profile['avatar_url'] as String?,
      };

      return CommentMapper.fromRow(commentRow);
    } catch (e) {
      throw Exception('Failed to update comment: $e');
    }
  }

  /// Delete a comment (soft delete)
  Future<void> deleteComment(String commentId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('comments')
          .update({
            'deleted_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', commentId)
          .eq('author_id', currentUser.id); // Ensure user owns the comment
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }
}
