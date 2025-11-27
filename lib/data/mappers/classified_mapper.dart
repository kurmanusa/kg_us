import '../../domain/entities/classified.dart';

class ClassifiedMapper {
  /// Map a Supabase row to Classified entity
  static Classified fromRow(Map<String, dynamic> row) {
    return Classified(
      id: row['id'] as String,
      authorId: row['author_id'] as String,
      communityId: row['community_id'] as String?,
      title: row['title'] as String,
      body: row['body'] as String?,
      price: row['price'] != null ? (row['price'] as num).toDouble() : null,
      currency: row['currency'] as String? ?? 'USD',
      category: row['category'] as String?,
      locationCountry: row['location_country'] as String?,
      locationCity: row['location_city'] as String?,
      contactPhone: row['contact_phone'] as String?,
      contactTelegram: row['contact_telegram'] as String?,
      contactWhatsapp: row['contact_whatsapp'] as String?,
      isActive: row['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: row['updated_at'] != null
          ? DateTime.parse(row['updated_at'] as String)
          : null,
    );
  }

  /// Map Classified entity to Supabase insert/update format
  static Map<String, dynamic> toRow(Classified classified) {
    return {
      'id': classified.id,
      'author_id': classified.authorId,
      'community_id': classified.communityId,
      'title': classified.title,
      'body': classified.body,
      'price': classified.price,
      'currency': classified.currency,
      'category': classified.category,
      'location_country': classified.locationCountry,
      'location_city': classified.locationCity,
      'contact_phone': classified.contactPhone,
      'contact_telegram': classified.contactTelegram,
      'contact_whatsapp': classified.contactWhatsapp,
      'is_active': classified.isActive,
      'created_at': classified.createdAt.toIso8601String(),
      'updated_at': classified.updatedAt?.toIso8601String(),
    };
  }
}

