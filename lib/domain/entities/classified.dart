class Classified {
  final String id;
  final String authorId;
  final String? communityId;
  final String title;
  final String? body;
  final double? price;
  final String currency;
  final String? category;
  final String? locationCountry;
  final String? locationCity;
  final String? contactPhone;
  final String? contactTelegram;
  final String? contactWhatsapp;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Classified({
    required this.id,
    required this.authorId,
    this.communityId,
    required this.title,
    this.body,
    this.price,
    this.currency = 'USD',
    this.category,
    this.locationCountry,
    this.locationCity,
    this.contactPhone,
    this.contactTelegram,
    this.contactWhatsapp,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  Classified copyWith({
    String? id,
    String? authorId,
    String? communityId,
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
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Classified(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      communityId: communityId ?? this.communityId,
      title: title ?? this.title,
      body: body ?? this.body,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      locationCountry: locationCountry ?? this.locationCountry,
      locationCity: locationCity ?? this.locationCity,
      contactPhone: contactPhone ?? this.contactPhone,
      contactTelegram: contactTelegram ?? this.contactTelegram,
      contactWhatsapp: contactWhatsapp ?? this.contactWhatsapp,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

