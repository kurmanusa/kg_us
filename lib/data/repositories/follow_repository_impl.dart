import '../../domain/repositories/follow_repository.dart';
import '../datasources/remote/supabase_follow_data_source.dart';

class FollowRepositoryImpl implements FollowRepository {
  final SupabaseFollowDataSource _dataSource;

  FollowRepositoryImpl(this._dataSource);

  @override
  Future<bool> isFollowing(String followerId, String followingId) async {
    return _dataSource.isFollowing(followerId, followingId);
  }

  @override
  Future<void> follow(String followerId, String followingId) async {
    return _dataSource.follow(followerId, followingId);
  }

  @override
  Future<void> unfollow(String followerId, String followingId) async {
    return _dataSource.unfollow(followerId, followingId);
  }

  @override
  Future<int> getFollowerCount(String userId) async {
    return _dataSource.getFollowerCount(userId);
  }

  @override
  Future<int> getFollowingCount(String userId) async {
    return _dataSource.getFollowingCount(userId);
  }

  @override
  Future<List<String>> getFollowing(String userId) async {
    return _dataSource.getFollowing(userId);
  }

  @override
  Future<List<String>> getFollowers(String userId) async {
    return _dataSource.getFollowers(userId);
  }
}
