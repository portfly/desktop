# Build skriptlari uchun umumiy (macOS, Linux). `source` qilinadi.
# Versiya yagona manbadan — pubspec.yaml: "version: 1.2.3+45" -> VERSION=1.2.3, BUILD_NUMBER=45

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

APP_NAME="Portfly"
APP_ID="me.portfly.app"
BINARY="portfly"
DIST="$ROOT/dist"

FULL_VERSION="$(sed -n 's/^version:[[:space:]]*\([^[:space:]#]*\).*/\1/p' pubspec.yaml | head -1)"
VERSION="${FULL_VERSION%%+*}"
BUILD_NUMBER="${FULL_VERSION#*+}"
[ "$BUILD_NUMBER" = "$FULL_VERSION" ] && BUILD_NUMBER=0
if [ -z "$VERSION" ]; then
  echo "pubspec.yaml da version topilmadi" >&2
  exit 1
fi

# Muhit sozlamalari ilovaga --dart-define orqali (bo'sh bo'lsa — standart qiymat).
# Bo'sh massiv: ${DART_DEFINES[@]+"${DART_DEFINES[@]}"} (macOS bash 3.2 + set -u)
DART_DEFINES=()
for key in API_URL APPCAST_URL; do
  if [ -n "${!key:-}" ]; then DART_DEFINES+=("--dart-define=$key=${!key}"); fi
done

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

# Ikonkalar: SKIP_ICONS=1 bo'lmasa — yagona manbadan qayta yaratiladi
generate_icons() {
  if [ "${SKIP_ICONS:-0}" = "1" ]; then return; fi
  log "Ikonkalar (assets/icon/icon.png)"
  "${PYTHON:-python3}" tool/gen_app_icons.py
  if [ "${1:-}" != "--no-launcher" ]; then dart run flutter_launcher_icons; fi
}

# Terminal buyrug'i (cli/): alohida konsol dasturi, ilova bilan birga o'rnatiladi
build_cli() {
  log "portfly CLI"
  local defines=("-DAPP_VERSION=$VERSION")
  if [ -n "${API_URL:-}" ]; then defines+=("-DAPI_URL=$API_URL"); fi
  mkdir -p "$(dirname "$1")"
  (cd "$ROOT/cli" && dart pub get && dart compile exe bin/portfly.dart -o "$1" "${defines[@]}")
}

mkdir -p "$DIST"
log "$APP_NAME $VERSION (build $BUILD_NUMBER)"
