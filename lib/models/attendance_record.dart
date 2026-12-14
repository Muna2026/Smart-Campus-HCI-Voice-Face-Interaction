class AttendanceRecord {
  final String id;
  final String studentName;
  final DateTime dateTime;
  final String status;

  const AttendanceRecord({
    required this.id,
    required this.studentName,
    required this.dateTime,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentName': studentName,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    final rawDateTime = map['dateTime'];

    return AttendanceRecord(
      id: map['id'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      dateTime: rawDateTime is String
          ? DateTime.tryParse(rawDateTime) ?? DateTime.now()
          : DateTime.now(),
      status: map['status'] as String? ?? 'Present',
    );
  }
}
