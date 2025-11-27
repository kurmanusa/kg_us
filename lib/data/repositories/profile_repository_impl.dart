import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/remote/supabase_profile_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SupabaseProfileDataSource _dataSource;

  ProfileRepositoryImpl(this._dataSource);

  @override
  Future<Profile?> getProfile(String userId) async {
    return _dataSource.getProfile(userId);
  }

  @override
  Future<List<Profile>> getProfiles(List<String> userIds) async {
    return _dataSource.getProfiles(userIds);
  }

  @override
  Future<List<Profile>> searchProfiles(String query, {int limit = 20}) async {
    return _dataSource.searchProfiles(query, limit: limit);
  }

  @override
  Future<Profile> createProfile({
    required String userId,
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    String? countryOrigin,
    String? currentCountry,
    String? city,
  }) async {
    return _dataSource.createProfile(
      userId: userId,
      username: username,
      fullName: fullName,
      avatarUrl: avatarUrl,
      bio: bio,
      countryOrigin: countryOrigin,
      currentCountry: currentCountry,
      city: city,
    );
  }

  @override
  Future<Profile> updateProfile({
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    String? countryOrigin,
    String? currentCountry,
    String? city,
  }) async {
    return _dataSource.updateProfile(
      username: username,
      fullName: fullName,
      avatarUrl: avatarUrl,
      bio: bio,
      countryOrigin: countryOrigin,
      currentCountry: currentCountry,
      city: city,
    );
  }

  @override
  Future<List<Profile>> getAllProfiles({int limit = 100, int offset = 0}) async {
    return _dataSource.getAllProfiles(limit: limit, offset: offset);
  }
}
