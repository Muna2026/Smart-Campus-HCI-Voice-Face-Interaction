import 'package:firebase_database/firebase_database.dart';

import '../models/announcement.dart';

class AnnouncementService {
  final DatabaseReference _announcementsRef = FirebaseDatabase.instance.ref(
    'announcements',
  );

  Stream<List<Announcement>> watchAnnouncements() {
    return _announcementsRef.onValue.map((event) {
      final announcements = <Announcement>[];

      for (final child in event.snapshot.children) {
        final value = child.value;

        if (value is Map) {
          final data = Map<String, dynamic>.from(value);

          announcements.add(Announcement.fromMap(child.key ?? '', data));
        }
      }

      announcements.sort(
        (first, second) => second.timestamp.compareTo(first.timestamp),
      );

      return announcements;
    });
  }

  Future<void> addAnnouncement({required String title, required String body}) {
    final newAnnouncementRef = _announcementsRef.push();

    return newAnnouncementRef.set({
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': ServerValue.timestamp,
    });
  }

  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) {
    return _announcementsRef.child(id).update({
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': ServerValue.timestamp,
    });
  }

  Future<void> deleteAnnouncement(String id) {
    return _announcementsRef.child(id).remove();
  }
}
