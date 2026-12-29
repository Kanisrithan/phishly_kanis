# Phishly — Phishing Detection & Legal Awareness (Flutter)

A complete Material 3 Flutter mobile application built with Dart using a professional blue-and-white theme. Designed to be beginner-friendly, responsive across Android and iOS screen sizes, and ready for Firebase Authentication & Cloud Firestore.

## Demo Credentials
- **Standard User**: `demo@phishly.app` / `Password123`
- **Admin User** (unlocks Admin Dashboard in Profile): `admin@phishly.app` / `Admin123!`

## Complete Module List
1. **Splash Screen** — Animated cybersecurity shield logo & smooth transition to Login.
2. **Login & Registration** — Validation, password visibility toggles, forgot password dialog, and role-aware sign-in.
3. **Home Dashboard** — Responsive Material 3 dashboard with welcome header, profile avatar, progress overview ring, quick access to URL/Email/SMS detectors, legal awareness, 20-question quiz, simulation, history, lessons, and security tips.
4. **URL / Email / SMS Phishing Detection + Result Screen** — Offline defensive analyzer checking HTTPS, IP addresses, `@` redirects, punycode, typosquatting, misleading subdomains, urgent phrasing, impersonation, confidential requests, and embedded links. Never opens suspicious URLs automatically.
5. **Legal Awareness Hub** — Simple-English expandable cards on phishing, cybercrime, digital rights, and online safety.
6. **Indian Cyber Laws** — Information Technology Act, 2000 provisions (Sections 66C, 66D, 66, 43, 72) with official references and educational disclaimer.
7. **Cybercrime Reporting Guide** — Step-by-step reporting for India with the **1930** helpline and **National Cyber Crime Reporting Portal** (`https://cybercrime.gov.in`).
8. **Phishing Awareness Lessons** — 6 interactive illustrated lessons (Phishing, Smishing, Vishing, Spear Phishing, Fake Websites, Identity Theft) with examples and Previous/Next navigation.
9. **Cybersecurity Safety Tips** — Password safety, 2FA, safe browsing, suspicious links, and online payment protection.
10. **20-Question Interactive Quiz** — One-by-one flow, answer tracking, score calculation, and full explanation review.
11. **Phishing Awareness Simulation** — Fictional email and SMS scenarios to spot suspicious clues safely (no real credentials collected).
12. **Activity History** — Timestamped log with category filter chips (Assessments, Lessons, Quizzes, Simulations, Legal Guides).
13. **User Profile & Notification Settings** — Avatar, stats, lesson/quiz/tip reminder toggles, preferred time picker, and cloud sync action.
14. **Admin Dashboard (RBAC)** — Restricted to `UserRole.admin` accounts; displays user count, lesson/quiz stats, user roster, and safety tip content management.
15. **Firebase Architecture** — Ready-to-enable Firebase Auth + Cloud Firestore service (`lib/services/firebase_progress_service.dart`), secure access rules (`firestore.rules`), and setup guide (`FIREBASE_SETUP.md`).

## `pubspec.yaml` Dependencies
Current core dependencies (zero external plugin crashes out of the box):
- `flutter` (SDK)
- `cupertino_icons: ^1.0.6`
- Dev: `flutter_test` (SDK), `flutter_lints: ^3.0.1`

Optional production plugins (see `FIREBASE_SETUP.md` and `lib/services/notification_service.dart`):
```powershell
flutter pub add firebase_core firebase_auth cloud_firestore
flutter pub add flutter_local_notifications timezone
```

## Build, Test & Generate Android APK

```powershell
cd c:\kanis\phishly

# 1. Generate android/ios/web platform folders if not present
flutter create .

# 2. Fetch packages
flutter pub get

# 3. Run static analysis and unit/widget tests
flutter analyze
flutter test

# 4. Run on an emulator or connected device
flutter run

# 5. Build a release APK
flutter build apk --release
# Output APK: build/app/outputs/flutter-apk/app-release.apk
```
