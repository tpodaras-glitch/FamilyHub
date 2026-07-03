# Firebase Setup for FamilyHub

Complete Firebase configuration for your private family app. Do this **once** on [Firebase Console](https://console.firebase.google.com), then connect your local project.

---

## What Firebase powers in FamilyHub

| Service | Purpose |
|---------|---------|
| **Authentication** | Google sign-in for family members |
| **Firestore** | Families, members, places, locations, alerts |
| **Cloud Functions** | Arrival/departure alerts, SOS push, history cleanup |
| **Cloud Messaging (FCM)** | Push notifications to phones |

---

## Step 1 — Create project

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project**
3. Name: e.g. `familyhub-smith` (must be globally unique)
4. Google Analytics: optional (off is fine)
5. Click **Create project**

### Upgrade to Blaze plan

Cloud Functions require the **Blaze (pay-as-you-go)** plan.

1. Project settings (gear icon) → **Usage and billing**
2. **Modify plan** → **Blaze**
3. Set a budget alert at $5/month if you want peace of mind

For 4–6 family members, cost is typically **$0–2/month** (within free tier).

---

## Step 2 — Authentication

1. **Build** → **Authentication** → **Get started**
2. **Sign-in method** tab
3. Enable **Google**
4. Set a **Project support email** (your Gmail)
5. Save

No extra OAuth client setup needed — Firebase creates it automatically when you register Android/iOS apps.

---

## Step 3 — Firestore database

1. **Build** → **Firestore Database** → **Create database**
2. Choose **Production mode** (security rules are in this repo)
3. Pick a region close to your family (e.g. `europe-west1`, `us-central1`)
4. Enable

---

## Step 4 — Register Android app

1. Project settings → **General** → **Add app** → **Android**
2. Fill in:

| Field | Value |
|-------|-------|
| Android package name | `com.familyhub.family_locator` |
| App nickname | `FamilyHub Android` (optional) |

3. Click **Register app**
4. Download **`google-services.json`**
5. Place it here (exact path):

```
android/app/google-services.json
```

6. Skip the SDK steps in the console — Flutter handles this
7. Click **Continue to console**

### Add SHA-1 fingerprint (required for Google Sign-In)

On your computer:

```bash
cd android
./gradlew signingReport
```

Copy the **SHA-1** under `Variant: debug`.

Back in Firebase Console → Project settings → **Your apps** → Android app → **Add fingerprint** → paste SHA-1 → Save.

> Repeat with your **release** SHA-1 when you build a production APK.

---

## Step 5 — Register iOS app

1. Project settings → **Add app** → **iOS**
2. Fill in:

| Field | Value |
|-------|-------|
| Apple bundle ID | `com.familyhub.familyLocator` |
| App nickname | `FamilyHub iOS` (optional) |

3. Download **`GoogleService-Info.plist`**
4. Place it here:

```
ios/Runner/GoogleService-Info.plist
```

5. Continue to console

---

## Step 6 — FlutterFire (connect app to Firebase)

On your Mac/PC with Flutter installed:

```bash
# run from project root
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"   # if flutterfire not found
flutterfire configure
```

When prompted:
- Select your Firebase project
- Select platforms: **Android** and **iOS** (space to select, enter to confirm)

This regenerates `lib/firebase_options.dart` with real API keys.

---

## Step 7 — Push notifications (FCM)

### Android
Works automatically once `google-services.json` is in place. No extra Firebase steps.

### iOS — upload APNs key

1. [Apple Developer](https://developer.apple.com/account/resources/authkeys/list) → **Keys** → **+**
2. Name: `FamilyHub Push`, enable **Apple Push Notifications service (APNs)**
3. Download the **.p8** file (only downloadable once — save it safely)
4. Note your **Key ID** and **Team ID**

In Firebase Console:
1. Project settings → **Cloud Messaging** tab
2. Under **Apple app configuration** → **Upload**
3. Upload the .p8 file, enter Key ID and Team ID

---

## Step 8 — Link CLI and deploy backend

```bash
npm install -g firebase-tools
firebase login
cd firebase
cp .firebaserc.example .firebaserc
```

Edit `.firebaserc` — replace `YOUR_FIREBASE_PROJECT_ID` with your actual project ID (shown in Firebase Console URL).

Deploy everything:

```bash
cd ..   # back to repo root
./scripts/deploy-backend.sh
```

Or manually:

```bash
cd firebase/functions && npm install && npm run build && cd ..
firebase deploy --only firestore:rules,firestore:indexes,functions
```

### Verify functions deployed

Firebase Console → **Build** → **Functions**. You should see:

| Function | Trigger |
|----------|---------|
| `onMemberLocationUpdate` | Firestore: members updated |
| `onAlertCreatedPush` | Firestore: alerts created |
| `cleanupOldLocationHistory` | Scheduled daily |

---

## Step 9 — Verify setup locally

```bash
./scripts/check-firebase-setup.sh
```

Fix any errors it reports, then run the app:

```bash
# run from project root
flutter pub get
flutter run
```

---

## Firestore data structure (after first use)

Once a family signs in, you'll see these collections in Firebase Console → Firestore:

```
families/{familyId}
  name, inviteCode, createdBy, locationRetentionDays

members/{uid}                    ← doc ID = Firebase Auth UID
  familyId, displayName, email, role
  latitude, longitude, batteryLevel, lastSeen
  currentPlaceId, fcmToken, sosActive

places/{placeId}
  familyId, name, latitude, longitude, radius, type

locationHistory/{pointId}
  familyId, memberId, latitude, longitude, timestamp

alerts/{alertId}
  familyId, memberId, type, message, timestamp, read
```

Security rules ensure **only your family members** can read/write their group's data.

---

## Firebase Console quick links (after setup)

Replace `YOUR_PROJECT_ID` with your project ID:

| Task | Where |
|------|-------|
| View family data | Firestore → Data |
| Check push tokens | Firestore → `members` → `fcmToken` field |
| View function logs | Functions → select function → Logs |
| Manage users | Authentication → Users |
| Billing | Usage and billing |

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `YOUR_PROJECT_ID` in app | FlutterFire not run | Run `flutterfire configure` |
| Google Sign-In fails | Missing SHA-1 | Add fingerprint (Step 4) |
| `Permission denied` | Rules not deployed | `firebase deploy --only firestore:rules` |
| Functions not firing | Blaze plan not enabled | Upgrade plan (Step 1) |
| `google-services.json` missing | File not downloaded | Download from Firebase, place in `android/app/` |
| Push not working (iOS) | No APNs key | Upload .p8 (Step 7) |
| Index error in logs | Indexes not deployed | `firebase deploy --only firestore:indexes` |

---

## Architecture

```
Phone A (child)                    Firebase                      Phone B (parent)
     │                                │                               │
     │── upload GPS every 3 min ─────►│ Firestore: members/           │
     │                                │                               │
     │                                │── onMemberLocationUpdate ────►│ alert created
     │                                │                               │
     │── SOS button ─────────────────►│ Firestore: alerts/            │
     │                                │── onAlertCreatedPush ────────►│ FCM push 🔔
     │                                │                               │
     │◄──── read family locations ────│◄── read family locations ─────│
```

---

## Next step

Once Firebase is configured, continue with [`DEPLOY.md`](DEPLOY.md) to install on family phones and run the test checklist.
