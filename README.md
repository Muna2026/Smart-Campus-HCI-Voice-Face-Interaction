# Smart Campus

A complete Flutter mobile application that helps students manage their campus activities, class schedules, announcements, profile information, and campus weather.

## Features

- Firebase Authentication using Email and Password.
- User profile management with Cloud Firestore.
- Profile image support with initials fallback.
- Real-time campus announcements using Firebase Realtime Database.
- Add, edit, and delete announcements.
- Offline class schedule using Hive.
- Add, edit, and delete classes.
- Persistent Dark Mode using SharedPreferences.
- Live campus weather using the Open-Meteo REST API.
- Bottom navigation between application sections.
- English user interface and error messages.
- Firebase security rules included in the project.

## Technologies

| Technology | Purpose |
|---|---|
| Flutter | Mobile application framework |
| Dart | Application programming language |
| Firebase Authentication | User registration, login, and logout |
| Cloud Firestore | User profile storage |
| Firebase Realtime Database | Real-time announcements |
| Hive | Offline class schedule storage |
| SharedPreferences | Persistent application settings |
| HTTP | REST API communication |
| Open-Meteo | Campus weather data |

## Application Screens

### Authentication

- Login screen.
- Registration screen.
- Validation messages.
- Firebase authentication error handling.

### Home

- Welcome message.
- Quick access to the main application sections.
- Bottom navigation bar.

### Schedule

- Display saved classes.
- Add a new class.
- Edit an existing class.
- Delete a class.
- Offline persistence using Hive.

### Announcements

- Display campus announcements.
- Add announcements.
- Edit announcements.
- Delete announcements.
- Real-time synchronization using Firebase Realtime Database.

### Campus Information

- Display current weather information.
- Display temperature and weather condition.
- Loading indicator while retrieving data.
- Error message when the network is unavailable.

### Profile

- Display the current user's name and email.
- Edit profile information.
- Save profile data to Cloud Firestore.
- Display profile image.
- Display initials when the image is unavailable.
- Sign out.
- Toggle Dark Mode.

## Project Structure

```text
lib/
├── core/
├── models/
│   ├── user_profile.dart
│   └── weather_info.dart
├── repositories/
├── screens/
│   ├── announcements_screen.dart
│   ├── campus_info_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── profile_screen.dart
│   ├── register_screen.dart
│   └── schedule_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── profile_service.dart
│   ├── schedule_service.dart
│   ├── settings_service.dart
│   └── weather_service.dart
├── firebase_options.dart
└── main.dart

##Firebase Configuration
The project uses the Firebase project:smart-campus-77b23

##The project includes:
firebase.json
firestore.rules
database.rules.json
lib/firebase_options.dart
android/app/google-services.json

##Firestore Collections
User profiles are stored in:
users/{userId}
The profile document contains:

displayName
email
photoUrl
updatedAt

## Realtime Database Structure
Announcements are stored under:

announcements/{announcementId}
Each announcement contains:

title
body
timestamp

## Local Storage
The class schedule is stored locally using Hive. This allows users to view and manage their saved classes even when the application is offline.
Application preferences, including Dark Mode, are stored using SharedPreferences.

## REST API
The application uses the Open-Meteo API to retrieve weather information.
Example endpoint:

https://api.open-meteo.com/v1/forecast

The weather feature displays:
Current temperature.
Weather code.
Wind speed.
Loading state.
Network error state.
## Installation
Requirements
Flutter SDK.
Dart SDK.
Android Studio.
Android SDK.
An Android emulator or physical Android device.
A Firebase project.
## Steps
Clone the repository:
git clone https://github.com/Muna2026/Smart-Campus-App-_The-Final-Mobile-conputing-project_FCDS.git
## Open the project directory:

cd smart_campus
## Install dependencies:

flutter pub get
## Check the project:

flutter analyze
## Run the application:
flutter run
## Firebase Setup
If the project is configured with a different Firebase project:
1-Create or select a Firebase project.
2-Enable Email/Password Authentication.
3-Create a Cloud Firestore database.
4-Create a Realtime Database.
5-Register the Android application.
6-Run FlutterFire configuration.
7-Replace lib/firebase_options.dart.
8-Replace android/app/google-services.json.
9-Update the Firebase rules if necessary.
## Testing Checklist
 User registration.
 User login.
 User logout.
 Authentication persistence.
 Profile creation.
 Profile editing.
 Profile data saved in Firestore.
 Profile image loading.
 Profile image fallback.
 Add class.
 Edit class.
 Delete class.
 Offline schedule persistence.
 Add announcement.
 Edit announcement.
 Delete announcement.
 Real-time announcement updates.
 Weather loading.
 Weather error handling.
 Dark Mode.
 Dark Mode persistence.
 Static analysis with no issues.
## Security Notes
Firebase Authentication is required for protected operations.
Firestore rules restrict users to their own profile documents.
Realtime Database rules require authentication.
Firebase credentials and private secrets must not be committed to a public repository.
Production Firebase rules should be reviewed before deployment.
## Academic Project
This application was developed as a final mobile computing project using Flutter and Firebase.
## License
This project is intended for educational purposes.