#!/usr/bin/env bash
# Ilova ikonkalari: assets/icon/icon.png -> Windows, macOS (Linux — build vaqtida).
set -euo pipefail
cd "$(dirname "$0")/.."

PYTHON="${PYTHON:-python3}"
"$PYTHON" tool/gen_app_icons.py
dart run flutter_launcher_icons
