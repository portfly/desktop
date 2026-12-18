#!/usr/bin/env bash
# macOS: flutter build macos + create-dmg -> dist/Portfly-<versiya>.dmg (+ .zip — avtomatik yangilanish uchun)
#
#   ./scripts/build_macos.sh
#
# Talab: brew install create-dmg
# Ixtiyoriy env:
#   API_URL, APPCAST_URL       — ilovaga (--dart-define)
#   SPARKLE_PUBLIC_ED_KEY               — Sparkle EdDSA public key (Info.plist ga yoziladi)
#   Imzolash (Developer ID Application):
#     MACOS_CERTIFICATE_P12_BASE64      — .p12 sertifikat (base64); berilsa vaqtinchalik keychain'ga import qilinadi
#     MACOS_CERTIFICATE_PASSWORD        — .p12 paroli
#     MACOS_SIGN_IDENTITY               — masalan "Developer ID Application: Portfly (TEAMID)"
#   Notarizatsiya (imzolangan bo'lsa):
#     APPLE_ID, APPLE_TEAM_ID, APPLE_APP_PASSWORD   — yoki NOTARY_KEYCHAIN_PROFILE (notarytool store-credentials)
#   SKIP_ICONS=1
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"

command -v create-dmg >/dev/null || { echo "create-dmg topilmadi: brew install create-dmg" >&2; exit 1; }

generate_icons

log "flutter build macos"
flutter pub get
flutter build macos --release ${DART_DEFINES[@]+"${DART_DEFINES[@]}"}
APP="$ROOT/build/macos/Build/Products/Release/$APP_NAME.app"
[ -d "$APP" ] || { echo "Ilova topilmadi: $APP" >&2; exit 1; }

# --- Sparkle public key (avtomatik yangilanish imzosini tekshirish) -----------------------
if [ -n "${SPARKLE_PUBLIC_ED_KEY:-}" ]; then
  log "SUPublicEDKey"
  /usr/libexec/PlistBuddy -c "Delete :SUPublicEDKey" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :SUPublicEDKey string $SPARKLE_PUBLIC_ED_KEY" "$APP/Contents/Info.plist"
fi

# --- Terminal buyrug'i: Contents/Resources/bin/portfly (ilova imzosidan oldin alohida imzolanadi) ----
CLI="$APP/Contents/Resources/bin/$BINARY"
build_cli "$CLI"

# --- Sertifikat (CI): vaqtinchalik keychain ------------------------------------------------
KEYCHAIN=""
cleanup() { if [ -n "$KEYCHAIN" ]; then security delete-keychain "$KEYCHAIN" 2>/dev/null || true; fi; }
trap cleanup EXIT
if [ -n "${MACOS_CERTIFICATE_P12_BASE64:-}" ]; then
  log "Sertifikat import"
  KEYCHAIN="$ROOT/build/signing.keychain-db"
  KEYCHAIN_PASSWORD="$(uuidgen)"
  P12="$ROOT/build/signing.p12"
  echo "$MACOS_CERTIFICATE_P12_BASE64" | base64 --decode > "$P12"
  security create-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
  security set-keychain-settings -lut 21600 "$KEYCHAIN"
  security unlock-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN"
  security import "$P12" -P "${MACOS_CERTIFICATE_PASSWORD:-}" -A -t cert -f pkcs12 -k "$KEYCHAIN"
  security set-key-partition-list -S apple-tool:,apple: -k "$KEYCHAIN_PASSWORD" "$KEYCHAIN" >/dev/null
  security list-keychains -d user -s "$KEYCHAIN" $(security list-keychains -d user | tr -d '"')
  rm -f "$P12"
fi

SIGNED=0
if [ -n "${MACOS_SIGN_IDENTITY:-}" ]; then
  log "Imzolash: $MACOS_SIGN_IDENTITY"
  codesign --force --options runtime --timestamp --sign "$MACOS_SIGN_IDENTITY" "$CLI"
  # Hardened runtime — notarizatsiya talabi; ichki framework'lar (Flutter, Sparkle) ham imzolanadi
  codesign --force --deep --options runtime --timestamp \
    --entitlements macos/Runner/Release.entitlements \
    --sign "$MACOS_SIGN_IDENTITY" "$APP"
  codesign --verify --deep --strict "$APP"
  SIGNED=1
else
  echo "MACOS_SIGN_IDENTITY yo'q — imzolanmagan build (Gatekeeper ogohlantiradi)"
  codesign --force --sign - "$CLI"
fi

# --- DMG: Applications'ga sudrab tashlash oynasi -------------------------------------------
DMG="$DIST/Portfly-$VERSION.dmg"
STAGE="$ROOT/build/installers/macos"
rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
log "DMG"
VOLICON=()
[ -f "$APP/Contents/Resources/AppIcon.icns" ] && VOLICON=(--volicon "$APP/Contents/Resources/AppIcon.icns")
create-dmg \
  --volname "$APP_NAME" \
  ${VOLICON[@]+"${VOLICON[@]}"} \
  --window-pos 200 120 \
  --window-size 640 400 \
  --icon-size 128 \
  --icon "$APP_NAME.app" 170 190 \
  --hide-extension "$APP_NAME.app" \
  --app-drop-link 470 190 \
  --no-internet-enable \
  "$DMG" "$STAGE"

# Avtomatik yangilanish (Sparkle) uchun zip
ZIP="$DIST/Portfly-$VERSION-macos.zip"
rm -f "$ZIP"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$ZIP"

if [ "$SIGNED" = "1" ]; then
  codesign --force --timestamp --sign "$MACOS_SIGN_IDENTITY" "$DMG"

  # --- Notarizatsiya ----------------------------------------------------------------------
  NOTARY=()
  if [ -n "${NOTARY_KEYCHAIN_PROFILE:-}" ]; then
    NOTARY=(--keychain-profile "$NOTARY_KEYCHAIN_PROFILE")
  elif [ -n "${APPLE_ID:-}" ] && [ -n "${APPLE_TEAM_ID:-}" ] && [ -n "${APPLE_APP_PASSWORD:-}" ]; then
    NOTARY=(--apple-id "$APPLE_ID" --team-id "$APPLE_TEAM_ID" --password "$APPLE_APP_PASSWORD")
  fi
  if [ ${#NOTARY[@]} -gt 0 ]; then
    log "Notarizatsiya"
    xcrun notarytool submit "$DMG" ${NOTARY[@]+"${NOTARY[@]}"} --wait
    xcrun stapler staple "$DMG"
    # Zip ichidagi ilova ham notarizatsiyadan o'tgan bo'lsin (Sparkle yangilanishi)
    xcrun stapler staple "$APP"
    rm -f "$ZIP"
    ditto -c -k --sequesterRsrc --keepParent "$APP" "$ZIP"
  else
    echo "Notarizatsiya ma'lumotlari yo'q — o'tkazib yuborildi"
  fi
fi

log "Tayyor:"
ls -lh "$DIST"
