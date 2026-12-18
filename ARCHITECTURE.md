# Deliverzler Architecture

Deliverzler uses **Domain-Driven Design (DDD)** combined with **feature-first modular organization**.

## Directory Structure

```text
lib/
  app/                      # App root widget and startup bootstrapper
  core/
    config/                 # AppConfig & AppEnvironment
    constants/              # App-wide constants and asset paths
    errors/                 # Domain Failure types and ErrorMapper
    exceptions/             # Typed data/infrastructure exceptions
    extensions/             # BuildContext & Dart extensions
    logger/                 # Development logger (AppLogger)
    network/                # Network connectivity contract
    router/                 # Centralized GoRouter configuration & route guards
    theme/                  # Light/Dark ThemeData, colors, spacing, typography
    utils/                  # Validators & shared utilities
    widgets/                # Reusable UI components
  features/
    authentication/         # Auth state, sign-in, registration, password reset
    profile/                # User profile & avatar management
    home/                   # Role-aware dashboard
    delivery/               # Delivery orders, parcel info, pricing, history
    tracking/               # Live GPS tracking & navigation
    location/               # Geolocator, permissions, address & Places search
    notifications/          # FCM push notifications & token management
    payments/               # Payment integration
    admin/                  # Admin order, user, rider, and pricing management
  shared/
    models/                 # Cross-feature models (e.g., UserRole)
    providers/              # Global Riverpod providers (config, prefs, theme)
    services/               # Shared platform services
    widgets/                # Shared cross-feature widgets
  main.dart                 # Entry point
```

## Layer Rules

Each feature in `lib/features/<feature>/` is divided into three layers:

1. **Domain (`domain/`)**: Pure Dart entities, repository interfaces, use cases, and domain rules. No Flutter UI or Firebase SDK imports.
2. **Data (`data/`)**: DTOs/models, Firebase/API data sources, and repository implementations. Maps raw exceptions to domain `Failure`s via `ErrorMapper`.
3. **Presentation (`presentation/`)**: Screens, reusable feature widgets, and Riverpod `Notifier` / `AsyncNotifier` providers. Business logic stays out of widgets.

## State Management & Navigation

- **Riverpod (`flutter_riverpod`)** handles dependency injection and state management via `ProviderScope` in `main.dart`.
- **GoRouter (`go_router`)** centralizes all routes in `lib/core/router/app_router.dart` with role-specific `ShellRoute` wrappers (`CustomerShellScreen`, `RiderShellScreen`, `AdminShellScreen`) and `authStateProvider`-driven redirects (in `unconfigured` mode during Phases 2–3 until Firebase Auth is wired in Phase 4).
- **Phase 3 Preview Data Isolation:** All UI preview data lives in `lib/shared/preview/preview_data.dart` so future domain/data layers remain completely separate.
- **Phase 4 Authentication & Authorization:** `lib/features/authentication/` implements `AppUser`, `AuthRepository`, domain use cases, `FirebaseAuthDataSource`, `FirestoreUserDataSource`, and `FirebaseAuthRepository`. Admin privileges require trusted Firebase ID-token custom claims (`admin == true` or `role == 'admin'`) in addition to Firestore `users/{uid}` rules in `firestore.rules`.
