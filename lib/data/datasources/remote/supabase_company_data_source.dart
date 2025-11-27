import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../domain/entities/company.dart';
import '../../mappers/company_mapper.dart';

class SupabaseCompanyDataSource {
  final SupabaseClient _client;

  SupabaseCompanyDataSource(this._client);

  /// Get all companies with filters
  Future<List<Company>> getCompanies({
    String? communityId,
    String? category,
    String? locationCountry,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var query = _client.from('companies').select();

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
          .map((row) => CompanyMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch companies: $e');
    }
  }

  /// Get a single company by ID
  Future<Company?> getCompany(String companyId) async {
    try {
      final response = await _client
          .from('companies')
          .select()
          .eq('id', companyId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return CompanyMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to fetch company: $e');
    }
  }

  /// Get companies by owner
  Future<List<Company>> getCompaniesByOwner(
    String ownerId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _client
          .from('companies')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((row) => CompanyMapper.fromRow(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch owner companies: $e');
    }
  }

  /// Create a new company
  Future<Company> createCompany({
    required String name,
    String? description,
    String? logoUrl,
    String? website,
    String? category,
    String? communityId,
    String? phone,
    String? email,
    String? address,
    String? locationCountry,
    String? locationCity,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now().toUtc();

      final response = await _client.from('companies').insert({
        'owner_id': currentUser.id,
        'community_id': communityId,
        'name': name,
        'description': description,
        'logo_url': logoUrl,
        'website': website,
        'category': category,
        'phone': phone,
        'email': email,
        'address': address,
        'location_country': locationCountry,
        'location_city': locationCity,
        'created_at': now.toIso8601String(),
      }).select().single();

      return CompanyMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to create company: $e');
    }
  }

  /// Update a company
  Future<Company> updateCompany({
    required String companyId,
    String? name,
    String? description,
    String? logoUrl,
    String? website,
    String? category,
    String? phone,
    String? email,
    String? address,
    String? locationCountry,
    String? locationCity,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final updateData = <String, dynamic>{};

      if (name != null) updateData['name'] = name;
      if (description != null) updateData['description'] = description;
      if (logoUrl != null) updateData['logo_url'] = logoUrl;
      if (website != null) updateData['website'] = website;
      if (category != null) updateData['category'] = category;
      if (phone != null) updateData['phone'] = phone;
      if (email != null) updateData['email'] = email;
      if (address != null) updateData['address'] = address;
      if (locationCountry != null) updateData['location_country'] = locationCountry;
      if (locationCity != null) updateData['location_city'] = locationCity;

      if (updateData.isEmpty) {
        // No updates, just return current company
        final company = await getCompany(companyId);
        if (company == null) {
          throw Exception('Company not found');
        }
        return company;
      }

      final response = await _client
          .from('companies')
          .update(updateData)
          .eq('id', companyId)
          .eq('owner_id', currentUser.id)
          .select()
          .single();

      return CompanyMapper.fromRow(response);
    } catch (e) {
      throw Exception('Failed to update company: $e');
    }
  }

  /// Delete a company
  Future<void> deleteCompany(String companyId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('companies')
          .delete()
          .eq('id', companyId)
          .eq('owner_id', currentUser.id);
    } catch (e) {
      throw Exception('Failed to delete company: $e');
    }
  }
}
