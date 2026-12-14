import 'package:flutter/material.dart';

import '../models/class_schedule.dart';
import '../services/schedule_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _scheduleService = ScheduleService();

  List<ClassSchedule> _classes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  void _loadClasses() {
    setState(() {
      _classes = _scheduleService.getAllClasses();
      _isLoading = false;
    });
  }

  Future<void> _openClassForm({ClassSchedule? classSchedule}) async {
    final courseController = TextEditingController(
      text: classSchedule?.courseName ?? '',
    );
    final timeController = TextEditingController(
      text: classSchedule?.time ?? '',
    );
    final roomController = TextEditingController(
      text: classSchedule?.room ?? '',
    );

    String selectedDay = classSchedule?.day ?? 'Sunday';

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      classSchedule == null ? 'Add class' : 'Edit class',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: courseController,
                      decoration: const InputDecoration(
                        labelText: 'Course name',
                        prefixIcon: Icon(Icons.menu_book_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDay,
                      decoration: const InputDecoration(
                        labelText: 'Day',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      items:
                          const [
                            'Sunday',
                            'Monday',
                            'Tuesday',
                            'Wednesday',
                            'Thursday',
                            'Friday',
                            'Saturday',
                          ].map((day) {
                            return DropdownMenuItem(
                              value: day,
                              child: Text(day),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() {
                            selectedDay = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: timeController,
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        hintText: '10:00 AM',
                        prefixIcon: Icon(Icons.schedule_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: roomController,
                      decoration: const InputDecoration(
                        labelText: 'Room',
                        prefixIcon: Icon(Icons.room_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        final courseName = courseController.text.trim();
                        final time = timeController.text.trim();
                        final room = roomController.text.trim();

                        if (courseName.isEmpty ||
                            time.isEmpty ||
                            room.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please complete all class fields.',
                              ),
                            ),
                          );
                          return;
                        }

                        final classToSave = ClassSchedule(
                          id:
                              classSchedule?.id ??
                              DateTime.now().microsecondsSinceEpoch.toString(),
                          courseName: courseName,
                          day: selectedDay,
                          time: time,
                          room: room,
                        );

                        if (classSchedule == null) {
                          await _scheduleService.addClass(classToSave);
                        } else {
                          await _scheduleService.updateClass(classToSave);
                        }

                        if (context.mounted) {
                          Navigator.pop(context, true);
                        }
                      },
                      child: Text(
                        classSchedule == null ? 'Add class' : 'Save changes',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == true) {
      _loadClasses();
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));

    courseController.dispose();
    timeController.dispose();
    roomController.dispose();
  }

  Future<void> _deleteClass(ClassSchedule classSchedule) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete class?'),
          content: Text(
            'Are you sure you want to delete ${classSchedule.courseName}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await _scheduleService.deleteClass(classSchedule.id);
      _loadClasses();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
          ? _EmptySchedule(onAddClass: _openClassForm)
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _classes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final classSchedule = _classes[index];

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    leading: CircleAvatar(
                      child: Text(
                        classSchedule.courseName.isEmpty
                            ? '?'
                            : classSchedule.courseName[0].toUpperCase(),
                      ),
                    ),
                    title: Text(
                      classSchedule.courseName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${classSchedule.day} • '
                      '${classSchedule.time} • '
                      '${classSchedule.room}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _openClassForm(classSchedule: classSchedule);
                        } else if (value == 'delete') {
                          _deleteClass(classSchedule);
                        }
                      },
                      itemBuilder: (context) {
                        return const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ];
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openClassForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add class'),
      ),
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  final Future<void> Function({ClassSchedule? classSchedule}) onAddClass;

  const _EmptySchedule({required this.onAddClass});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'Your schedule is empty',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text(
              'Add your first class. It will remain available offline.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => onAddClass(),
              icon: const Icon(Icons.add),
              label: const Text('Add your first class'),
            ),
          ],
        ),
      ),
    );
  }
}
