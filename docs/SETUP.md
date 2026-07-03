# Setup Guide

## Prerequisites

- Flutter 3.27+
- Firebase CLI (`npm install -g firebase-tools`)
- Google Cloud account (for Maps API)
- Apple Developer account (for iOS background location)

## 1. Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create project: `familyhub-private` (or your choice)
3. Enable **Google Analytics** (optional)

### Authentication

1. Authentication → Sign-in method → Enable **Google**
2. Add your support email

### Firestore

1. Firestore Database → Create database → Production mode
2. Choose a region close to your family

### Cloud Functions

Requires Blaze (pay-as-you-go) plan for scheduled functions. Free tier covers a private family app.

## 2. Register Apps

### Android

1. Project settings → Add app → Android
2. Package name: `com.familyhub.family_locator`
3. Download `google-services.json` → place in `android/app/`

### iOS

1. Add app → iOS
2. Bundle ID: `com.familyhub.familyLocator`
3. Download `GoogleService-Info.plist` → add to `ios/Runner/` in Xcode

### FlutterFire

```bash
# run from project root
flutterfire configure
```

This regenerates `lib/firebase_options.dart` with real values.

## 3. Push Notifications (FCM)

1. Firebase Console → **Project settings** → **Cloud Messaging**
2. Ensure Cloud Messaging API is enabled in Google Cloud Console
3. **iOS only:** upload your APNs authentication key (.p8) or certificate in Firebase Console → Cloud Messaging → Apple app configuration
4. Deploy Cloud Functions (includes `onAlertCreatedPush`):

```bash
cd firebase
firebase deploy --only functions
```

When any alert is created (SOS, arrival, departure), all other family members receive a push notification — even if the app is closed.

On first launch, the app requests notification permission and saves each device's FCM token to Firestore.

## 4. Google Maps

1. [Google Cloud Console](https://console.cloud.google.com) → APIs & Services
2. Enable **Maps SDK for Android** and **Maps SDK for iOS**
3. Create an API key and restrict it to your app's bundle ID / SHA-1

**Android** — edit `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_KEY_HERE" />
```

**iOS** — add to `ios/Runner/AppDelegate.swift`:

```swift
GMSServices.provideAPIKey("YOUR_KEY_HERE")
```

## 5. Deploy Backend

```bash
cd firebase
firebase login
firebase use --add   # select your project
firebase deploy --only firestore:rules,firestore:indexes,functions
```

## 6. Run the App

```bash
# run from project root
flutter pub get
flutter run
```

## 7. First Use

1. Sign in with Google on your phone (parent account)
2. Tap **Create family** → note the invite code
3. Install on other family phones → **Join with code**
4. Add places: Home, School, etc.
5. Alerts appear when members enter/leave places

## Background Location Notes

### Android

- Request `ACCESS_BACKGROUND_LOCATION` at runtime (Android 10+)
- Consider a foreground service notification for reliable updates

### iOS

- Request "Always" location permission
- Background modes are configured in Info.plist
- Apple may ask why you need always-on location during App Store review (not an issue for personal/TestFlight use)

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Map is blank | Check Maps API key and billing |
| Sign-in fails | Verify SHA-1 fingerprint in Firebase for Android |
| No alerts | Deploy Cloud Functions; check member `currentPlaceId` changes |
| No push notifications | Enable FPN in Firebase; upload APNs key for iOS; check `fcmToken` on member doc |
