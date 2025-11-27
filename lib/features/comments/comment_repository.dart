import 'package:supabase_flutter/supabase_flutter.dart';
import 'comment_model.dart';
import '../feed/post_repository.dart';
import '../notifications/notification_repository.dart';
import '../../data/datasources/remote/supabase_comment_data_source.dart';
import '../../data/repositories/comment_repository_impl.dart';
import '../../data/mappers/comment_legacy_adapter.dart';

class CommentRepository {
  CommentRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseCommentDataSource(client);
      _impl = CommentRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
    }
  }

  static final CommentRepository instance = CommentRepository._internal();

  CommentRepositoryImpl? _impl;
  final Map<String, List<Comment>> _store = {};

  /// Get comments (synchronous - returns empty if using Supabase)
  List<Comment> getComments(String postId) {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return _store[postId] ?? [];
  }

  /// Get comments asynchronously (use this when Supabase is available)
  Future<List<Comment>> getCommentsAsync(String postId) async {
    if (_impl != null) {
      final domainComments = await _impl!.getComments(postId);
      return CommentLegacyAdapter.toLegacyList(domainComments);
    }
    return getComments(postId);
  }

  /// Add a comment
  Future<void> addComment(String postId, Comment comment) async {
    if (_impl != null) {
      await _impl!.addComment(
        postId: postId,
        content: comment.text,
        parentId: null,
      );

      // Send notification
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser != null) {
        final post = await PostRepository.instance.getPostAsync(postId);
        if (post != null) {
          await NotificationRepository.instance.notifyComment(
            postId,
            post.userId,
            currentUser.id,
          );
        }
      }
      return;
    }

    // Mock implementation (fallback)
    final list = _store[postId] ?? [];
    list.insert(0, comment);
    _store[postId] = list;

    final post = PostRepository.instance.getPost(postId);
    if (post != null) {
      await NotificationRepository.instance.notifyComment(postId, post.userId, comment.userId);
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId) async {
    if (_impl != null) {
      await _impl!.deleteComment(commentId);
      return;
    }
    // Mock implementation - remove from all stores
    for (final entry in _store.entries) {
      entry.value.removeWhere((c) => c.id == commentId);
    }
  }
}

