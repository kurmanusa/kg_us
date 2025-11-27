import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalFollowStorage {
  LocalFollowStorage._internal();

  static final LocalFollowStorage instance = LocalFollowStorage._internal();

  static const String _keyFollowing = 'user_following';

  Future<void> saveFollowing(String userId, Set<String> following) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_keyFollowing}_$userId';
    final jsonList = following.toList();
    await prefs.setStringList(key, jsonList);
  }

  Future<Set<String>> loadFollowing(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_keyFollowing}_$userId';
    final list = prefs.getStringList(key);
    if (list == null) return <String>{};
    return list.toSet();
  }

  Future<void> clearFollowing(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_keyFollowing}_$userId';
    await prefs.remove(key);
  }

  Future<void> saveAllFollowing(Map<String, Set<String>> allFollowing) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonMap = <String, dynamic>{};
    for (final entry in allFollowing.entries) {
      jsonMap[entry.key] = entry.value.toList();
    }
    await prefs.setString(_keyFollowing, jsonEncode(jsonMap));
  }

  Future<Map<String, Set<String>>> loadAllFollowing() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyFollowing);
    if (jsonString == null) return <String, Set<String>>{};
    try {
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      final result = <String, Set<String>>{};
      for (final entry in jsonMap.entries) {
        result[entry.key] = (entry.value as List<dynamic>).map((e) => e as String).toSet();
      }
      return result;
    } catch (_) {
      return <String, Set<String>>{};
    }
  }

  Future<void> clearAllFollowing() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFollowing);
  }
}

