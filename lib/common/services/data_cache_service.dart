class DataCacheService {
  DataCacheService._internal();
  static final DataCacheService instance = DataCacheService._internal();

  final Map<String, dynamic> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheExpiry = Duration(minutes: 5);
  static const int _maxCacheSize = 50;

  void set(String key, dynamic value) {
    _cache[key] = value;
    _cacheTimestamps[key] = DateTime.now();

    if (_cache.length > _maxCacheSize) {
      final oldestKey = _cacheTimestamps.entries
          .reduce((a, b) => a.value.isBefore(b.value) ? a : b)
          .key;
      _cache.remove(oldestKey);
      _cacheTimestamps.remove(oldestKey);
    }
  }

  T? get<T>(String key) {
    final timestamp = _cacheTimestamps[key];
    if (timestamp == null) {
      return null;
    }

    if (DateTime.now().difference(timestamp) > _cacheExpiry) {
      _cache.remove(key);
      _cacheTimestamps.remove(key);
      return null;
    }

    final value = _cache[key];
    if (value is T) {
      return value;
    }
    return null;
  }

  void clear() {
    _cache.clear();
    _cacheTimestamps.clear();
  }

  void remove(String key) {
    _cache.remove(key);
    _cacheTimestamps.remove(key);
  }
}

