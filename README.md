# FamilyHub

Private family location app — live map, saved places, geofencing alerts, SOS, and push notifications. Built for **your family only** (invite code required).

## Features

| Feature | Status |
|---------|--------|
| Google sign-in | ✅ |
| Create / join family via invite code | ✅ |
| Live map with family members | ✅ |
| Location updates every ~3 minutes | ✅ |
| Battery level + last seen | ✅ |
| Saved places (Home, School, etc.) | ✅ |
| Arrival / departure alerts | ✅ |
| Location history (48 hours) | ✅ |
| SOS button (hold 2s) | ✅ |
| Push notifications (FCM) | ✅ |

## Project structure

When you open this repo in Cursor, you should see:

```
FamilyHub/
├── pubspec.yaml          ← Flutter project root
├── android/              ← Android app (google-services.json goes here)
├── ios/
├── lib/                  ← App source code
├── firebase/             ← Firestore rules + Cloud Functions
├── docs/                 ← Setup guides
└── scripts/              ← Deploy helpers
```

## Quick start (Android)

1. **Clone this repo**
   ```bash
   git clone https://github.com/tpodaras-glitch/FamilyHub.git
   cd FamilyHub
   ```

2. **Follow [`docs/ANDROID.md`](docs/ANDROID.md)** — Firebase, Maps key, deploy backend

3. **Download `google-services.json`** from Firebase → save to:
   ```
   android/app/google-services.json
   ```

4. **Build APK**
   ```bash
   ./scripts/build-android-apk.sh
   ```

5. **Install** `build/app/outputs/flutter-apk/app-release.apk` on family phones

## Verify setup

```bash
./scripts/check-firebase-setup.sh --android-only
```

## Documentation

| Guide | Purpose |
|-------|---------|
| [`docs/ANDROID.md`](docs/ANDROID.md) | Android-only setup (start here) |
| [`docs/FIREBASE.md`](docs/FIREBASE.md) | Firebase reference |
| [`docs/DEPLOY.md`](docs/DEPLOY.md) | Deploy + test checklist |
| [`docs/SCHEMA.md`](docs/SCHEMA.md) | Firestore data model |

## Scripts

```bash
./scripts/deploy-backend.sh              # Deploy Firestore rules + Cloud Functions
./scripts/build-android-apk.sh           # Build release APK
./scripts/check-firebase-setup.sh --android-only
```

## Phase 2 (not built yet)

- Check-in button ("I arrived safely")
- Missed arrival alerts
- Driving / walking status
- Weekly movement summary

## License

Private family use.
