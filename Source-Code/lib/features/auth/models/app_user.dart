enum UserRole {
  secretary,
  member;

  String get displayName => switch (this) {
        UserRole.secretary => 'Secretary',
        UserRole.member => 'Member',
      };
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.communityName,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;
  final String communityName;
  final UserRole role;

  bool get isSecretary => role == UserRole.secretary;

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? communityName,
    UserRole? role,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      communityName: communityName ?? this.communityName,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'communityName': communityName,
      'role': role.name,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String? ?? 'member';
    final role = UserRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => UserRole.member,
    );
    return AppUser(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      communityName: json['communityName'] as String? ?? '',
      role: role,
    );
  }
}
