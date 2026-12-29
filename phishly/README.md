# Phishly (Flutter)

A Material 3 Flutter mobile application for phishing detection and legal awareness, featuring a clean blue-and-white theme.

## Folder Structure

```text
phishly/
├── assets/
│   ├── icons/
│   │   └── phishly_shield.svg
│   └── images/
│       └── README.md
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── dashboard_models.dart
│   │   └── user_model.dart
│   ├── screens/
│   │   ├── home_dashboard_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── splash_screen.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   └── dashboard_service.dart
│   ├── themes/
│   │   └── app_theme.dart
│   └── widgets/
│       ├── custom_text_field.dart
│       ├── dashboard_cards.dart
│       └── phishly_logo.dart
├── test/
│   └── widget_test.dart
├── analysis_options.yaml
└── pubspec.yaml
```

## Features

1. **Splash Screen** — Animated cybersecurity shield logo on a blue gradient with smooth transition to Login.
2. **Login Screen** — Email/password fields, password visibility toggle, validation, forgot password dialog, and link to Registration.
   - Demo credentials: `demo@phishly.app` / `Password123`
3. **Registration Screen** — Full name, email, password, confirm password fields, form validation, and link back to Login.
4. **Home Dashboard** — Welcome header, profile icon (with logout sheet), progress overview ring, phishing detection quick-scan shortcut, legal awareness card, interactive learning section, and horizontal security tips strip.

## Running the App

```bash
cd phishly
flutter create .        # Generates platform folders (android/ios/web) if needed
flutter pub get
flutter run
```

To run the widget test:

```bash
flutter test
```
