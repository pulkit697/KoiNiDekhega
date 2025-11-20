# EDUPULSE - Setup Guide

## Prerequisites

1. **Flutter SDK** (3.0.0 or higher)
   - Install from: https://flutter.dev/docs/get-started/install
   - Verify: `flutter doctor`

2. **Firebase Account**
   - Create account at: https://console.firebase.google.com

3. **Node.js** (for Cloud Functions)
   - Install from: https://nodejs.org/

## Step-by-Step Setup

### 1. Clone/Download the Project

```bash
cd edupulse
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Firebase Project Setup

#### 3.1 Create Firebase Project
1. Go to https://console.firebase.google.com
2. Click "Add project"
3. Enter project name: "EDUPULSE"
4. Enable Google Analytics (optional)

#### 3.2 Add Android App
1. In Firebase Console, click "Add app" → Android
2. Package name: `com.edupulse.app` (or your custom package)
3. Download `google-services.json`
4. Place it in: `android/app/google-services.json`

#### 3.3 Add iOS App
1. In Firebase Console, click "Add app" → iOS
2. Bundle ID: `com.edupulse.app` (or your custom bundle ID)
3. Download `GoogleService-Info.plist`
4. Place it in: `ios/Runner/GoogleService-Info.plist`

### 4. Enable Firebase Services

#### 4.1 Authentication
1. Go to Firebase Console → Authentication
2. Click "Get Started"
3. Enable "Email/Password" sign-in method

#### 4.2 Firestore Database
1. Go to Firebase Console → Firestore Database
2. Click "Create database"
3. Start in **test mode** (we'll update rules later)
4. Choose location closest to your users

#### 4.3 Cloud Storage
1. Go to Firebase Console → Storage
2. Click "Get Started"
3. Start in **test mode**
4. Choose same location as Firestore

#### 4.4 Cloud Messaging (FCM)
1. Go to Firebase Console → Cloud Messaging
2. No additional setup needed (automatically enabled)

### 5. Deploy Firestore Security Rules

```bash
firebase deploy --only firestore:rules
```

Or manually copy `firestore.rules` content to Firebase Console → Firestore → Rules

### 6. Setup Cloud Functions

```bash
cd functions
npm install
cd ..
```

#### 6.1 Initialize Firebase CLI (if not done)
```bash
npm install -g firebase-tools
firebase login
firebase init functions
```

#### 6.2 Deploy Functions
```bash
firebase deploy --only functions
```

### 7. Update App Configuration

#### 7.1 Android Configuration
- Ensure `android/app/build.gradle` includes:
  ```gradle
  apply plugin: 'com.google.gms.google-services'
  ```

#### 7.2 iOS Configuration
- Open `ios/Runner.xcworkspace` in Xcode
- Ensure `GoogleService-Info.plist` is added to the project

### 8. Run the App

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For specific device
flutter devices
flutter run -d <device-id>
```

## Testing the App

### Admin Flow
1. Launch app → Splash screen
2. Login screen → Sign in (or create account)
3. Role selector → Select "Admin"
4. Admin dashboard → Create institution
5. Generate invite links for teachers/students

### Teacher Flow
1. Use teacher invite link to sign up
2. Wait for admin approval
3. Access teacher dashboard
4. View schedule, start attendance, upload assignments

### Student Flow
1. Use student invite link to sign up
2. Access student dashboard
3. View timetable, mark attendance, submit assignments

## Troubleshooting

### Firebase Connection Issues
- Verify `google-services.json` and `GoogleService-Info.plist` are in correct locations
- Check Firebase project settings match app configuration
- Ensure internet connectivity

### Cloud Functions Not Working
- Verify functions are deployed: `firebase functions:list`
- Check function logs: `firebase functions:log`
- Ensure billing is enabled (required for Cloud Functions)

### Location/Biometric Permissions
- Android: Check `AndroidManifest.xml` for permissions
- iOS: Check `Info.plist` for location/biometric usage descriptions

## Next Steps

1. **Customize Theme**: Edit `lib/theme/app_theme.dart`
2. **Add Features**: Extend screens in `lib/screens/`
3. **Enhance Security**: Update Firestore rules as needed
4. **Add Tests**: Create test files in `test/` directory
5. **Build for Production**: Follow Flutter build guides

## Support

For issues or questions, refer to:
- Flutter Documentation: https://flutter.dev/docs
- Firebase Documentation: https://firebase.google.com/docs
- Project README.md

