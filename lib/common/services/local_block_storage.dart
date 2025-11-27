import 'package:shared_preferences/shared_preferences.dart';

class LocalBlockStorage {
  LocalBlockStorage._internal();
  static final LocalBlockStorage instance = LocalBlockStorage._internal();

  static const String _keyBlockedUsers = 'blocked_users';

  Future<void> saveBlockedUsers(List<String> userIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyBlockedUsers, userIds);
  }

  Future<List<String>> loadBlockedUsers() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyBlockedUsers) ?? [];
  }
}

