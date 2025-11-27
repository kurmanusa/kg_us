import '../../domain/entities/company.dart';

class CompanyMapper {
  /// Map a Supabase row to Company entity
  static Company fromRow(Map<String, dynamic> row) {
    return Company(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String,
      communityId: row['community_id'] as String?,
      name: row['name'] as String,
      description: row['description'] as String?,
      logoUrl: row['logo_url'] as String?,
      website: row['website'] as String?,
      category: row['category'] as String?,
      phone: row['phone'] as String?,
      email: row['email'] as String?,
      address: row['address'] as String?,
      locationCountry: row['location_country'] as String?,
      locationCity: row['location_city'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  /// Map Company entity to Supabase insert/update format
  static Map<String, dynamic> toRow(Company company) {
    return {
      'id': company.id,
      'owner_id': company.ownerId,
      'community_id': company.communityId,
      'name': company.name,
      'description': company.description,
      'logo_url': company.logoUrl,
      'website': company.website,
      'category': company.category,
      'phone': company.phone,
      'email': company.email,
      'address': company.address,
      'location_country': company.locationCountry,
      'location_city': company.locationCity,
      'created_at': company.createdAt.toIso8601String(),
    };
  }
}

