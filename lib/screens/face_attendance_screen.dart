import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../services/face_detection_service.dart';
import '../models/attendance_record.dart';
import '../services/attendance_service.dart';

class FaceAttendanceScreen extends StatefulWidget {
  const FaceAttendanceScreen({super.key});

  @override
  State<FaceAttendanceScreen> createState() => _FaceAttendanceScreenState();
}

class _FaceAttendanceScreenState extends State<FaceAttendanceScreen> {
  CameraController? _cameraController;
  final FaceDetectionService _faceDetectionService = FaceDetectionService();
  final AttendanceService _attendanceService = AttendanceService();

  bool _isInitializing = true;
  bool _isProcessing = false;
  String _statusMessage = 'Preparing camera...';
  String? _errorMessage;

  final TextEditingController _studentNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        setState(() {
          _isInitializing = false;
          _errorMessage = 'No camera was found on this device.';
        });
        return;
      }

      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
        _isInitializing = false;
        _statusMessage = 'Camera is ready. Center your face and press Capture.';
      });
    } on CameraException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isInitializing = false;
        _errorMessage = 'Camera error: ${error.description ?? error.code}';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isInitializing = false;
        _errorMessage = 'Unable to initialize the camera.';
      });
    }
  }

  Future<void> _captureAndDetectFace() async {
    final controller = _cameraController;
    final studentName = _studentNameController.text.trim();

    if (studentName.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter the student name first.';
      });
      return;
    }

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (_isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
      _statusMessage = 'Analyzing the captured image...';
    });

    try {
      final image = await controller.takePicture();
      final faces = await _faceDetectionService.detectFaces(image.path);

      if (!mounted) {
        return;
      }

      if (faces.isEmpty) {
        setState(() {
          _statusMessage = 'No face detected. Please try again.';
          _isProcessing = false;
        });
        return;
      }

      final record = AttendanceRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        studentName: studentName,
        dateTime: DateTime.now(),
        status: 'Present',
      );

      await _attendanceService.addRecord(record);

      if (!mounted) {
        return;
      }

      setState(() {
        _statusMessage = 'Attendance recorded successfully.';
        _isProcessing = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isProcessing = false;
        _errorMessage = 'Unable to analyze the image.';
        _statusMessage = 'Please try again.';
      });
    }
  }

  @override
  void dispose() {
    final controller = _cameraController;

    if (controller != null) {
      unawaited(controller.dispose());
    }

    unawaited(_faceDetectionService.dispose());
    _studentNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Scaffold(
        appBar: AppBar(title: const Text('Face Attendance')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null && _cameraController == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Face Attendance')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      );
    }

    final controller = _cameraController;

    return Scaffold(
      appBar: AppBar(title: const Text('Face Attendance')),
      body: controller == null
          ? const Center(child: Text('Camera is unavailable.'))
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: CameraPreview(controller),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _studentNameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Student name',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _statusMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isProcessing
                              ? null
                              : _captureAndDetectFace,
                          icon: const Icon(Icons.camera_alt),
                          label: Text(
                            _isProcessing
                                ? 'Analyzing...'
                                : 'Capture and Check Face',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
