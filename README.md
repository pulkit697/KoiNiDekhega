# EDUPULSE - Smart Curriculum & Attendance Management App

A comprehensive Flutter + Firebase mobile application for managing curriculum, attendance, and academic activities in educational institutions.

## Features

### Institution Admin
- Register and manage institution profile
- Generate unique invite links for teachers and students
- Manage class/section/course information
- Upload and edit master timetable
- Approve teacher accounts
- Monitor attendance statistics

### Teacher
- View daily teaching schedule
- Cancel/reschedule classes (updates in real-time)
- Start attendance sessions with geofencing
- Send announcements to classes
- Upload assignments
- View attendance analytics

### Student
- View personalized timetable (updates in real-time)
- Mark attendance with biometric authentication
- Track attendance per subject
- Upload interests for activity suggestions
- Maintain achievements section
- View and submit assignments
- Receive announcements

## Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase
  - Authentication
  - Firestore Database
  - Cloud Functions
  - Cloud Storage
  - Cloud Messaging (FCM)
- **Location Services**: Geolocator, Geofencing
- **Biometric Authentication**: Local Auth

## Project Structure

```
lib/
├── main.dart
├── models/          # Data models
├── providers/       # State management (Provider)
├── screens/         # UI screens
│   ├── admin/       # Admin screens
│   ├── teacher/     # Teacher screens
│   └── student/     # Student screens
├── services/        # Business logic & Firebase services
└── theme/           # App theme & styling
```

## Setup Instructions

1. **Install Flutter**
   ```bash
   flutter --version
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project at https://console.firebase.google.com
   - Add Android/iOS apps to your Firebase project
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate directories:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`
   - Enable Firebase services:
     - Authentication (Email/Password)
     - Firestore Database
     - Cloud Functions
     - Cloud Storage
     - Cloud Messaging

4. **Configure Cloud Functions**
   - Navigate to `functions/` directory
   - Run `npm install`
   - Deploy functions: `firebase deploy --only functions`

5. **Run the App**
   ```bash
   flutter run
   ```

## Firebase Security Rules

Update your Firestore security rules to match your requirements. Example rules are provided in `firestore.rules`.

## Cloud Functions

The app requires the following Cloud Functions:
- `generateInviteLink` - Generates unique invite links
- `validateInviteLink` - Validates invite links during signup
- `checkGeofence` - Verifies student location for attendance
- `triggerAttendanceNotification` - Sends FCM notifications for attendance

## Permissions

The app requires the following permissions:
- Location (for geofencing)
- Biometric authentication
- Internet connectivity
- Notifications

## Development Status

This is a complete project structure with core features implemented. Some screens are placeholders and need full implementation based on your specific requirements.

## License

This project is proprietary software.

