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
PATCH_DIR="$APP/Patches"
mkdir -p "$PATCH_DIR"

# Copiar patches da pasta source para o bundle
SOURCE_PATCHES="$ROOT/ThreeOneOSFive/Patches"
if [ -d "$SOURCE_PATCHES" ]; then
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "📦 COPIANDO PATCHES PARA O BUNDLE"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "De: $SOURCE_PATCHES"
  echo "Para: $PATCH_DIR"
  echo ""
  
  patch_count=0
  for package in "$SOURCE_PATCHES"/*.3105; do
    [ -e "$package" ] || continue
    cp -v "$package" "$PATCH_DIR/"
    patch_count=$((patch_count + 1))
    echo "  ✓ $(basename "$package")"
  done
  
  echo ""
  echo "✅ Total: $patch_count patches copiados"
  echo ""
  echo "📂 Verificando conteúdo final de Patches/:"
  ls -lh "$PATCH_DIR"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
else
  echo "❌ ERRO: Pasta de patches não encontrada em $SOURCE_PATCHES"
  exit 1
fi

# Mover qualquer patch que já esteja no root do app
for package in "$APP"/*.3105; do
  [ -e "$package" ] || continue
  mv "$package" "$PATCH_DIR/"
done

/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable Cryptroic" "$APP/Info.plist" || true
/usr/libexec/PlistBuddy -c "Set :CFBundlePackageType APPL" "$APP/Info.plist" || true
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName PurpouCheats" "$APP/Info.plist" || true
/usr/libexec/PlistBuddy -c "Set :CFBundleName PurpouCheats" "$APP/Info.plist" || true
mkdir -p "$BUILD_DIR/Payload"
cp -R "$APP" "$BUILD_DIR/Payload/"
(
  cd "$BUILD_DIR"
  /usr/bin/zip -qry "$IPA" Payload
  rm -rf Payload
)
echo "$IPA"
