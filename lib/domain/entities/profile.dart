class Profile {
  final String id;
  final String? username;
  final String? fullName;
  final String? avatarUrl;
  final String? bio;
  final String? countryOrigin;
  final String? currentCountry;
  final String? city;
  final DateTime createdAt;

  const Profile({
    required this.id,
    this.username,
    this.fullName,
    this.avatarUrl,
    this.bio,
    this.countryOrigin,
    this.currentCountry,
    this.city,
    required this.createdAt,
  });

  Profile copyWith({
    String? id,
    String? username,
    String? fullName,
    String? avatarUrl,
    String? bio,
    String? countryOrigin,
    String? currentCountry,
    String? city,
    DateTime? createdAt,
  }) {
    return Profile(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      countryOrigin: countryOrigin ?? this.countryOrigin,
      currentCountry: currentCountry ?? this.currentCountry,
      city: city ?? this.city,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

