import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/local_follow_storage.dart';
import '../../features/notifications/notification_repository.dart';
import '../../data/datasources/remote/supabase_follow_data_source.dart';
import '../../data/repositories/follow_repository_impl.dart';

class FollowRepository {
  FollowRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseFollowDataSource(client);
      _impl = FollowRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
    }
  }

  static final FollowRepository instance = FollowRepository._internal();

  FollowRepositoryImpl? _impl;
  final Map<String, Set<String>> _following = {};

  Future<void> _saveToStorage() async {
    await LocalFollowStorage.instance.saveAllFollowing(_following);
  }

  Future<void> loadFromStorage() async {
    final stored = await LocalFollowStorage.instance.loadAllFollowing();
    _following.clear();
    _following.addAll(stored);
  }

  /// Check if following (synchronous - returns from cache or mock)
  bool isFollowing(String followerId, String followingId) {
    if (_impl != null) {
      // Force async usage - return false
      return false;
    }
    return _following[followerId]?.contains(followingId) ?? false;
  }

  /// Check if following asynchronously (use this when Supabase is available)
  Future<bool> isFollowingAsync(String followerId, String followingId) async {
    if (_impl != null) {
      return _impl!.isFollowing(followerId, followingId);
    }
    return isFollowing(followerId, followingId);
  }

  Future<void> follow(String followerId, String followingId) async {
    if (_impl != null) {
      await _impl!.follow(followerId, followingId);
      // Send notification
      await NotificationRepository.instance.notifyFollow(followerId, followingId);
      return;
    }

    // Mock implementation
    if (followerId == followingId) return;
    
    _following.putIfAbsent(followerId, () => <String>{});
    _following[followerId]!.add(followingId);
    await _saveToStorage();
    await NotificationRepository.instance.notifyFollow(followerId, followingId);
  }

  Future<void> unfollow(String followerId, String followingId) async {
    if (_impl != null) {
      await _impl!.unfollow(followerId, followingId);
      return;
    }

    // Mock implementation
    _following[followerId]?.remove(followingId);
    await _saveToStorage();
  }

  /// Get following count (synchronous - returns from cache or mock)
  int getFollowingCount(String userId) {
    if (_impl != null) {
      // Force async usage - return 0
      return 0;
    }
    return _following[userId]?.length ?? 0;
  }

  /// Get following count asynchronously
  Future<int> getFollowingCountAsync(String userId) async {
    if (_impl != null) {
      return _impl!.getFollowingCount(userId);
    }
    return getFollowingCount(userId);
  }

  /// Get follower count (synchronous - returns from cache or mock)
  int getFollowerCount(String userId) {
    if (_impl != null) {
      // Force async usage - return 0
      return 0;
    }
    return _following.entries
        .where((e) => e.value.contains(userId))
        .length;
  }

  /// Get follower count asynchronously
  Future<int> getFollowerCountAsync(String userId) async {
    if (_impl != null) {
      return _impl!.getFollowerCount(userId);
    }
    return getFollowerCount(userId);
  }

  /// Get following list (synchronous - returns from cache or mock)
  List<String> getFollowing(String userId) {
    if (_impl != null) {
      // Force async usage - return empty
      return [];
    }
    return _following[userId]?.toList() ?? [];
  }

  /// Get following list asynchronously
  Future<List<String>> getFollowingAsync(String userId) async {
    if (_impl != null) {
      return _impl!.getFollowing(userId);
    }
    return getFollowing(userId);
  }

  /// Get followers list (synchronous - returns from cache or mock)
  List<String> getFollowers(String userId) {
    if (_impl != null) {
      // Force async usage - return empty
      return [];
    }
    return _following.entries
        .where((e) => e.value.contains(userId))
        .map((e) => e.key)
        .toList();
  }

  /// Get followers list asynchronously
  Future<List<String>> getFollowersAsync(String userId) async {
    if (_impl != null) {
      return _impl!.getFollowers(userId);
    }
    return getFollowers(userId);
  }
}

