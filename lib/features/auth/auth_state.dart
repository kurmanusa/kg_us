import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../../common/models/user_model.dart';
import '../../common/services/local_auth_storage.dart';
import '../../common/repositories/user_repository.dart';
import '../../data/mappers/profile_legacy_adapter.dart';

class AuthState extends ChangeNotifier {
  static final AuthState instance = AuthState._internal();

  AuthState._internal() {
    _initAuthListener();
  }

  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  /// Initialize auth state listener for session changes
  void _initAuthListener() {
    try {
      final supabase = Supabase.instance;
      supabase.client.auth.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session == null) {
          // Session expired or user logged out
          _currentUser = null;
          notifyListeners();
        } else {
          // Session restored or refreshed
          _loadUserFromSupabase(session.user.id);
        }
      });
    } catch (e) {
      debugPrint('Failed to initialize auth listener: $e');
    }
  }

  /// Load user from Supabase by user ID
  Future<void> _loadUserFromSupabase(String userId) async {
    try {
      final user = await UserRepository.instance.getByIdAsync(userId);
      if (user != null) {
        _currentUser = user;
        UserRepository.instance.addOrUpdateUser(user);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to load user from Supabase: $e');
    }
  }

  /// Refresh the current session
  Future<void> refreshSession() async {
    try {
      final supabase = Supabase.instance;
      final session = supabase.client.auth.currentSession;
      
      if (session != null) {
        final refreshedSession = await supabase.client.auth.refreshSession();
        if (refreshedSession.session != null) {
          await _loadUserFromSupabase(refreshedSession.session!.user.id);
        }
      }
    } catch (e) {
      debugPrint('Failed to refresh session: $e');
      // If refresh fails, clear user
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> loginMock({
    required String email,
    required String password,
    String name = '',
    String state = 'CA',
  }) async {
    try {
      final supabase = Supabase.instance;
      
      // Step 1: Sign in with Supabase Auth
      final response = await supabase.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Invalid email or password');
      }
      
      final userId = response.user!.id;
      
      // Step 2: Load user profile from Supabase
      final user = await UserRepository.instance.getByIdAsync(userId);
      
      if (user == null) {
        // User doesn't exist in Supabase - don't allow login
        throw Exception('User profile not found. Please register first.');
      }
      
      _currentUser = user;
      UserRepository.instance.addOrUpdateUser(user);
      // Don't save to local storage - will be loaded from Supabase on restart
      
      notifyListeners();
    } catch (e) {
      // Re-throw with clearer message
      if (e.toString().contains('Invalid login credentials')) {
        throw Exception('Invalid email or password');
      }
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<void> registerMock({
    required String email,
    required String name,
    required String password,
    String state = 'CA',
  }) async {
    try {
      final supabase = Supabase.instance;
      
      // Step 1: Sign up the user in Supabase Auth
      final response = await supabase.client.auth.signUp(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Failed to create user account');
      }
      
      final userId = response.user!.id;
      
      // Step 2: Create profile in profiles table
      final profileRepo = UserRepository.instance.getProfileRepo();
      if (profileRepo == null) {
        throw Exception('Profile repository not available');
      }
      
      // Generate username from email (before @)
      final username = email.split('@').first;
      
      final profile = await profileRepo.createProfile(
        userId: userId,
        username: username,
        fullName: name,
        currentCountry: state,
      );
      
      // Step 3: Convert profile to User and set as current user
      final user = ProfileLegacyAdapter.toLegacy(profile);
      _currentUser = user;
      UserRepository.instance.addOrUpdateUser(user);
      // Don't save to local storage - will be loaded from Supabase on restart
      
      notifyListeners();
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  Future<void> updateUser(User user) async {
    // Update in Supabase if profile repository is available
    final profileRepo = UserRepository.instance.getProfileRepo();
    if (profileRepo != null) {
      try {
        final profile = await profileRepo.updateProfile(
          fullName: user.name,
          avatarUrl: user.avatarUrl,
          currentCountry: user.state,
        );
        // Update local user with the profile data from Supabase
        final updatedUser = ProfileLegacyAdapter.toLegacy(profile);
        _currentUser = updatedUser;
        UserRepository.instance.addOrUpdateUser(updatedUser);
      } catch (e) {
        debugPrint('Failed to update profile in Supabase: $e');
        // Fallback to local update
        _currentUser = user;
        UserRepository.instance.addOrUpdateUser(user);
      }
    } else {
      // Fallback to local update only
      _currentUser = user;
      UserRepository.instance.addOrUpdateUser(user);
    }
    
    await LocalAuthStorage.instance.saveUser(_currentUser!);
    notifyListeners();
  }

  Future<void> logout() async {
    // Immediately clear local state for instant UI update
    _currentUser = null;
    notifyListeners();
    
    // Clear local storage in background (non-blocking)
    LocalAuthStorage.instance.clearUser().catchError((e) {
      debugPrint('Error clearing local storage: $e');
    });
    
    // Sign out from Supabase in background (non-blocking)
    try {
      final supabase = Supabase.instance;
      // Don't await - let it happen in background
      supabase.client.auth.signOut().catchError((e) {
        debugPrint('Error signing out from Supabase: $e');
      });
    } catch (e) {
      debugPrint('Error initiating Supabase sign out: $e');
    }
  }

  Future<void> loadFromStorage() async {
    // Only load from storage if there's a real Supabase session
    try {
      final supabase = Supabase.instance;
      final session = supabase.client.auth.currentSession;
      
      if (session != null) {
        // Real Supabase session exists, load user from Supabase
        final userId = session.user.id;
        await _loadUserFromSupabase(userId);
      } else {
        // No Supabase session, try to refresh if there's a refresh token
        await refreshSession();
      }
    } catch (e) {
      debugPrint('Failed to load from storage: $e');
      // Supabase not initialized or error, don't restore user
      _currentUser = null;
      notifyListeners();
    }
  }
}
