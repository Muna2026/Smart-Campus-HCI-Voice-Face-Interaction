class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': createdAt,
    };
  }

  factory UserProfile.fromFirestore(String uid, Map<String, dynamic> data) {
    final createdAtValue = data['createdAt'];

    return UserProfile(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
      createdAt: createdAtValue is DateTime ? createdAtValue : DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
