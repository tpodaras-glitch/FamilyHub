# Family-App-Locator

Application that locates Family members

## Where is the Flutter app?

The mobile app is inside the **`app/`** folder:

```
Family-App-Locator/
├── app/                    ← Flutter app (open this for pubspec.yaml, android/, lib/)
│   ├── pubspec.yaml
│   ├── android/
│   │   └── app/
│   │       └── google-services.json   ← download from Firebase (see README there)
│   └── lib/
├── firebase/               ← backend (Firestore rules + Cloud Functions)
├── docs/                   ← setup guides
│   └── ANDROID.md          ← start here for Android setup
└── scripts/
```

## Quick start (Android)

1. Clone this repo
2. Follow **[docs/ANDROID.md](docs/ANDROID.md)**
3. Download `google-services.json` from Firebase → put in `app/android/app/`

## Don't see the `app/` folder?

You may have opened the wrong directory in Cursor. Use **File → Open Folder** and select the cloned `Family-App-Locator` folder (not a parent or empty folder).
