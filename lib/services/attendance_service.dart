import 'package:hive_flutter/hive_flutter.dart';

import '../models/attendance_record.dart';

class AttendanceService {
  static const String _boxName = 'attendance_box';

  Future<void> initialize() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<dynamic>(_boxName);
    }
  }

  Box<dynamic> get _box => Hive.box<dynamic>(_boxName);

  List<AttendanceRecord> getAllRecords() {
    final records = <AttendanceRecord>[];

    for (final value in _box.values) {
      if (value is Map) {
        records.add(AttendanceRecord.fromMap(Map<String, dynamic>.from(value)));
      }
    }

    records.sort((first, second) {
      return second.dateTime.compareTo(first.dateTime);
    });

    return records;
  }

  Future<void> addRecord(AttendanceRecord record) {
    return _box.put(record.id, record.toMap());
  }

  Future<void> updateRecord(AttendanceRecord record) {
    return _box.put(record.id, record.toMap());
  }

  Future<void> deleteRecord(String id) {
    return _box.delete(id);
  }
}
