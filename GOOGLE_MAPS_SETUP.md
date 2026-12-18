# Google Maps Setup Guide

Google Maps is **not configured** in Phase 2. Complete these steps before Phase 7 (Maps, Location & Live Tracking).

## 1. Google Cloud Project & Billing

1. Open [Google Cloud Console](https://console.cloud.google.com/) and select your Firebase/Deliverzler project.
2. Enable a **Billing Account** (required for Maps SDK, Places API, and Routes API).

## 2. Enable Required APIs

Enable the following APIs in **APIs & Services -> Library**:

- **Maps SDK for Android**
- **Places API (New)**
- **Routes API** (for route polylines, distance, and ETA)
- **Geocoding API** (if server/REST reverse geocoding is used)

## 3. Create & Restrict API Keys

Never use unrestricted API keys. Create separate keys for:

1. **Android SDK Key** (for `google_maps_flutter`):
   - Application restriction: **Android apps**
   - Package name: `com.deliverzler.app`
   - SHA-1 certificate fingerprint: your debug/release keystore SHA-1
   - API restriction: **Maps SDK for Android**
2. **Backend / REST Key** (for Routes & Places):
   - Prefer calling Routes/Places from **Firebase Cloud Functions** so the key never ships in the mobile binary.

## 4. Android Manifest Configuration

Once you have your restricted Android key, configure `android/app/src/main/AndroidManifest.xml` using a Gradle manifest placeholder (injected from `local.properties` or CI secrets, never hardcoded):

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${MAPS_API_KEY}" />
```

And add location permissions when implementing Phase 7:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

## 5. Obtaining SHA-1 Fingerprint

```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```
