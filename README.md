Smart Campus App
A Flutter-based Smart Campus mobile application developed for the Intelligent and Natural Human–Computer Interaction Systems HCI project.

The application combines conventional touch interaction with natural interaction through the microphone and camera. Students can manage schedules, view campus news, check weather information, record attendance, use voice commands, and detect a face through the camera.

Project repository
GitHub repository:

https://github.com/Muna2026/Smart-Campus-HCI-Voice-Face-Interaction
Main features
•	Email/password registration and login using Firebase Authentication.
•	Persistent login session and logout.
•	Student profile management using Cloud Firestore.
•	Class schedule management with add, edit, delete, and offline persistence using Hive.
•	Campus news and announcements using Firebase Realtime Database.
•	Current weather information using the Open-Meteo REST API.
•	Light and dark mode with persistent settings using SharedPreferences.
•	Voice Assistant using the speech_to_text package.
•	Voice commands for opening:
◦	Open schedule
◦	Open weather
◦	Open news
◦	Stop listening
•	Camera-based face detection using Google ML Kit.
•	Face Attendance flow that records a Present attendance entry after a face is detected and the student name is entered.
•	Clear visual feedback for loading, listening, recognition, success, errors, and empty states.
•	Manual attendance remains available as a fallback interaction method.

Current face functionality performs face detection. It confirms that a face is visible, but it does not automatically identify the student's name. Automatic face enrollment and identity recognition are proposed as future work.

Technology stack
•	Flutter and Dart
•	Firebase Authentication
•	Cloud Firestore
•	Firebase Realtime Database
•	Hive and Hive Flutter
•	SharedPreferences
•	Open-Meteo REST API
•	speech_to_text
•	camera
•	google_mlkit_face_detection

Requirements
Install the following tools before running the project:

•	Flutter SDK compatible with the Dart version in pubspec.yaml.
•	Android Studio or another Android development environment.
•	Android SDK and Android emulator, or a physical Android device.
•	Java Development Kit supported by the installed Flutter/Android toolchain.
•	A Firebase project configured for the Android application.

Check the local Flutter installation with:

flutter doctor

Check the available devices with:

flutter devices

Project structure
lib/
├── core/
│   └── app_theme.dart
├── models/
│   ├── announcement.dart
│   ├── attendance_record.dart
│   ├── class_schedule.dart
│   ├── user_profile.dart
│   ├── voice_command.dart
│   └── weather_info.dart
├── screens/
│   ├── announcements_screen.dart
│   ├── attendance_screen.dart
│   ├── campus_info_screen.dart
│   ├── face_attendance_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── profile_screen.dart
│   ├── register_screen.dart
│   └── schedule_screen.dart
├── services/
│   ├── announcement_service.dart
│   ├── attendance_service.dart
│   ├── auth_service.dart
│   ├── face_detection_service.dart
│   ├── profile_service.dart
│   ├── schedule_service.dart
│   ├── settings_service.dart
│   ├── speech_service.dart
│   ├── voice_command_service.dart
│   └── weather_service.dart
├── widgets/
│   └── voice_assistant_sheet.dart
├── firebase_options.dart
└── main.dart

Setup instructions
1. Clone or download the repository
Using Git:
https://github.com/Muna2026/Smart-Campus-HCI-Voice-Face-Interaction

Alternatively, download the repository as a ZIP file from GitHub and extract it.

2. Install Flutter dependencies
Run:

flutter pub get

3. Configure Firebase
Create or use a Firebase project and enable the following services:

1	Firebase Authentication with Email/Password enabled.
2	Cloud Firestore.
3	Firebase Realtime Database.

For Android configuration:

4	Register the Android application in Firebase using the application ID from the Android project.
5	Download google-services.json from Firebase.
6	Place it at:

android/app/google-services.json

7	Ensure that lib/firebase_options.dart matches the Firebase project used by the application.


4. Configure Firebase rules
The repository includes rule files for reference:

firestore.rules
database.rules.json

Review the rules before deploying them. Production rules should restrict access to authenticated users and should be adapted to the final Firebase data model.

5. Verify the Android permissions
The Android manifest includes permissions for microphone and camera interaction. The application requests runtime permission when the relevant feature is used.

The important permissions are:

<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.CAMERA" />

6. Analyze the project
Run:

flutter analyze

The expected result is:

No issues found!

Running the application
List available devices:

flutter devices

Run on a connected Android device or emulator:

flutter run

To select a specific device:

flutter run -d <device-id>

Example:

flutter run -d emulator-5554

A physical Android phone is recommended for testing microphone and camera features. The Android emulator may show speech timeouts if its microphone is not configured, and its camera may provide a virtual or unsuitable image for face detection.

Voice interaction test
8	Sign in to the application.
9	Open the Home screen.
10	Press the microphone button to open Voice Assistant.
11	Press Start listening.
12	Say one of the following commands clearly:

Open schedule
Open weather
Open news
Stop listening

The interface displays the listening state, recognized text, and error messages. If speech recognition times out, verify that microphone permission is granted and test on a physical Android device.

Face Attendance test
13	Open Home.
14	Select Face Attendance from Quick access.
15	Grant camera permission when requested.
16	Enter the student's name.
17	Center a face in the camera preview.
18	Press Capture and Check Face.
19	If a face is detected, the application records a Present attendance entry with the current date and time.
20	Open Attendance to verify the saved record.

The current implementation detects the presence of a face. It does not compare the face with a stored identity or automatically determine the student's name.

Building an APK
To create a debug APK:

app-debug.apk Link: https://drive.google.com/drive/folders/1fVq3Cg1Ye0us9KD7S3q7wIS3dUSBajOv?usp=sharing


Copy the APK to an Android phone, allow installation from the selected source if requested, and install it.

For a release build, configure signing credentials first and then run:

flutter build apk --release

Do not distribute an unsigned debug APK as a production release.

Testing checklist
•	☐Register a new account.
•	☐Sign in and sign out.
•	☐Edit the student profile.
•	☐Add, edit, and delete a schedule item.
•	☐Confirm schedule persistence after restarting the app.
•	☐View campus news and verify loading/error states.
•	☐View weather information and test retry behavior.
•	☐Toggle dark mode and verify persistence.
•	☐Test Open schedule by voice.
•	☐Test Open weather by voice.
•	☐Test Open news by voice.
•	☐Test Stop listening.
•	☐Test an unknown voice command.
•	☐Open the camera and detect a face.
•	☐Test the no-face error message.
•	☐Record a Present attendance entry.
•	☐Verify that the attendance record appears immediately.
•	☐Test the application on a physical Android device.

HCI interaction design
The project demonstrates the following HCI concepts:

•	Norman's Seven Stages of Action.
•	Gulf of Execution and Gulf of Evaluation.
•	Abowd and Beale's Interaction Framework.
•	Visibility of system status through visual feedback.
•	Error tolerance and recoverable interaction.
•	Reduced physical effort through voice navigation.
•	Clear stopping and cancellation mechanisms.
•	Camera and microphone permissions with user feedback.

The automatic identification of a student from a previously enrolled face is documented as future work. Any future face enrollment must require informed consent and clear local data deletion controls.

Documentation and demonstration files
Documentation folders:

docs/
├── screenshots/
├── demo/
├── Smart_Campus_HCI_Final_Report.docx
└── Smart_Campus_HCI_User_Evaluation_Forms.docx


Demo video link:

https://drive.google.com/drive/folders/1f9LRMJd0-stWWWJ50nQsZmtJ-rLFsk4j?usp=sharing

Report link:

https://drive.google.com/drive/folders/19YUje3adL6cUSS0YRZ2TVjm1T2sWR1yC?usp=sharing


Privacy and data handling
The application uses authentication and local attendance storage. Face detection is performed on the device by Google ML Kit. The current prototype does not store a face identity template or claim automatic identity recognition.



Limitations and future improvements
•	Add consent-based face enrollment and local face identity matching.
•	Add multiple face samples and quality checks during enrollment.
•	Add an explicit microphone calibration/test screen.
•	Improve offline handling for Firebase-backed features.
•	Add automated widget and integration tests.
•	Add localization if Arabic interface support is required.

License
This project was developed for an academic HCI project. 
