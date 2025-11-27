import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../models/user_model.dart';
import '../../data/datasources/remote/supabase_profile_data_source.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../data/mappers/profile_legacy_adapter.dart';

class UserRepository {
  UserRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseProfileDataSource(client);
      _profileRepo = ProfileRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _profileRepo = null;
    }
  }

  static final UserRepository instance = UserRepository._internal();

  ProfileRepositoryImpl? _profileRepo;
  final Map<String, User> _users = {};

  /// Get profile repository (for auth use)
  ProfileRepositoryImpl? getProfileRepo() => _profileRepo;

  void addOrUpdateUser(User user) {
    _users[user.id] = user;
  }

  /// Get user by ID (synchronous - returns from cache or mock)
  User? getById(String id) {
    // First check cache
    if (_users.containsKey(id)) {
      return _users[id];
    }
    // If Supabase is available, return null (use async method)
    if (_profileRepo != null) {
      return null;
    }
    return _users[id];
  }

  /// Get user by ID asynchronously (use this when Supabase is available)
  Future<User?> getByIdAsync(String id) async {
    if (_profileRepo != null) {
      final profile = await _profileRepo!.getProfile(id);
      if (profile != null) {
        final user = ProfileLegacyAdapter.toLegacy(profile);
        // Cache it
        _users[id] = user;
        return user;
      }
      return null;
    }
    return getById(id);
  }

  /// Get multiple users by IDs
  Future<List<User>> getByIdsAsync(List<String> ids) async {
    if (_profileRepo != null) {
      final profiles = await _profileRepo!.getProfiles(ids);
      final users = ProfileLegacyAdapter.toLegacyList(profiles);
      // Cache them
      for (final user in users) {
        _users[user.id] = user;
      }
      return users;
    }
    return ids.map((id) => getById(id)).whereType<User>().toList();
  }

  /// Search users
  Future<List<User>> searchUsers(String query) async {
    if (_profileRepo != null) {
      final profiles = await _profileRepo!.searchProfiles(query);
      final users = ProfileLegacyAdapter.toLegacyList(profiles);
      // Cache them
      for (final user in users) {
        _users[user.id] = user;
      }
      return users;
    }
    // Mock search
    final queryLower = query.toLowerCase();
    return _users.values
        .where((u) => u.name.toLowerCase().contains(queryLower))
        .toList();
  }

  List<User> getAll() => _users.values.toList();

  void seedMockUsers() {
    _users['user_aizada'] = User(
      id: 'user_aizada',
      name: 'Aizada',
      email: 'aizada@example.com',
      state: 'CA',
      avatarUrl: '',
    );

    _users['user_ulan'] = User(
      id: 'user_ulan',
      name: 'Ulan',
      email: 'ulan@example.com',
      state: 'NY',
      avatarUrl: '',
    );

    _users['user_aigerim'] = User(
      id: 'user_aigerim',
      name: 'Aigerim',
      email: 'aigerim@example.com',
      state: 'WA',
      avatarUrl: '',
    );

    _users['user1'] = User(
      id: 'user1',
      name: 'Askar',
      email: 'askar@example.com',
      state: 'NY',
      avatarUrl: '',
    );

    _users['user2'] = User(
      id: 'user2',
      name: 'Aibek',
      email: 'aibek@example.com',
      state: 'CA',
      avatarUrl: '',
    );

    _users['user3'] = User(
      id: 'user3',
      name: 'Nargiza',
      email: 'nargiza@example.com',
      state: 'TX',
      avatarUrl: '',
    );

    _users['user4'] = User(
      id: 'user4',
      name: 'Bermet',
      email: 'bermet@example.com',
      state: 'CA',
      avatarUrl: '',
    );

    _users['user5'] = User(
      id: 'user5',
      name: 'Erlan',
      email: 'erlan@example.com',
      state: 'NY',
      avatarUrl: '',
    );

    _users['user6'] = User(
      id: 'user6',
      name: 'Gulnara',
      email: 'gulnara@example.com',
      state: 'NY',
      avatarUrl: '',
    );

    _users['user7'] = User(
      id: 'user7',
      name: 'Kubat',
      email: 'kubat@example.com',
      state: 'WA',
      avatarUrl: '',
    );

    _users['user8'] = User(
      id: 'user8',
      name: 'Madina',
      email: 'madina@example.com',
      state: 'TX',
      avatarUrl: '',
    );

    _users['user9'] = User(
      id: 'user9',
      name: 'Ruslan',
      email: 'ruslan@example.com',
      state: 'CA',
      avatarUrl: '',
    );
  }
}

