#!/usr/bin/env bash
# GitHub Release: sarlavha "v 1.1.0", matni CHANGELOG.md dan, fayllar tushunarli nom bilan (Telegram Desktop kabi).
#
#   ./scripts/publish_release.sh check    — shu versiyani chiqarish kerakmi: GITHUB_OUTPUT ga release=true|false
#   ./scripts/publish_release.sh          — dist/ dagi fayllar bilan Release va tag yaratadi
#
# Env: GH_TOKEN, GH_REPO, GITHUB_SHA
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  echo "::error::$1"
  exit 1
}

VERSION="$(sed -n 's/^version:[[:space:]]*\([^[:space:]#+]*\).*/\1/p' pubspec.yaml | head -1)"
TAG="v$VERSION"
NOTES="$(awk -v version="$VERSION" '/^## /{on=($2==version); next} on' CHANGELOG.md)"

if [ "${1:-}" = "check" ]; then
  [ -n "$VERSION" ] || fail "pubspec.yaml da version topilmadi"
  if gh release view "$TAG" >/dev/null 2>&1; then
    echo "$VERSION chiqqan — yangi release kerak emas"
    echo "release=false" >> "${GITHUB_OUTPUT:-/dev/null}"
    exit 0
  fi
  [ -n "${NOTES//[[:space:]]/}" ] || fail "CHANGELOG.md da \"## $VERSION\" bo'limi yo'q yoki bo'sh"
  echo "Yangi release: $VERSION"
  echo "$NOTES"
  echo "release=true" >> "${GITHUB_OUTPUT:-/dev/null}"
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
[ ${#ASSETS[@]} -gt 0 ] || fail "dist/ bo'sh — Release yaratilmaydi"

PRERELEASE=()
case "$VERSION" in *-*) PRERELEASE=(--prerelease) ;; esac
gh release create "$TAG" "${ASSETS[@]}" --target "$GITHUB_SHA" --title "v $VERSION" --notes "$NOTES" ${PRERELEASE[@]+"${PRERELEASE[@]}"}
