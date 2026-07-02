# FamilyHub — Private Family Locator

A private Flutter + Firebase app for real-time family location sharing, saved places, and geofencing alerts. Built for a single family — not a public product.

## MVP Features

| Feature | Status |
|---------|--------|
| Google sign-in | ✅ |
| Create / join family via invite code | ✅ |
| Live map with family members | ✅ |
| Location updates every ~3 minutes | ✅ |
| Battery level on member cards | ✅ |
| Last seen / current place | ✅ |
| Saved places (Home, School, etc.) | ✅ |
| Arrival / departure alerts (Cloud Function) | ✅ |
| Location history (48 hours) | ✅ |
| SOS button (hold 2s) | ✅ |
| Push notifications (FCM) | ✅ |

## Project Structure

```
├── app/                  # Flutter mobile app
├── firebase/
│   ├── firestore.rules   # Private family-only security rules
│   ├── firestore.indexes.json
│   └── functions/        # Geofencing alert triggers
└── docs/
    ├── ANDROID.md          # Android-only setup ← start here
    ├── FIREBASE.md         # Firebase reference
    ├── SETUP.md            # Configuration reference
    └── DEPLOY.md           # Deploy & test (Android + iOS)
```

## Android-only setup (start here)

**[`docs/ANDROID.md`](docs/ANDROID.md)** — Firebase + build APK + install on family phones. No iPhone needed.

Other docs:
- [`docs/FIREBASE.md`](docs/FIREBASE.md) — Firebase reference (Android + iOS)
- [`docs/DEPLOY.md`](docs/DEPLOY.md) — Full deploy guide (Android + iOS)

Quick commands:

```bash
# Deploy backend (once)
./scripts/deploy-backend.sh

# Build Android APK to share with family
./scripts/build-android-apk.sh
```

## Quick Start (developer reference)

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication** (Google provider)
3. Create a **Firestore** database
4. Enable **Cloud Functions** (Blaze plan required for scheduled cleanup)
5. Add Android/iOS apps and run FlutterFire configure:

```bash
cd app
dart pub global activate flutterfire_cli
flutterfire configure
```

6. Add your Google Maps API key:
   - Android: `app/android/app/src/main/AndroidManifest.xml`
   - iOS: `app/ios/Runner/AppDelegate.swift` (see SETUP.md)

7. Deploy Firebase backend:

```bash
cd firebase
firebase deploy --only firestore:rules,firestore:indexes,functions
```

8. Run the app:

```bash
cd app
flutter pub get
flutter run
```

## How It Works

1. **Parent** creates a family and gets a 6-character invite code
2. **Family members** join with the code (child or guest role)
3. Each device uploads GPS + battery every 3 minutes to Firestore
4. The app detects which saved place the member is inside
5. A Cloud Function fires when `currentPlaceId` changes → arrival/departure alert

## Privacy

- Only users in your family group can read location data (enforced by Firestore rules)
- Location history is auto-deleted after 30 days (configurable per family)
- No public signup — invite code required

## Phase 2 (Not Yet Built)

- Check-in requests
- Driving / walking status
- Weekly movement summary

See `docs/SETUP.md` for full configuration details.
