#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/app"

if [[ ! -f android/app/google-services.json ]]; then
  echo "ERROR: Missing android/app/google-services.json"
  echo "Download from Firebase Console and place it there first."
  echo "See docs/DEPLOY.md Part 1.3"
  exit 1
fi

echo "==> Getting dependencies..."
flutter pub get

echo "==> Building release APK..."
flutter build apk --release

APK="build/app/outputs/flutter-apk/app-release.apk"
echo ""
echo "APK ready: app/$APK"
echo ""
echo "Share this file with family phones and install it."
echo "Also add your debug/release SHA-1 to Firebase for Google Sign-In."
