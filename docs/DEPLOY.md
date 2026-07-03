# Deploy & Test on Family Phones

> **Firebase not set up yet?** Start with [`FIREBASE.md`](FIREBASE.md) first, then come back here.

Step-by-step guide to get FamilyHub running on your family's devices. Allow about **30–45 minutes** for first-time setup.

---

## Overview

```
1. Firebase project       (10 min, once)
2. Deploy backend         (5 min, once)
3. Configure app keys     (10 min, once)
4. Install on phones      (5 min per phone)
5. Run test checklist     (15 min)
```

---

## Part 1 — Firebase project (one time)

### 1.1 Create project

1. Open [Firebase Console](https://console.firebase.google.com)
2. **Add project** → name it e.g. `familyhub-smith`
3. Upgrade to **Blaze plan** (pay-as-you-go) — required for Cloud Functions. A private family app stays within free tier limits.

### 1.2 Enable services

| Service | Where | Action |
|---------|-------|--------|
| Authentication | Build → Authentication | Enable **Google** sign-in |
| Firestore | Build → Firestore | Create database (Production mode) |
| Cloud Messaging | Project settings → Cloud Messaging | Note sender ID |

### 1.3 Register Android app

1. Project settings → **Add app** → Android
2. Package name: `com.familyhub.family_locator`
3. Download `google-services.json`
4. Place it at: `android/app/google-services.json`

### 1.4 Register iOS app

1. Project settings → **Add app** → iOS
2. Bundle ID: `com.familyhub.familyLocator`
3. Download `GoogleService-Info.plist`
4. Place it at: `ios/Runner/GoogleService-Info.plist`

### 1.5 FlutterFire configure

On your Mac/PC with Flutter installed:

```bash
# run from project root
dart pub global activate flutterfire_cli
flutterfire configure
```

Select your Firebase project and both platforms. This updates `lib/firebase_options.dart`.

### 1.6 Google Sign-In — Android SHA-1

Google Sign-In requires your app's SHA-1 fingerprint in Firebase.

**Debug builds** (testing):

```bash
cd android
./gradlew signingReport
```

Copy the **SHA-1** under `Variant: debug` → Firebase Console → Project settings → Your Android app → **Add fingerprint**.

**Release builds** (APK you share with family): add the release SHA-1 too once you create a keystore.

### 1.7 Google Maps API key

1. [Google Cloud Console](https://console.cloud.google.com) → same project as Firebase
2. **APIs & Services → Library** → enable:
   - Maps SDK for Android
   - Maps SDK for iOS
3. **Credentials → Create credentials → API key**
4. Restrict the key:
   - Android: package `com.familyhub.family_locator` + your SHA-1
   - iOS: bundle ID `com.familyhub.familyLocator`

**Android** — edit `android/app/src/main/AndroidManifest.xml`:

```xml
android:value="AIzaSy..."   <!-- your real key -->
```

**iOS** — edit `ios/Runner/Info.plist`:

```xml
<key>GMSApiKey</key>
<string>AIzaSy...</string>   <!-- your real key -->
```

### 1.8 Push notifications — iOS APNs

1. [Apple Developer](https://developer.apple.com) → Keys → create **APNs Auth Key** (.p8)
2. Firebase Console → Project settings → Cloud Messaging → Apple app
3. Upload the .p8 key with your Team ID and Key ID

Android push works without extra setup.

---

## Part 2 — Deploy backend (one time)

```bash
cd firebase
npm install -g firebase-tools   # if not installed
firebase login
firebase use --add                # select your project
./scripts/deploy-backend.sh       # or see commands below
```

Manual deploy:

```bash
cd firebase/functions && npm install && npm run build && cd ..
firebase deploy --only firestore:rules,firestore:indexes,functions
```

Confirm in Firebase Console → Functions that these are active:

- `onMemberLocationUpdate`
- `onAlertCreatedPush`
- `cleanupOldLocationHistory`

---

## Part 3 — Install on Android phones

### Option A: USB debug (fastest for first test)

```bash
# run from project root
flutter pub get
flutter devices                   # confirm phone appears
flutter run --release
```

Enable **Developer options → USB debugging** on the phone.

### Option B: Share APK (no computer needed after build)

```bash
# run from project root
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

Share via AirDrop, email, or Google Drive. On each phone:

1. Open the APK file
2. Allow **Install from unknown sources** if prompted
3. Install and open FamilyHub

---

## Part 4 — Install on iPhones

Requires a Mac with Xcode.

### Option A: Direct install (your devices only)

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select your Apple ID under **Signing & Capabilities**
3. Connect iPhone → select device → **Run**

### Option B: TestFlight (best for family)

1. Enroll in [Apple Developer Program](https://developer.apple.com/programs/) ($99/year)
2. Xcode → **Product → Archive** → Distribute → TestFlight
3. Add family members as testers in App Store Connect
4. They install via the TestFlight app

---

## Part 5 — First launch on each phone

Do this on **Phone 1 (parent)** first:

1. Open FamilyHub → **Continue with Google**
2. Tap **Create family** → name it e.g. "Smith Family"
3. **Copy the 6-character invite code** (Family tab)

Then on **every other family phone**:

1. Sign in with Google
2. Tap **Join with code** → enter the invite code
3. Choose role: **Child** or **Guest**
4. Allow **Location** → choose **Always** (iOS) or **Allow all the time** (Android)
5. Allow **Notifications**

Finally on **parent phone**:

1. Go to **Places** → add **Home** and **School** (or other key places)
2. Set radius ~150m

---

## Part 6 — Test checklist

Run through this with **two phones** (parent + child). Check each box.

### Sign-in & family

- [ ] Parent creates family and sees invite code
- [ ] Child joins with invite code
- [ ] Both appear on **Map** tab
- [ ] Both appear on **Family** tab

### Live location

- [ ] Child's dot appears on parent's map within ~3 minutes
- [ ] Battery % shows on member card
- [ ] "Last seen" or current place updates when moving

### Saved places

- [ ] Parent adds Home place at current location
- [ ] Child walks/drives to that place
- [ ] Child's card shows place name (e.g. "Home")

### Arrival / departure alerts

- [ ] Child arrives at saved place → parent gets alert in **Alerts** tab
- [ ] Child leaves place → parent gets departure alert
- [ ] Push notification arrives on parent's phone (app in background)

### SOS

- [ ] Child **holds SOS button** for 2 seconds
- [ ] Parent sees red banner at top
- [ ] Parent receives **push notification** (close app first to test)
- [ ] Parent taps **Resolve** in Alerts tab → banner clears

### Location history

- [ ] **History** tab shows child's movements from last few hours

---

## Quick troubleshooting

| Problem | Fix |
|---------|-----|
| Google Sign-In fails (Android) | Add SHA-1 fingerprint to Firebase (see 1.6) |
| Map is grey/blank | Check Maps API key + billing enabled in Google Cloud |
| "Permission denied" in app | Redeploy Firestore rules: `firebase deploy --only firestore:rules` |
| No arrival alerts | Deploy functions; verify places saved; wait for location upload |
| No push notifications | Check `fcmToken` field exists on member doc in Firestore |
| iOS push not working | Upload APNs .p8 key to Firebase Cloud Messaging |
| Location stops updating | Grant "Always" location; disable battery optimization for FamilyHub (Android) |

### Verify in Firestore Console

After testing, you should see data in:

- `families/` — your family doc with invite code
- `members/` — one doc per phone (with `latitude`, `fcmToken`)
- `places/` — Home, School, etc.
- `alerts/` — arrival/departure/SOS alerts
- `locationHistory/` — GPS points

---

## Android battery optimization

For reliable background location on Android:

1. Settings → Apps → FamilyHub → Battery → **Unrestricted**
2. Settings → Location → FamilyHub → **Allow all the time**

---

## Cost estimate (private family)

For 4–6 family members, expect **$0–2/month** on Firebase Blaze (mostly within free tier):

- Firestore reads/writes from location uploads
- Cloud Functions invocations for alerts
- FCM push is free

---

## Done!

Once all checklist items pass, your family app is live. No App Store submission needed if you distribute the APK (Android) or TestFlight (iOS) privately.

Next features to build: check-in button, missed arrival alerts — see README Phase 2.
