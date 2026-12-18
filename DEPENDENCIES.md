# Deliverzler Dependencies

Target toolchain: **Flutter 3.44.1** | **Dart 3.12.1**

## Runtime Dependencies

| Package | Version | Purpose |
| --- | --- | --- |
| `flutter_riverpod` | `^3.5.0` | State management and dependency injection |
| `go_router` | `^18.2.1` | Centralized declarative routing and auth/role guards |
| `shared_preferences` | `^2.5.6` | Local persistence for user preferences (theme mode) |
| `firebase_core` | `^5.3.0` | Firebase initialization |
| `firebase_auth` | `^7.2.0` | Email/Password & Google Sign-In authentication |
| `cloud_firestore` | `^7.3.0` | Realtime orders, profiles, addresses, tracking, audit logs |
| `firebase_storage` | `^14.2.0` | Proof-of-delivery & profile image storage |
| `firebase_messaging` | `^17.2.0` | Push notifications (FCM) |
| `google_sign_in` | `^7.2.0` | Google OAuth sign-in |
| `google_maps_flutter` | `^2.18.1` | Maps SDK for Android |
| `geolocator` | `^14.2.0` | Device GPS location & permissions |
| `geocoding` | `^5.1.0` | Reverse geocoding |
| `flutter_local_notifications` | `^23.2.0` | Foreground push notification display |
| `image_picker` | `^1.2.4` | Proof-of-delivery photo capture/selection |
| `cupertino_icons` | `^1.0.8` | Standard icon set |

## Dev Dependencies

| Package | Version | Purpose |
| --- | --- | --- |
| `flutter_test` | SDK | Unit and widget testing framework |
| `flutter_lints` | `^6.0.0` | Recommended Dart/Flutter lint rules |
| `mocktail` | `^1.0.5` | Null-safe mocking for unit, repository, and provider tests |
