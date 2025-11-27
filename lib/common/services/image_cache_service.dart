class ImageCacheService {
  ImageCacheService._internal();
  static final ImageCacheService instance = ImageCacheService._internal();

  final Map<String, bool> _loadedImages = {};
  static const int _maxCacheSize = 100;

  void markImageLoaded(String url) {
    if (_loadedImages.length >= _maxCacheSize) {
      final firstKey = _loadedImages.keys.first;
      _loadedImages.remove(firstKey);
    }
    _loadedImages[url] = true;
  }

  bool isImageLoaded(String url) {
    return _loadedImages.containsKey(url);
  }

  void clearCache() {
    _loadedImages.clear();
  }
}

