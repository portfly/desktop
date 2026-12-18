#!/usr/bin/env bash
# Linux: .deb (/opt/portfly, /usr/bin/portfly — terminal buyrug'i, .desktop, ikonka) va AppImage -> dist/
#
#   ./scripts/build_linux.sh
#
# Ixtiyoriy env: API_URL, APPCAST_URL (ilovaga), SKIP_ICONS=1, SKIP_APPIMAGE=1,
#   APPIMAGETOOL=<yo'l> (bo'lmasa yuklab olinadi), DEB_MAINTAINER="Ism <email>"
set -euo pipefail
umask 022
source "$(dirname "$0")/lib/common.sh"

DEB_ARCH="$(dpkg --print-architecture 2>/dev/null || echo amd64)"
case "$DEB_ARCH" in
  amd64) FLUTTER_ARCH=x64; APPIMAGE_ARCH=x86_64 ;;
  arm64) FLUTTER_ARCH=arm64; APPIMAGE_ARCH=aarch64 ;;
  *) echo "Qo'llanmaydigan arxitektura: $DEB_ARCH" >&2; exit 1 ;;
esac
DEB_MAINTAINER="${DEB_MAINTAINER:-Portfly <dev@portfly.me>}"

generate_icons --no-launcher
ICONS="$ROOT/build/app_icons/linux"

log "flutter build linux"
flutter pub get
flutter build linux --release ${DART_DEFINES[@]+"${DART_DEFINES[@]}"}
BUNDLE="$ROOT/build/linux/$FLUTTER_ARCH/release/bundle"
[ -x "$BUNDLE/$BINARY" ] || { echo "Bundle topilmadi: $BUNDLE" >&2; exit 1; }
build_cli "$BUNDLE/bin/$BINARY"

STAGE="$ROOT/build/installers/linux"
rm -rf "$STAGE"
mkdir -p "$STAGE"

# --- .deb ------------------------------------------------------------------------------
DEB_VERSION="$VERSION-$BUILD_NUMBER"
PKG="$STAGE/deb"
log ".deb $DEB_VERSION ($DEB_ARCH)"
mkdir -p "$PKG/DEBIAN" "$PKG/opt/$BINARY" "$PKG/usr/bin" "$PKG/usr/share/applications"
cp -a "$BUNDLE/." "$PKG/opt/$BINARY/"
ln -s "/opt/$BINARY/bin/$BINARY" "$PKG/usr/bin/$BINARY"
install -m 0644 installers/linux/$APP_ID.desktop "$PKG/usr/share/applications/$APP_ID.desktop"
mkdir -p "$PKG/usr/share/metainfo"
sed -e "s|@VERSION@|$VERSION|" -e "s|@DATE@|$(date -u +%Y-%m-%d)|" installers/linux/$APP_ID.metainfo.xml.in > "$PKG/usr/share/metainfo/$APP_ID.metainfo.xml"
for png in "$ICONS"/*.png; do
  size="$(basename "$png" .png)"
  mkdir -p "$PKG/usr/share/icons/hicolor/$size/apps"
  cp "$png" "$PKG/usr/share/icons/hicolor/$size/apps/$APP_ID.png"
done
mkdir -p "$PKG/usr/share/icons/hicolor/symbolic/apps"
cp assets/tray/tray-symbolic.svg "$PKG/usr/share/icons/hicolor/symbolic/apps/$APP_ID-symbolic.svg"
cp assets/tray/tray-unread-symbolic.svg "$PKG/usr/share/icons/hicolor/symbolic/apps/$APP_ID-unread-symbolic.svg"
mkdir -p "$PKG/usr/share/bash-completion/completions" "$PKG/usr/share/zsh/vendor-completions" "$PKG/usr/share/fish/vendor_completions.d"
"$BUNDLE/bin/$BINARY" completion bash > "$PKG/usr/share/bash-completion/completions/$BINARY"
"$BUNDLE/bin/$BINARY" completion zsh > "$PKG/usr/share/zsh/vendor-completions/_$BINARY"
"$BUNDLE/bin/$BINARY" completion fish > "$PKG/usr/share/fish/vendor_completions.d/$BINARY.fish"
# Debian me'yori: papkalar 755, fayllar 644 (bajariladiganlar 755)
chmod -R u=rwX,go=rX "$PKG"
INSTALLED_SIZE="$(du -sk --exclude=DEBIAN "$PKG" | cut -f1)"
sed -e "s|@VERSION@|$DEB_VERSION|" -e "s|@ARCH@|$DEB_ARCH|" -e "s|@INSTALLED_SIZE@|$INSTALLED_SIZE|" -e "s|@MAINTAINER@|$DEB_MAINTAINER|" \
  installers/linux/deb/control.in > "$PKG/DEBIAN/control"
install -m 0755 installers/linux/deb/postinst "$PKG/DEBIAN/postinst"
install -m 0755 installers/linux/deb/postrm "$PKG/DEBIAN/postrm"
DEB_FILE="$DIST/portfly_${DEB_VERSION}_${DEB_ARCH}.deb"
dpkg-deb --root-owner-group --build "$PKG" "$DEB_FILE"

# --- AppImage --------------------------------------------------------------------------
if [ "${SKIP_APPIMAGE:-0}" != "1" ]; then
  log "AppImage ($APPIMAGE_ARCH)"
  APPDIR="$STAGE/AppDir"
  mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications"
  cp -a "$BUNDLE/." "$APPDIR/usr/bin/"
  install -m 0755 installers/linux/appimage/AppRun "$APPDIR/AppRun"
  install -m 0644 installers/linux/$APP_ID.desktop "$APPDIR/$APP_ID.desktop"
  install -m 0644 installers/linux/$APP_ID.desktop "$APPDIR/usr/share/applications/$APP_ID.desktop"
  cp "$ICONS/256x256.png" "$APPDIR/$APP_ID.png"
  cp "$ICONS/256x256.png" "$APPDIR/.DirIcon"
  for png in "$ICONS"/*.png; do
    size="$(basename "$png" .png)"
    mkdir -p "$APPDIR/usr/share/icons/hicolor/$size/apps"
    cp "$png" "$APPDIR/usr/share/icons/hicolor/$size/apps/$APP_ID.png"
  done

  chmod -R u=rwX,go=rX "$APPDIR"
  TOOL="${APPIMAGETOOL:-$ROOT/build/tools/appimagetool-$APPIMAGE_ARCH.AppImage}"
  if [ ! -x "$TOOL" ]; then
    mkdir -p "$(dirname "$TOOL")"
    curl -fsSL -o "$TOOL" "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-$APPIMAGE_ARCH.AppImage"
    chmod +x "$TOOL"
  fi
  # FUSE bo'lmagan muhit (CI, konteyner) uchun — vosita o'zini ochib ishlaydi
  ARCH="$APPIMAGE_ARCH" APPIMAGE_EXTRACT_AND_RUN=1 "$TOOL" --no-appstream "$APPDIR" "$DIST/Portfly-$VERSION-$APPIMAGE_ARCH.AppImage"
fi

log "Tayyor:"
ls -lh "$DIST"
