class Company {
  final String id;
  final String ownerId;
  final String? communityId;
  final String name;
  final String? description;
  final String? logoUrl;
  final String? website;
  final String? category;
  final String? phone;
  final String? email;
  final String? address;
  final String? locationCountry;
  final String? locationCity;
  final DateTime createdAt;

  const Company({
    required this.id,
    required this.ownerId,
    this.communityId,
    required this.name,
    this.description,
    this.logoUrl,
    this.website,
    this.category,
    this.phone,
    this.email,
    this.address,
    this.locationCountry,
    this.locationCity,
    required this.createdAt,
  });

  Company copyWith({
    String? id,
    String? ownerId,
    String? communityId,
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
    DateTime? createdAt,
  }) {
    return Company(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      communityId: communityId ?? this.communityId,
      name: name ?? this.name,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      website: website ?? this.website,
      category: category ?? this.category,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      locationCountry: locationCountry ?? this.locationCountry,
      locationCity: locationCity ?? this.locationCity,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

