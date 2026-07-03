# Put your Firebase file here

Download **`google-services.json`** from Firebase Console and save it in **this folder** with this exact name:

```
google-services.json
```

## This folder path

```
Family-App-Locator/
  app/
    android/
      app/                    ← YOU ARE HERE
        google-services.json  ← add the downloaded file here
        build.gradle
        src/
```

## How to download from Firebase

1. Open https://console.firebase.google.com
2. Select your project (or create one)
3. Click the **gear icon** → **Project settings**
4. Under **Your apps**, add or select the **Android** app
5. Package name must be exactly: `com.familyhub.family_locator`
6. Click **Download google-services.json**
7. Move the downloaded file into **this folder**

## Check it worked

From the repo root, run:

```bash
./scripts/check-firebase-setup.sh --android-only
```

You should see: `✓ google-services.json found`

## Example file

See `google-services.json.example` in this folder for the expected format.
Your real file comes from Firebase — do not rename the example file.
