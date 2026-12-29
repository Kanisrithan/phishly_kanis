# Firebase Setup Guide for Phishly

Phishly is architected to save user profiles, quiz results, learning progress, and activity history using **Firebase Authentication** and **Cloud Firestore** with secure per-user access rules (`firestore.rules`).

By default, the app runs seamlessly in local mode without crashing even before Firebase credentials are added.

## Steps to Enable Live Cloud Sync

1. **Create a Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/) and create a project named `Phishly`.
   - Enable **Authentication → Sign-in method → Email/Password**.
   - Create a **Cloud Firestore** database in production mode.

2. **Install Firebase Packages**
   ```powershell
   cd c:\kanis\phishly
   flutter pub add firebase_core firebase_auth cloud_firestore
   ```

3. **Configure FlutterFire**
   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` for your Android/iOS/Web targets.

4. **Deploy Secure Firestore Rules**
   Copy the rules from `firestore.rules` into **Firebase Console → Firestore Database → Rules**, or deploy via Firebase CLI:
   ```powershell
   firebase deploy --only firestore:rules
   ```

5. **Initialize Firebase in `lib/main.dart`**
   ```dart
   import 'package:firebase_core/firebase_core.dart';
   import 'firebase_options.dart';
   import 'services/firebase_progress_service.dart';

   Future<void> main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await Firebase.initializeApp(
       options: DefaultFirebaseOptions.currentPlatform,
     );
     FirebaseProgressService.instance.markInitialized();
     runApp(const PhishlyApp());
   }
   ```

6. **Uncomment the live Firestore calls** inside `lib/services/firebase_progress_service.dart`.
