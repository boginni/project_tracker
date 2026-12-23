#!/usr/bin/env bash
# Builds a Flutter macOS app and copies it to ~/Applications (no sudo).
#
#   install_macos_app.sh <project>               build and install (or update)
#   install_macos_app.sh <project> --no-build    reuse the existing release build
#   install_macos_app.sh <project> --uninstall   remove it
#
# The build reads the project's .env (--dart-define-from-file) when it has one.
# An app opened from Finder starts in /, so folders in .env should be absolute
# or start with ~/.
set -euo pipefail

ROOT="$(cd "${1:?usage: install_macos_app.sh <project> [--no-build|--uninstall]}" && pwd)"
MODE="${2:-}"
APPLICATIONS="$HOME/Applications"
PRODUCTS="$ROOT/build/macos/Build/Products/Release"

find_app() {
  find "$PRODUCTS" -maxdepth 1 -name '*.app' -print -quit 2>/dev/null || true
}

if [[ "$MODE" == "--uninstall" ]]; then
  APP="$(find_app)"
  [[ -n "$APP" ]] || { echo "No release build to tell the app's name." >&2; exit 1; }
  rm -rf "$APPLICATIONS/$(basename "$APP")"
  echo "Removed $(basename "$APP") from $APPLICATIONS."
  exit 0
fi

if [[ "$MODE" != "--no-build" ]]; then
  DEFINES=()
  [[ -f "$ROOT/.env" ]] && DEFINES=(--dart-define-from-file=.env)
  (cd "$ROOT" && flutter build macos --release ${DEFINES[@]+"${DEFINES[@]}"})
fi

APP="$(find_app)"
[[ -n "$APP" ]] || { echo "No .app in $PRODUCTS." >&2; exit 1; }

mkdir -p "$APPLICATIONS"
rm -rf "$APPLICATIONS/$(basename "$APP")"
ditto "$APP" "$APPLICATIONS/$(basename "$APP")"
echo "Installed $APPLICATIONS/$(basename "$APP")."
