class ClassSchedule {
  final String id;
  final String courseName;
  final String day;
  final String time;
  final String room;

  const ClassSchedule({
    required this.id,
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseName': courseName,
      'day': day,
      'time': time,
      'room': room,
    };
  }

  factory ClassSchedule.fromMap(Map<String, dynamic> map) {
    return ClassSchedule(
      id: map['id'] as String? ?? '',
      courseName: map['courseName'] as String? ?? '',
      day: map['day'] as String? ?? '',
      time: map['time'] as String? ?? '',
      room: map['room'] as String? ?? '',
    );
  }

  ClassSchedule copyWith({
    String? courseName,
    String? day,
    String? time,
    String? room,
  }) {
    return ClassSchedule(
      id: id,
      courseName: courseName ?? this.courseName,
      day: day ?? this.day,
      time: time ?? this.time,
      room: room ?? this.room,
    );
  }
}
