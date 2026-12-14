class Announcement {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory Announcement.fromMap(String id, Map<String, dynamic> map) {
    final timestampValue = map['timestamp'];

    return Announcement(
      id: id,
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      timestamp: timestampValue is int
          ? DateTime.fromMillisecondsSinceEpoch(timestampValue)
          : DateTime.now(),
    );
  }

  Announcement copyWith({String? title, String? body, DateTime? timestamp}) {
    return Announcement(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
