#!/usr/bin/env bash
# GitHub Release: sarlavha "v 1.1.0", matni CHANGELOG.md dan, fayllar tushunarli nom bilan (Telegram Desktop kabi).
#
#   ./scripts/publish_release.sh check    — tag, pubspec.yaml va CHANGELOG.md mosligi
#   ./scripts/publish_release.sh          — dist/ dagi fayllar bilan Release yaratadi yoki to'ldiradi
#
# Env: GITHUB_REF_NAME (tag), GH_TOKEN, GH_REPO
set -euo pipefail
cd "$(dirname "$0")/.."

TAG="${GITHUB_REF_NAME:?tag berilmagan}"
FULL="$(sed -n 's/^version:[[:space:]]*\([^[:space:]#]*\).*/\1/p' pubspec.yaml | head -1)"
VERSION="${FULL%%+*}"

if [ "${TAG#v}" != "$FULL" ] && [ "${TAG#v}" != "$VERSION" ]; then
  echo "::error::Tag ($TAG) pubspec.yaml versiyasiga ($FULL) mos emas"
  exit 1
fi

NOTES="$(awk -v version="$VERSION" '/^## /{on=($2==version); next} on' CHANGELOG.md)"
if [ -z "${NOTES//[[:space:]]/}" ]; then
  echo "::error::CHANGELOG.md da \"## $VERSION\" bo'limi yo'q yoki bo'sh"
  exit 1
fi
if [ "${1:-}" = "check" ]; then
  echo "$TAG: $FULL"
  echo "$NOTES"
  exit 0
fi

label() {
  case "$1" in
    *-setup-*.exe) echo "Windows 64 bit: Installer" ;;
    *-windows-portable.zip) echo "Windows 64 bit: Portable" ;;
    *.dmg) echo "macOS 12+: Installer" ;;
    *-macos.zip) echo "macOS 12+: App (zip)" ;;
    *_amd64.deb) echo "Linux 64 bit: Debian, Ubuntu (deb)" ;;
    *-x86_64.AppImage) echo "Linux 64 bit: AppImage" ;;
    *) basename "$1" ;;
  esac
}

shopt -s nullglob
ASSETS=()
for file in dist/*; do ASSETS+=("$file#$(label "$file")"); done
if [ ${#ASSETS[@]} -eq 0 ]; then
  echo "::error::Hech bir platforma yig'ilmadi — Release yaratilmaydi"
  exit 1
fi

if gh release view "$TAG" >/dev/null 2>&1; then
  gh release upload "$TAG" "${ASSETS[@]}" --clobber
else
  PRERELEASE=()
  case "$VERSION" in *-*) PRERELEASE=(--prerelease) ;; esac
  gh release create "$TAG" "${ASSETS[@]}" --verify-tag --title "v $VERSION" --notes "$NOTES" ${PRERELEASE[@]+"${PRERELEASE[@]}"}
fi
