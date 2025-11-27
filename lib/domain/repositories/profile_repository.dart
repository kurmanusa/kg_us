import '../entities/profile.dart';

abstract class ProfileRepository {
  /// Get a profile by ID
  Future<Profile?> getProfile(String userId);

  /// Get multiple profiles by IDs
  Future<List<Profile>> getProfiles(List<String> userIds);

  /// Search profiles by name or username
  Future<List<Profile>> searchProfiles(String query, {int limit = 20});

  /// Create a new profile
  Future<Profile> createProfile({
    required String userId,
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    String? countryOrigin,
    String? currentCountry,
    String? city,
  });

  /// Update current user's profile
  Future<Profile> updateProfile({
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    String? countryOrigin,
    String? currentCountry,
    String? city,
  });

  /// Get all profiles (for admin use)
  Future<List<Profile>> getAllProfiles({int limit = 100, int offset = 0});
}
