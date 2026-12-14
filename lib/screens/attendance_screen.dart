import 'package:flutter/material.dart';

import '../models/attendance_record.dart';
import '../services/attendance_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => AttendanceScreenState();
}

class AttendanceScreenState extends State<AttendanceScreen> {
  final _attendanceService = AttendanceService();

  List<AttendanceRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshRecords();
  }

  void refreshRecords() {
    setState(() {
      _records = _attendanceService.getAllRecords();
      _isLoading = false;
    });
  }

  Future<void> _openAttendanceForm() async {
    final nameController = TextEditingController();

    var selectedDateTime = DateTime.now();
    var selectedStatus = 'Present';

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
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
                      'Add attendance record',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Student name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Attendance status',
                        prefixIcon: Icon(Icons.fact_check_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Present',
                          child: Text('Present'),
                        ),
                        DropdownMenuItem(
                          value: 'Absent',
                          child: Text('Absent'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() {
                            selectedStatus = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDateTime,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (date != null) {
                          setModalState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              selectedDateTime.hour,
                              selectedDateTime.minute,
                            );
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        'Date: ${selectedDateTime.day}/'
                        '${selectedDateTime.month}/'
                        '${selectedDateTime.year}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );

                        if (time != null) {
                          setModalState(() {
                            selectedDateTime = DateTime(
                              selectedDateTime.year,
                              selectedDateTime.month,
                              selectedDateTime.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      },
                      icon: const Icon(Icons.schedule_outlined),
                      label: Text(
                        'Time: ${selectedDateTime.hour}:'
                        '${selectedDateTime.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        final studentName = nameController.text.trim();

                        if (studentName.isEmpty) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter the student name.'),
                            ),
                          );
                          return;
                        }

                        final record = AttendanceRecord(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          studentName: studentName,
                          dateTime: selectedDateTime,
                          status: selectedStatus,
                        );

                        await _attendanceService.addRecord(record);

                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext, true);
                        }
                      },
                      child: const Text('Add record'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true) {
      refreshRecords();
    }

    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_records.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.fact_check_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  'No attendance records yet.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Add a student name, attendance status, date, and arrival time.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _openAttendanceForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Add attendance'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final record = _records[index];
          final isPresent = record.status == 'Present';

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(isPresent ? Icons.check : Icons.close),
              ),
              title: Text(
                record.studentName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${record.status} • '
                '${record.dateTime.day}/'
                '${record.dateTime.month}/'
                '${record.dateTime.year} • '
                '${record.dateTime.hour}:'
                '${record.dateTime.minute.toString().padLeft(2, '0')}',
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAttendanceForm,
        icon: const Icon(Icons.add),
        label: const Text('Add attendance'),
      ),
    );
  }
}
