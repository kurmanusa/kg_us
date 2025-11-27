class User {
  final String id;
  final String name;
  final String email;
  final String state;
  final String avatarUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.state,
    this.avatarUrl = '',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      state: json['state'] as String,
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'state': state,
      'avatarUrl': avatarUrl,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? state,
    String? avatarUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      state: state ?? this.state,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
