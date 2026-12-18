# Deliverzler

Deliverzler is an e-commerce delivery management platform built with Flutter, Riverpod, GoRouter, Firebase, and Google Maps.

## Supported Roles

- **Customer:** Create delivery orders, manage pickup/destination addresses, view parcel pricing estimates, pay, track deliveries live, and view order history.
- **Delivery Rider:** Receive assigned deliveries, navigate with Google Maps, update delivery status, and capture proof of delivery.
- **Administrator:** Manage orders, assign riders, manage customers and riders, and configure delivery pricing.

## Tech Stack

- **Framework:** Flutter `3.44.1` / Dart `3.12.1`
- **State Management & DI:** Riverpod (`flutter_riverpod`)
- **Navigation:** GoRouter (`go_router`)
- **Backend:** Firebase (Auth, Cloud Firestore, Storage, Cloud Messaging, App Check) — *pending setup*
- **Maps & Location:** Google Maps SDK, Geolocator, Geocoding, Places/Routes APIs — *pending setup*
- **Android Application ID:** `com.deliverzler.app`

## Current Status

- **Phase 1 (Audit):** Completed
- **Phase 2 (Initialization & Architecture):** Completed
- **Phase 3 (Design System & Role-Based UI/UX):** Completed
- **Phase 4 (Authentication & Role-Based Access):** Architecture, DDD domain/data/presentation, GoRouter guards, and `firestore.rules` implemented and unit-tested; awaiting Firebase Console + `flutterfire configure` credentials.

## Getting Started

1. Ensure Flutter `3.44.1`+ is installed (`flutter doctor -v`).
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis and tests:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
4. Follow [FIREBASE_SETUP.md](FIREBASE_SETUP.md) and [GOOGLE_MAPS_SETUP.md](GOOGLE_MAPS_SETUP.md) before enabling backend/maps features.

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — DDD + feature-first architecture and layer rules
- [DEPENDENCIES.md](DEPENDENCIES.md) — Installed and planned dependencies
- [FIREBASE_SETUP.md](FIREBASE_SETUP.md) — Step-by-step Firebase setup guide
- [GOOGLE_MAPS_SETUP.md](GOOGLE_MAPS_SETUP.md) — Google Maps & Location setup guide
- [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md) — Phase-by-phase progress log

## Screenshots

| Splash & Environment Status | Customer Home | Rider Dashboard | Admin Dashboard |
| :---: | :---: | :---: | :---: |
| ![Splash Screen](docs/screenshots/splash.png) | ![Customer Home](docs/screenshots/customer_home.png) | ![Rider Dashboard](docs/screenshots/rider_dashboard.png) | ![Admin Dashboard](docs/screenshots/admin_dashboard.png) |
