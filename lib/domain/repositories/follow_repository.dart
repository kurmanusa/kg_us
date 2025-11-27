abstract class FollowRepository {
  /// Check if a user is following another user
  Future<bool> isFollowing(String followerId, String followingId);

  /// Follow a user
  Future<void> follow(String followerId, String followingId);

  /// Unfollow a user
  Future<void> unfollow(String followerId, String followingId);

  /// Get count of users following a user
  Future<int> getFollowerCount(String userId);

  /// Get count of users a user is following
  Future<int> getFollowingCount(String userId);

  /// Get list of user IDs that a user is following
  Future<List<String>> getFollowing(String userId);

  /// Get list of user IDs that follow a user
  Future<List<String>> getFollowers(String userId);
}
