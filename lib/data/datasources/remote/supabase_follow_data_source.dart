import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseFollowDataSource {
  final SupabaseClient _client;

  SupabaseFollowDataSource(this._client);

  /// Check if a user is following another user
  Future<bool> isFollowing(String followerId, String followingId) async {
    try {
      final response = await _client
          .from('follows')
          .select()
          .eq('follower_id', followerId)
          .eq('following_id', followingId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      throw Exception('Failed to check follow status: $e');
    }
  }

  /// Follow a user
  Future<void> follow(String followerId, String followingId) async {
    try {
      if (followerId == followingId) {
        throw Exception('Cannot follow yourself');
      }

      await _client.from('follows').insert({
        'follower_id': followerId,
        'following_id': followingId,
      });
    } catch (e) {
      // Ignore duplicate key errors (already following)
      if (!e.toString().contains('duplicate') && !e.toString().contains('unique')) {
        throw Exception('Failed to follow user: $e');
      }
    }
  }

  /// Unfollow a user
  Future<void> unfollow(String followerId, String followingId) async {
    try {
      await _client
          .from('follows')
          .delete()
          .eq('follower_id', followerId)
          .eq('following_id', followingId);
    } catch (e) {
      throw Exception('Failed to unfollow user: $e');
    }
  }

  /// Get count of users following a user
  Future<int> getFollowerCount(String userId) async {
    try {
      final response = await _client
          .from('follows')
          .select('follower_id')
          .eq('following_id', userId);

      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  /// Get count of users a user is following
  Future<int> getFollowingCount(String userId) async {
    try {
      final response = await _client
          .from('follows')
          .select('following_id')
          .eq('follower_id', userId);

      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  /// Get list of user IDs that a user is following
  Future<List<String>> getFollowing(String userId) async {
    try {
      final response = await _client
          .from('follows')
          .select('following_id')
          .eq('follower_id', userId);

      return (response as List)
          .map((row) => (row as Map<String, dynamic>)['following_id'] as String)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get list of user IDs that follow a user
  Future<List<String>> getFollowers(String userId) async {
    try {
      final response = await _client
          .from('follows')
          .select('follower_id')
          .eq('following_id', userId);

      return (response as List)
          .map((row) => (row as Map<String, dynamic>)['follower_id'] as String)
          .toList();
    } catch (e) {
      return [];
    }
  }
}
