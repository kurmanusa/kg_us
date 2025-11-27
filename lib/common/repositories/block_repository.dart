import '../services/local_block_storage.dart';

class BlockRepository {
  BlockRepository._internal();
  static final BlockRepository instance = BlockRepository._internal();

  final Set<String> _blockedUsers = {};

  Future<void> loadFromStorage() async {
    final stored = await LocalBlockStorage.instance.loadBlockedUsers();
    _blockedUsers.clear();
    _blockedUsers.addAll(stored);
  }

  bool isBlocked(String userId) {
    return _blockedUsers.contains(userId);
  }

  Future<void> blockUser(String userId) async {
    _blockedUsers.add(userId);
    await LocalBlockStorage.instance.saveBlockedUsers(_blockedUsers.toList());
  }

  Future<void> unblockUser(String userId) async {
    _blockedUsers.remove(userId);
    await LocalBlockStorage.instance.saveBlockedUsers(_blockedUsers.toList());
  }

  List<String> getBlockedUsers() {
    return _blockedUsers.toList();
  }
}

