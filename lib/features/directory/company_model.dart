class Company {
  final String id;
  final String userId;
  final String communityId;
  final String name;
  final String category;
  final String description;
  final String state;
  final String city;
  final String logoUrl;
  final bool isPremium;
  final String phone;
  final String whatsapp;
  final String telegram;
  final DateTime createdAt;

  const Company({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.name,
    required this.category,
    required this.description,
    required this.state,
    required this.city,
    this.logoUrl = '',
    this.isPremium = false,
    this.phone = '',
    this.whatsapp = '',
    this.telegram = '',
    required this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as String,
      userId: json['userId'] as String,
      communityId: json['communityId'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      state: json['state'] as String,
      city: json['city'] as String,
      logoUrl: json['logoUrl'] as String? ?? '',
      isPremium: json['isPremium'] as bool? ?? false,
      phone: json['phone'] as String? ?? '',
      whatsapp: json['whatsapp'] as String? ?? '',
      telegram: json['telegram'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'communityId': communityId,
      'name': name,
      'category': category,
      'description': description,
      'state': state,
      'city': city,
      'logoUrl': logoUrl,
      'isPremium': isPremium,
      'phone': phone,
      'whatsapp': whatsapp,
      'telegram': telegram,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
