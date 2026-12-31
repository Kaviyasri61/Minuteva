# Minuteva — Beginner-Friendly Firebase Setup Guide

Follow these steps to connect **Minuteva** to **Firebase Authentication** and **Cloud Firestore**.

## 1. Create a Firebase Project
1. Go to https://console.firebase.google.com/ and sign in with Google.
2. Click **Add project** and name it `minuteva-app`.
3. Disable Google Analytics for now (optional) and click **Create project**.

## 2. Enable Firebase Authentication
1. In the left menu, open **Build → Authentication**.
2. Click **Get started**.
3. Under **Sign-in method**, enable **Email/Password** and click **Save**.

## 3. Create Cloud Firestore Database
1. Open **Build → Firestore Database**.
2. Click **Create database**.
3. Choose **Start in production mode** and select the region closest to your users.
4. Go to the **Rules** tab and paste the contents of `Source-Code/firestore.rules`, then click **Publish**.

## 4. Register Your Android App
1. Install the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Inside `Source-Code/`, run:
   ```bash
   flutterfire configure
   ```
3. Select your `minuteva-app` project and Android platform.
4. This generates `lib/firebase_options.dart` and updates `android/app/google-services.json`.

## 5. Add Firebase Packages
Inside `Source-Code/`, run:
```bash
flutter pub add firebase_core firebase_auth cloud_firestore
flutter pub get
```

## 6. Initialize Firebase in `lib/main.dart`
```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MinutevaApp());
}
```
