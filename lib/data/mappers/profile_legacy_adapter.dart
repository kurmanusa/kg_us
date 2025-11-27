import '../../common/models/user_model.dart' as legacy;
import '../../domain/entities/profile.dart' as domain;

/// Adapter to convert between legacy User model and domain Profile entity
class ProfileLegacyAdapter {
  /// Convert domain Profile to legacy User
  static legacy.User toLegacy(domain.Profile domainProfile) {
    return legacy.User(
      id: domainProfile.id,
      name: domainProfile.fullName ?? domainProfile.username ?? 'Unknown',
      email: '', // Email is not in profiles table
      state: domainProfile.currentCountry ?? '',
      avatarUrl: domainProfile.avatarUrl ?? '',
    );
  }

  /// Convert legacy User to domain Profile
  static domain.Profile toDomain(legacy.User legacyUser) {
    return domain.Profile(
      id: legacyUser.id,
      fullName: legacyUser.name,
      avatarUrl: legacyUser.avatarUrl,
      currentCountry: legacyUser.state,
      createdAt: DateTime.now(), // Not available in legacy model
    );
  }

  /// Convert list of domain Profiles to legacy Users
  static List<legacy.User> toLegacyList(List<domain.Profile> domainProfiles) {
    return domainProfiles.map(toLegacy).toList();
  }

  /// Convert list of legacy Users to domain Profiles
  static List<domain.Profile> toDomainList(List<legacy.User> legacyUsers) {
    return legacyUsers.map(toDomain).toList();
  }
}

