import '../../domain/entities/comment.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasources/remote/supabase_comment_data_source.dart';

class CommentRepositoryImpl implements CommentRepository {
  final SupabaseCommentDataSource _dataSource;

  CommentRepositoryImpl(this._dataSource);

  @override
  Future<List<Comment>> getComments(String postId) async {
    return _dataSource.getComments(postId);
  }

  @override
  Future<Comment?> getComment(String commentId) async {
    return _dataSource.getComment(commentId);
  }

  @override
  Future<Comment> addComment({
    required String postId,
    required String content,
    String? parentId,
  }) async {
    return _dataSource.addComment(
      postId: postId,
      content: content,
      parentId: parentId,
    );
  }

  @override
  Future<Comment> updateComment({
    required String commentId,
    required String content,
  }) async {
    return _dataSource.updateComment(
      commentId: commentId,
      content: content,
    );
  }

  @override
  Future<void> deleteComment(String commentId) async {
    return _dataSource.deleteComment(commentId);
  }
}
