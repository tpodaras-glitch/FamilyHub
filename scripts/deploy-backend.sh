#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/firebase"

echo "==> Installing function dependencies..."
(cd functions && npm install)

echo "==> Building Cloud Functions..."
(cd functions && npm run build)

echo "==> Deploying Firestore rules, indexes, and functions..."
firebase deploy --only firestore:rules,firestore:indexes,functions

echo ""
echo "Deploy complete. Verify functions in Firebase Console:"
echo "  - onMemberLocationUpdate"
echo "  - onAlertCreatedPush"
echo "  - cleanupOldLocationHistory"
