#!/usr/bin/env bash
# Checks that Firebase is configured before building/running the app.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ERRORS=0
WARNINGS=0

ok()   { echo "  ✓ $1"; }
fail() { echo "  ✗ $1"; ERRORS=$((ERRORS + 1)); }
warn() { echo "  ! $1"; WARNINGS=$((WARNINGS + 1)); }

echo "FamilyHub Firebase setup check"
echo "=============================="
echo ""

# Android google-services.json
echo "Android"
if [[ -f "$ROOT/app/android/app/google-services.json" ]]; then
  ok "google-services.json found"
else
  fail "Missing app/android/app/google-services.json"
  echo "      → Firebase Console → Project settings → Android app → Download"
fi

# iOS GoogleService-Info.plist
echo ""
echo "iOS"
if [[ -f "$ROOT/app/ios/Runner/GoogleService-Info.plist" ]]; then
  ok "GoogleService-Info.plist found"
else
  warn "Missing app/ios/Runner/GoogleService-Info.plist (skip if Android-only)"
fi

# firebase_options.dart placeholders
echo ""
echo "FlutterFire"
OPTIONS="$ROOT/app/lib/firebase_options.dart"
if grep -q "YOUR_PROJECT_ID" "$OPTIONS" 2>/dev/null; then
  fail "firebase_options.dart still has placeholder values"
  echo "      → Run: cd app && flutterfire configure"
else
  ok "firebase_options.dart configured"
fi

# Firebase CLI project link
echo ""
echo "Firebase CLI"
if [[ -f "$ROOT/firebase/.firebaserc" ]]; then
  PROJECT=$(grep -o '"default"[[:space:]]*:[[:space:]]*"[^"]*"' "$ROOT/firebase/.firebaserc" | grep -o '"[^"]*"$' | tr -d '"')
  if [[ "$PROJECT" == "YOUR_FIREBASE_PROJECT_ID" ]] || [[ -z "$PROJECT" ]]; then
    fail ".firebaserc has placeholder project ID"
    echo "      → Copy firebase/.firebaserc.example to firebase/.firebaserc and edit"
  else
    ok "Project linked: $PROJECT"
  fi
else
  warn "firebase/.firebaserc not found"
  echo "      → Run: cd firebase && cp .firebaserc.example .firebaserc && edit project ID"
fi

# Google Maps key
echo ""
echo "Google Maps"
MANIFEST="$ROOT/app/android/app/src/main/AndroidManifest.xml"
if grep -q "YOUR_GOOGLE_MAPS_API_KEY" "$MANIFEST" 2>/dev/null; then
  warn "Android Maps API key not set in AndroidManifest.xml"
else
  ok "Android Maps API key set"
fi

PLIST="$ROOT/app/ios/Runner/Info.plist"
if grep -q "YOUR_GOOGLE_MAPS_API_KEY" "$PLIST" 2>/dev/null; then
  warn "iOS Maps API key not set in Info.plist"
else
  ok "iOS Maps API key set"
fi

# Cloud Functions built
echo ""
echo "Cloud Functions"
if [[ -f "$ROOT/firebase/functions/lib/index.js" ]]; then
  ok "Functions compiled (lib/index.js exists)"
else
  warn "Functions not built yet"
  echo "      → Run: cd firebase/functions && npm install && npm run build"
fi

# Summary
echo ""
echo "=============================="
if [[ $ERRORS -gt 0 ]]; then
  echo "Result: $ERRORS error(s), $WARNINGS warning(s) — fix errors before running"
  echo ""
  echo "Full guide: docs/FIREBASE.md"
  exit 1
elif [[ $WARNINGS -gt 0 ]]; then
  echo "Result: OK with $WARNINGS warning(s)"
  echo ""
  echo "Full guide: docs/FIREBASE.md"
  exit 0
else
  echo "Result: All checks passed — ready to deploy and run"
  exit 0
fi
