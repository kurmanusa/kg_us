import 'message_model.dart';

/// Simple in-memory cache for messages by chat ID
class ChatMessagesCache {
  static final ChatMessagesCache instance = ChatMessagesCache._internal();
  
  ChatMessagesCache._internal();
  
  final Map<String, List<Message>> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheValidity = Duration(minutes: 5);
  
  /// Get cached messages for a chat
  List<Message>? getCachedMessages(String chatId) {
    final cached = _cache[chatId];
    final timestamp = _cacheTimestamps[chatId];
    
    if (cached == null || timestamp == null) {
      return null;
    }
    
    // Check if cache is still valid
    if (DateTime.now().difference(timestamp) > _cacheValidity) {
      _cache.remove(chatId);
      _cacheTimestamps.remove(chatId);
      return null;
    }
    
    return cached;
  }
  
  /// Cache messages for a chat
  void cacheMessages(String chatId, List<Message> messages) {
    _cache[chatId] = messages;
    _cacheTimestamps[chatId] = DateTime.now();
  }
  
  /// Add a message to cache optimistically
  void addMessage(String chatId, Message message) {
    final cached = _cache[chatId];
    if (cached != null) {
      // Check if message already exists
      final exists = cached.any((m) => m.id == message.id);
      if (!exists) {
        final updated = List<Message>.from(cached)..add(message);
        _cache[chatId] = updated;
      }
    }
  }
  
  /// Update a message in cache
  void updateMessage(String chatId, Message message) {
    final cached = _cache[chatId];
    if (cached != null) {
      final index = cached.indexWhere((m) => m.id == message.id);
      if (index != -1) {
        final updated = List<Message>.from(cached);
        updated[index] = message;
        _cache[chatId] = updated;
      }
    }
  }
  
  /// Clear cache for a chat
  void clearCache(String chatId) {
    _cache.remove(chatId);
    _cacheTimestamps.remove(chatId);
  }
  
  /// Clear all cache
  void clearAll() {
    _cache.clear();
    _cacheTimestamps.clear();
  }
}

