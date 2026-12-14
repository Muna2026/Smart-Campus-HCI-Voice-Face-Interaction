import 'package:hive_flutter/hive_flutter.dart';

import '../models/class_schedule.dart';

class ScheduleService {
  static const String _boxName = 'class_schedule_box';

  Future<void> initialize() async {
    await Hive.initFlutter();

    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<dynamic>(_boxName);
    }
  }

  Box<dynamic> get _box => Hive.box<dynamic>(_boxName);

  List<ClassSchedule> getAllClasses() {
    final classes = <ClassSchedule>[];

    for (final value in _box.values) {
      if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        classes.add(ClassSchedule.fromMap(map));
      }
    }

    classes.sort((first, second) {
      final dayComparison = first.day.compareTo(second.day);

      if (dayComparison != 0) {
        return dayComparison;
      }

      return first.time.compareTo(second.time);
    });

    return classes;
  }

  Future<void> addClass(ClassSchedule classSchedule) {
    return _box.put(classSchedule.id, classSchedule.toMap());
  }

  Future<void> updateClass(ClassSchedule classSchedule) {
    return _box.put(classSchedule.id, classSchedule.toMap());
  }

  Future<void> deleteClass(String id) {
    return _box.delete(id);
  }
}
