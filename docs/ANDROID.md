# Android Setup — FamilyHub

Everything you need to get FamilyHub running on **Android phones only**. No iPhone or Apple Developer account required.

**Time:** ~30 minutes first time, then ~5 minutes per extra phone.

---

## What you need

- A computer (Windows, Mac, or Linux)
- [Flutter](https://docs.flutter.dev/get-started/install) installed
- [Android Studio](https://developer.android.com/studio) (for SDK + optional USB debugging)
- A Google account
- Android phones (Android 8+ recommended)

---

## Part 1 — Firebase (~10 min)

### 1. Create project

1. [console.firebase.google.com](https://console.firebase.google.com) → **Add project**
2. Name it e.g. `familyhub-smith`
3. **Create project**

### 2. Upgrade to Blaze plan

**Build** → **Functions** won't work without this.

1. Project settings (gear) → **Usage and billing** → **Modify plan** → **Blaze**
2. Optional: set a $5/month budget alert

Cost for a family of 4–6: typically **$0–2/month**.

### 3. Enable Google Sign-In

1. **Build** → **Authentication** → **Get started**
2. **Sign-in method** → **Google** → Enable
3. Set support email → Save

### 4. Create Firestore

1. **Build** → **Firestore Database** → **Create database**
2. **Production mode**
3. Pick a region near you → Enable

### 5. Register Android app

1. Project settings → **Add app** → **Android**
2. Package name (exact):

```
com.familyhub.family_locator
```

3. Register → download **`google-services.json`**
4. Save to:

```
android/app/google-services.json
```

### 6. Add SHA-1 fingerprint (required for Google Sign-In)

```bash
cd android
./gradlew signingReport
```

On Windows use `gradlew.bat signingReport`.

Copy **SHA-1** from the `Variant: debug` row.

Firebase Console → Project settings → Your Android app → **Add fingerprint** → paste → Save.

> When you build a release APK for family, run signingReport again and add the **release** SHA-1 too.

---

## Part 2 — Connect app to Firebase (~5 min)

```bash
# run from project root
dart pub global activate flutterfire_cli
flutterfire configure
```

When prompted:
- Select your Firebase project
- Select **Android only** (deselect iOS if shown)

This updates `lib/firebase_options.dart` with real keys.

Verify:

```bash
./scripts/check-firebase-setup.sh --android-only
```

---

## Part 3 — Google Maps API key (~5 min)

Firebase does **not** include Maps — you need a separate API key.

1. [Google Cloud Console](https://console.cloud.google.com) → select the **same project** as Firebase
2. **APIs & Services** → **Library** → enable **Maps SDK for Android**
3. **Credentials** → **Create credentials** → **API key**
4. Restrict the key:
   - Application restrictions → **Android apps**
   - Package: `com.familyhub.family_locator`
   - SHA-1: same fingerprint from Part 1 step 6

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSy..." />
```

Replace with your real key.

---

## Part 4 — Deploy backend (~5 min)

```bash
npm install -g firebase-tools
firebase login

cd firebase
cp .firebaserc.example .firebaserc
```

Edit `.firebaserc` — set your project ID:

```json
{
  "projects": {
    "default": "familyhub-smith"
  }
}
```

Deploy:

```bash
cd ..   # repo root
./scripts/deploy-backend.sh
```

Confirm in Firebase Console → **Functions** — three functions listed:
- `onMemberLocationUpdate`
- `onAlertCreatedPush`
- `cleanupOldLocationHistory`

---

## Part 5 — Build & install APK

### Option A — USB cable (fastest for testing)

1. Enable **Developer options** on phone → **USB debugging**
2. Connect phone to computer

```bash
# run from project root
flutter pub get
flutter devices          # confirm phone listed
flutter run --release
```

### Option B — Share APK (best for family)

```bash
./scripts/build-android-apk.sh
```

APK path:

```
build/app/outputs/flutter-apk/app-release.apk
```

Share via Google Drive, WhatsApp, or email. On each phone:

1. Open the APK file
2. Allow **Install unknown apps** if prompted
3. Install → Open FamilyHub

---

## Part 6 — Set up your family (~5 min)

### Phone 1 — Parent

1. Open FamilyHub → **Continue with Google**
2. **Create family** → name it e.g. "Smith Family"
3. Go to **Family** tab → **copy invite code**
4. Go to **Places** → add **Home** (tap Add place at current location)

### Every other phone

1. **Continue with Google**
2. **Join with code** → enter invite code → role **Child**
3. Allow **Location** → **Allow all the time**
4. Allow **Notifications**

### Android battery settings (important)

On **every phone**, so location keeps updating in background:

1. Settings → Apps → FamilyHub → Battery → **Unrestricted**
2. Settings → Location → FamilyHub → **Allow all the time**

---

## Part 7 — Test checklist

Use two Android phones (parent + child):

| Test | Pass? |
|------|-------|
| Parent creates family, child joins with code | ☐ |
| Both appear on Map tab | ☐ |
| Child's location updates on parent's map (~3 min) | ☐ |
| Battery % shows on member card | ☐ |
| Parent adds Home place | ☐ |
| Child at Home → parent gets arrival alert | ☐ |
| Child leaves Home → departure alert | ☐ |
| Push notification on parent phone (app closed) | ☐ |
| Child holds SOS 2 sec → parent gets push + red banner | ☐ |
| Parent taps Resolve in Alerts tab | ☐ |

### Verify in Firebase Console

**Firestore** → Data tab should show:
- `families/` — your family
- `members/` — each phone with `latitude`, `fcmToken`
- `places/` — Home, etc.
- `alerts/` — arrival/SOS records

---

## Troubleshooting (Android)

| Problem | Fix |
|---------|-----|
| Google Sign-In fails | Add SHA-1 to Firebase (Part 1 step 6) |
| Map is blank/grey | Maps API key + enable billing in Google Cloud |
| `google-services.json` missing | Download from Firebase, place in `android/app/` |
| Permission denied errors | Run `./scripts/deploy-backend.sh` again |
| No push notifications | Check Firestore → `members` → `fcmToken` exists; allow notifications |
| Location stops updating | Battery → Unrestricted; Location → Allow all the time |
| APK won't install | Enable "Install unknown apps" for your file manager |

Run the checker anytime:

```bash
./scripts/check-firebase-setup.sh --android-only
```

---

## Quick command reference

```bash
# Check setup
./scripts/check-firebase-setup.sh --android-only

# Deploy Firebase backend
./scripts/deploy-backend.sh

# Build APK for family
./scripts/build-android-apk.sh

# Run on connected phone
# Run on connected phone
flutter pub get
flutter run --release
```

---

## Done

Your family Android app is live. No Play Store needed — share the APK privately.

**Next features to build:** check-in button, missed arrival alerts (see README Phase 2).
