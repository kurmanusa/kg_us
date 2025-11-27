import '../../domain/entities/profile.dart';

class ProfileMapper {
  /// Map a Supabase row to Profile entity
  static Profile fromRow(Map<String, dynamic> row) {
    return Profile(
      id: row['id'] as String,
      username: row['username'] as String?,
      fullName: row['full_name'] as String?,
      avatarUrl: row['avatar_url'] as String?,
      bio: row['bio'] as String?,
      countryOrigin: row['country_origin'] as String?,
      currentCountry: row['current_country'] as String?,
      city: row['city'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  /// Map Profile entity to Supabase insert/update format
  static Map<String, dynamic> toRow(Profile profile) {
    return {
      'id': profile.id,
      'username': profile.username,
      'full_name': profile.fullName,
      'avatar_url': profile.avatarUrl,
      'bio': profile.bio,
      'country_origin': profile.countryOrigin,
      'current_country': profile.currentCountry,
      'city': profile.city,
      'created_at': profile.createdAt.toIso8601String(),
    };
  }
}
