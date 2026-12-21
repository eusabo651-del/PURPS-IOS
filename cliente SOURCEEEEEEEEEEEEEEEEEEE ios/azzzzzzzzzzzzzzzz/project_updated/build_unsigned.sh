#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT/build"
ARCHIVE="$BUILD_DIR/PurpouCheats.xcarchive"
IPA="$BUILD_DIR/PurpouCheats.ipa"

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
command -v xcodebuild >/dev/null || { echo 'xcodebuild is required on macOS' >&2; exit 127; }

xcodebuild \
  -project "$ROOT/ThreeOneOSFive.xcodeproj" \
  -scheme Cryptroic \
  -configuration Release \
  -sdk iphoneos \
  -archivePath "$ARCHIVE" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY='' \
  archive

APP="$ARCHIVE/Products/Applications/Cryptroic.app"
test -d "$APP"

python3 - "$APP/Info.plist" <<'PY'
import os
import plistlib
import sys

plist_path = sys.argv[1]
with open(plist_path, "rb") as source:
    info = plistlib.load(source)
info["CFBundleDisplayName"] = "Purpou cheats"
info["CFBundleName"] = "Purpou cheats"
info["PURPOUProjectCredential"] = os.environ.get("PURPOU_PROJECT_CREDENTIAL", "").strip()
with open(plist_path, "wb") as destination:
    plistlib.dump(info, destination)
PY

if [[ -z "${PURPOU_PROJECT_CREDENTIAL:-}" ]]; then
  echo 'PURPOU_PROJECT_CREDENTIAL is not configured; the app will show the pending-configuration message.'
fi

PATCH_DIR="$APP/Patches"
mkdir -p "$PATCH_DIR"
for package in "$APP"/*.3105; do
  [ -e "$package" ] || continue
  mv "$package" "$PATCH_DIR/"
done

mkdir -p "$BUILD_DIR/Payload"
cp -R "$APP" "$BUILD_DIR/Payload/"
(
  cd "$BUILD_DIR"
  /usr/bin/zip -qry "$IPA" Payload
  rm -rf Payload
)
echo "$IPA"
