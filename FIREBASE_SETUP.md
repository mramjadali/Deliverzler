# Firebase Setup Guide

Firebase is **not configured** in Phase 2. Follow these steps before starting Phase 4 (Authentication) and Phase 6 (Firestore / Storage / FCM).

## 1. Create a Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project**, name it `Deliverzler` (or separate `deliverzler-dev` / `deliverzler-prod` projects).
3. Enable Google Analytics if desired and finish creation.

## 2. Register the Android Application

1. In Project Overview, click **Add app** -> **Android**.
2. Enter Android package name: **`com.deliverzler.app`**.
3. Add your debug/release **SHA-1** fingerprint (required for Google Sign-In and App Check).
4. Download `google-services.json` and place it at `android/app/google-services.json` (do **not** commit production secrets to public repositories).

## 3. Install Firebase CLI & FlutterFire CLI

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Ensure `%USERPROFILE%\AppData\Local\Pub\Cache\bin` is on your Windows `PATH`.

## 4. Generate `firebase_options.dart`

From the project root (`C:\Users\phoenix\Downloads\Deliverzler`):

```bash
flutterfire configure --project=<your-firebase-project-id> --platforms=android
```

This generates `lib/firebase_options.dart` and updates Android Gradle configuration.

## 5. Configure Firebase Services

- **Authentication:** Enable **Email/Password** and **Google** sign-in providers in **Authentication -> Sign-in method**.
- **Cloud Firestore:** Create database in production mode; deploy `firestore.rules` with role-based access control (`customer`, `rider`, `admin`).
- **Firebase Storage:** Enable Storage; deploy `storage.rules` enforcing file size/type validation and authenticated user ownership.
- **Cloud Messaging (FCM):** Enabled by default with `google-services.json`; configure Android notification channel and runtime permission (`POST_NOTIFICATIONS` on Android 13+).
- **App Check:** Enable Play Integrity provider for Android in **App Check** and use the debug provider during local development.

## 6. Runtime Configuration Flag

When running locally after configuring Firebase, pass:

```bash
flutter run --dart-define=FIREBASE_CONFIGURED=true
```

## 7. Testing Security Rules with Firebase Emulator Suite

1. Install Java (JDK 11+) and Firebase CLI (`npm install -g firebase-tools`).
2. Initialize emulators in the project root:
   ```bash
   firebase init emulators
   ```
   Select **Authentication Emulator** and **Firestore Emulator**.
3. Start the emulators:
   ```bash
   firebase emulators:start --only auth,firestore
   ```
4. Verify `firestore.rules` (do not deploy without explicit authorization):
   - Confirm a Customer cannot create or update `role: 'admin'`.
   - Confirm a Rider cannot change `accountStatus` from `pendingApproval` to `active`.
   - Confirm a user can only update `fullName`, `phoneNumber`, `profileImageUrl`, and `updatedAt` on their own `users/{uid}` document.
   - Confirm Admin operations require custom ID-token claims (`admin: true` or `role: 'admin'`).
