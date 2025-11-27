class BookmarkRepository {
  BookmarkRepository._internal();

  static final BookmarkRepository instance = BookmarkRepository._internal();

  final Set<String> _bookmarkedPosts = {};
  final Set<String> _bookmarkedClassifieds = {};

  bool isPostBookmarked(String postId) {
    return _bookmarkedPosts.contains(postId);
  }

  bool isClassifiedBookmarked(String classifiedId) {
    return _bookmarkedClassifieds.contains(classifiedId);
  }

  void togglePostBookmark(String postId) {
    if (_bookmarkedPosts.contains(postId)) {
      _bookmarkedPosts.remove(postId);
    } else {
      _bookmarkedPosts.add(postId);
    }
  }

  void toggleClassifiedBookmark(String classifiedId) {
    if (_bookmarkedClassifieds.contains(classifiedId)) {
      _bookmarkedClassifieds.remove(classifiedId);
    } else {
      _bookmarkedClassifieds.add(classifiedId);
    }
  }

  List<String> getBookmarkedPosts() {
    return _bookmarkedPosts.toList();
  }

  List<String> getBookmarkedClassifieds() {
    return _bookmarkedClassifieds.toList();
  }
}

