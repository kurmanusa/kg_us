import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/profile.dart';
import '../../mappers/profile_mapper.dart';

class SupabaseProfileDataSource {
  final SupabaseClient _client;

  SupabaseProfileDataSource(this._client);

  /// Get a profile by ID
  Future<Profile?> getProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return ProfileMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to fetch profile: $e');
    }
  }

  /// Get multiple profiles by IDs
  Future<List<Profile>> getProfiles(List<String> userIds) async {
    try {
      if (userIds.isEmpty) {
        return [];
      }

      // Fetch profiles one by one or use filter
      // For better performance with many IDs, consider using a stored procedure
      final List<Map<String, dynamic>> allProfiles = [];
      for (final userId in userIds) {
        try {
          final profile = await _client
              .from('profiles')
              .select()
              .eq('id', userId)
              .maybeSingle();
          if (profile != null) {
            allProfiles.add(profile);
          }
        } catch (e) {
          // Continue if one fails
        }
      }
      final response = allProfiles;

      return (response as List)
          .map((row) => ProfileMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch profiles: $e');
    }
  }

  /// Search profiles by name or username
  Future<List<Profile>> searchProfiles(String query, {int limit = 20}) async {
    try {
      final queryLower = query.toLowerCase().trim();
      if (queryLower.isEmpty) {
        return [];
      }

      // Search in full_name and username
      final response = await _client
          .from('profiles')
          .select()
          .or('full_name.ilike.%$queryLower%,username.ilike.%$queryLower%')
          .limit(limit);

      return (response as List)
          .map((row) => ProfileMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to search profiles: $e');
    }
  }

  /// Update current user's profile
  Future<Profile> updateProfile({
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    String? countryOrigin,
    String? currentCountry,
    String? city,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final updateData = <String, dynamic>{};
      if (username != null) updateData['username'] = username;
      if (fullName != null) updateData['full_name'] = fullName;
      if (avatarUrl != null) updateData['avatar_url'] = avatarUrl;
      if (bio != null) updateData['bio'] = bio;
      if (countryOrigin != null) updateData['country_origin'] = countryOrigin;
      if (currentCountry != null) updateData['current_country'] = currentCountry;
      if (city != null) updateData['city'] = city;

      if (updateData.isEmpty) {
        // No updates, just return current profile
        final profile = await getProfile(currentUser.id);
        if (profile == null) {
          throw Exception('Profile not found');
        }
        return profile;
      }

      final response = await _client
          .from('profiles')
          .update(updateData)
          .eq('id', currentUser.id)
          .select()
          .single();

      return ProfileMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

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
  }) async {
    try {
      final profileData = {
        'id': userId,
        'username': username,
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'bio': bio,
        'country_origin': countryOrigin,
        'current_country': currentCountry,
        'city': city,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _client
          .from('profiles')
          .insert(profileData)
          .select()
          .single();

      return ProfileMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to create profile: $e');
    }
  }

  /// Get all profiles (for admin use)
  Future<List<Profile>> getAllProfiles({int limit = 100, int offset = 0}) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((row) => ProfileMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch all profiles: $e');
    }
  }
}
