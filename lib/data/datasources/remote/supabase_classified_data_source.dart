import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/classified.dart';
import '../../mappers/classified_mapper.dart';

class SupabaseClassifiedDataSource {
  final SupabaseClient _client;

  SupabaseClassifiedDataSource(this._client);

  /// Get all classifieds with filters
  Future<List<Classified>> getClassifieds({
    String? communityId,
    String? category,
    String? locationCountry,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var query = _client
          .from('classifieds')
          .select()
          .eq('is_active', true);

      if (communityId != null) {
        query = query.eq('community_id', communityId);
      }
      if (category != null) {
        query = query.eq('category', category);
      }
      if (locationCountry != null) {
        query = query.eq('location_country', locationCountry);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((row) => ClassifiedMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch classifieds: $e');
    }
  }

  /// Get a single classified by ID
  Future<Classified?> getClassified(String classifiedId) async {
    try {
      final response = await _client
          .from('classifieds')
          .select()
          .eq('id', classifiedId)
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return ClassifiedMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to fetch classified: $e');
    }
  }

  /// Get classifieds by user
  Future<List<Classified>> getClassifiedsByUser(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _client
          .from('classifieds')
          .select()
          .eq('author_id', userId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((row) => ClassifiedMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch user classifieds: $e');
    }
  }

  /// Create a new classified
  Future<Classified> createClassified({
    required String title,
    String? body,
    double? price,
    String currency = 'USD',
    String? category,
    String? communityId,
    String? locationCountry,
    String? locationCity,
    String? contactPhone,
    String? contactTelegram,
    String? contactWhatsapp,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now().toUtc();

      final response = await _client.from('classifieds').insert({
        'author_id': currentUser.id,
        'community_id': communityId,
        'title': title,
        'body': body,
        'price': price,
        'currency': currency,
        'category': category,
        'location_country': locationCountry,
        'location_city': locationCity,
        'contact_phone': contactPhone,
        'contact_telegram': contactTelegram,
        'contact_whatsapp': contactWhatsapp,
        'is_active': true,
        'created_at': now.toIso8601String(),
      }).select().single();

      return ClassifiedMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to create classified: $e');
    }
  }

  /// Update a classified
  Future<Classified> updateClassified({
    required String classifiedId,
    String? title,
    String? body,
    double? price,
    String? currency,
    String? category,
    String? locationCountry,
    String? locationCity,
    String? contactPhone,
    String? contactTelegram,
    String? contactWhatsapp,
    bool? isActive,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

      if (title != null) updateData['title'] = title;
      if (body != null) updateData['body'] = body;
      if (price != null) updateData['price'] = price;
      if (currency != null) updateData['currency'] = currency;
      if (category != null) updateData['category'] = category;
      if (locationCountry != null) updateData['location_country'] = locationCountry;
      if (locationCity != null) updateData['location_city'] = locationCity;
      if (contactPhone != null) updateData['contact_phone'] = contactPhone;
      if (contactTelegram != null) updateData['contact_telegram'] = contactTelegram;
      if (contactWhatsapp != null) updateData['contact_whatsapp'] = contactWhatsapp;
      if (isActive != null) updateData['is_active'] = isActive;

      final response = await _client
          .from('classifieds')
          .update(updateData)
          .eq('id', classifiedId)
          .eq('author_id', currentUser.id)
          .select()
          .single();

      return ClassifiedMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to update classified: $e');
    }
  }

  /// Delete a classified (set is_active to false)
  Future<void> deleteClassified(String classifiedId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('classifieds')
          .update({
            'is_active': false,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', classifiedId)
          .eq('author_id', currentUser.id);
    } catch (e) {
      throw Exception('Failed to delete classified: $e');
    }
  }
}
