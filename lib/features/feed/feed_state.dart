import 'dart:async';
import 'package:flutter/foundation.dart';
import '../auth/auth_state.dart';
import '../../common/repositories/block_repository.dart';
import 'post_model.dart';
import 'post_repository.dart';

/// FeedState manages the feed posts with optimistic updates and efficient state management
class FeedState extends ChangeNotifier {
  FeedState() {
    _initialize();
  }

  static FeedState? _instance;
  static FeedState get instance {
    _instance ??= FeedState();
    return _instance!;
  }

  // Posts list - using Map for O(1) updates
  final Map<String, Post> _postsMap = {};
  List<Post> get posts => _postsMap.values.toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  String? _error;
  String? get error => _error;

  // Pagination
  int _currentOffset = 0;
  static const int _pageSize = 20;
  DateTime? _newestPostTime;

  // Optimistic updates tracking
  final Map<String, _PendingLikeUpdate> _pendingLikes = {};

  void _initialize() {
    loadFeed();
  }

  /// Load initial feed
  Future<void> loadFeed({bool forceRefresh = false}) async {
    if (_isLoading && !forceRefresh) return;

    final stopwatch = Stopwatch()..start();
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (forceRefresh) {
        _currentOffset = 0;
        _newestPostTime = null;
        _postsMap.clear();
      }

      final allPosts = await PostRepository.instance.getFeed(
        limit: _pageSize,
        offset: _currentOffset,
      );

      final currentUser = AuthState.instance.currentUser;
      final filteredPosts = currentUser != null
          ? allPosts.where((post) => !BlockRepository.instance.isBlocked(post.userId)).toList()
          : allPosts;

      // Update posts map
      for (final post in filteredPosts) {
        // If there's a pending optimistic update, merge it
        if (_pendingLikes.containsKey(post.id)) {
          final pending = _pendingLikes[post.id]!;
          if (pending.isApplied) {
            _postsMap[post.id] = post.copyWith(
              isLiked: pending.newIsLiked,
              likeCount: pending.newLikeCount,
            );
          } else {
            _postsMap[post.id] = post;
          }
        } else {
          _postsMap[post.id] = post;
        }
      }

      if (_newestPostTime == null && filteredPosts.isNotEmpty) {
        _newestPostTime = filteredPosts.first.createdAt;
      }

      _hasMore = filteredPosts.length >= _pageSize;
      _currentOffset = _postsMap.length;

      stopwatch.stop();
      if (kDebugMode) {
        debugPrint('Feed loaded in ${stopwatch.elapsedMilliseconds}ms');
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        debugPrint('Feed load error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh: fetch only new posts
  Future<void> refreshFeed() async {
    if (_isRefreshing) return;

    final stopwatch = Stopwatch()..start();
    _isRefreshing = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch posts newer than the newest we have
      List<Post> newPosts = [];
      
      if (_newestPostTime != null) {
        // Fetch posts created after our newest post
        final allPosts = await PostRepository.instance.getFeed(limit: 50, offset: 0);
        newPosts = allPosts.where((post) => post.createdAt.isAfter(_newestPostTime!)).toList();
      } else {
        // If we don't have a reference time, reload from beginning
        await loadFeed(forceRefresh: true);
        stopwatch.stop();
        if (kDebugMode) {
          debugPrint('Feed refreshed in ${stopwatch.elapsedMilliseconds}ms');
        }
        _isRefreshing = false;
        notifyListeners();
        return;
      }

      final currentUser = AuthState.instance.currentUser;
      final filteredPosts = currentUser != null
          ? newPosts.where((post) => !BlockRepository.instance.isBlocked(post.userId)).toList()
          : newPosts;

      // Prepend new posts to map
      for (final post in filteredPosts) {
        if (!_postsMap.containsKey(post.id)) {
          _postsMap[post.id] = post;
        }
      }

      if (filteredPosts.isNotEmpty) {
        _newestPostTime = filteredPosts.first.createdAt;
      }

      stopwatch.stop();
      if (kDebugMode) {
        debugPrint('Feed refreshed in ${stopwatch.elapsedMilliseconds}ms (${filteredPosts.length} new posts)');
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        debugPrint('Feed refresh error: $e');
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Load more posts (infinite scroll)
  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;
    await loadFeed();
  }

  /// Optimistic like update - instant UI update
  Future<void> toggleLikeOptimistic(String postId) async {
    final post = _postsMap[postId];
    if (post == null) return;

    final currentIsLiked = post.isLiked;
    final newIsLiked = !currentIsLiked;
    final newLikeCount = newIsLiked ? post.likeCount + 1 : post.likeCount - 1;

    // Store original state for rollback
    final pendingUpdate = _PendingLikeUpdate(
      postId: postId,
      originalIsLiked: currentIsLiked,
      originalLikeCount: post.likeCount,
      newIsLiked: newIsLiked,
      newLikeCount: newLikeCount,
      isApplied: true,
    );
    _pendingLikes[postId] = pendingUpdate;

    // Apply optimistic update immediately
    _postsMap[postId] = post.copyWith(
      isLiked: newIsLiked,
      likeCount: newLikeCount,
    );
    notifyListeners();

    // Send to backend in background (don't await)
    PostRepository.instance.toggleLike(postId).catchError((e) {
      // Failed - revert optimistic update
      if (kDebugMode) {
        debugPrint('Like failed, reverting: $e');
      }
      
      if (_postsMap.containsKey(postId)) {
        _postsMap[postId] = post.copyWith(
          isLiked: pendingUpdate.originalIsLiked,
          likeCount: pendingUpdate.originalLikeCount,
        );
        _pendingLikes.remove(postId);
        notifyListeners();
      }
      
      // Re-throw for caller to handle UI feedback if needed
      throw e;
    }).then((_) {
      // Success - remove pending update, sync will happen via normal refresh
      _pendingLikes.remove(postId);
    });
  }

  /// Update a single post (e.g., after edit/delete)
  void updatePost(Post post) {
    _postsMap[post.id] = post;
    notifyListeners();
  }

  /// Remove a post (e.g., after delete)
  void removePost(String postId) {
    _postsMap.remove(postId);
    notifyListeners();
  }

  /// Add a new post (e.g., after creation)
  void addPost(Post post) {
    _postsMap[post.id] = post;
    if (_newestPostTime == null || post.createdAt.isAfter(_newestPostTime!)) {
      _newestPostTime = post.createdAt;
    }
    notifyListeners();
  }

  /// Get a specific post
  Post? getPost(String postId) {
    return _postsMap[postId];
  }

  @override
  void dispose() {
    _instance = null;
    super.dispose();
  }
}

/// Tracks pending optimistic like updates
class _PendingLikeUpdate {
  final String postId;
  final bool originalIsLiked;
  final int originalLikeCount;
  final bool newIsLiked;
  final int newLikeCount;
  final bool isApplied;

  _PendingLikeUpdate({
    required this.postId,
    required this.originalIsLiked,
    required this.originalLikeCount,
    required this.newIsLiked,
    required this.newLikeCount,
    required this.isApplied,
  });
}

