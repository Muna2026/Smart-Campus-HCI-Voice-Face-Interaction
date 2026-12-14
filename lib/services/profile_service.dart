import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    return _firestore.collection('users');
  }

  Future<void> createProfile(UserProfile profile) {
    return _usersCollection.doc(profile.uid).set({
      ...profile.toFirestore(),
      'createdAt': Timestamp.fromDate(profile.createdAt),
    });
  }

  Stream<UserProfile?> watchProfile(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        return null;
      }

      final createdAtValue = data['createdAt'];
      final createdAt = createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : createdAtValue is DateTime
          ? createdAtValue
          : DateTime.now();

      return UserProfile(
        uid: snapshot.id,
        name: data['name'] as String? ?? '',
        email: data['email'] as String? ?? '',
        photoUrl: data['photoUrl'] as String? ?? '',
        createdAt: createdAt,
      );
    });
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String photoUrl,
  }) {
    return _usersCollection.doc(uid).update({
      'name': name.trim(),
      'photoUrl': photoUrl.trim(),
    });
  }
}
