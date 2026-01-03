#!/usr/bin/env bash
set -euo pipefail

# Quran Hifz App - iOS Simulator build & run helper
# Usage:
#   scripts/run_ios_sim.sh [SIMULATOR_DEVICE_NAME]
# Example:
#   scripts/run_ios_sim.sh "iPhone 15"
#
# If no device name is provided, defaults to "iPhone 15".

DEVICE_NAME="${1:-iPhone 15}"

# Resolve Flutter binary (PATH or default SDK location)
if command -v flutter >/dev/null 2>&1; then
  FLUTTER_BIN="$(command -v flutter)"
elif [ -x "$HOME/SDKs/flutter/bin/flutter" ]; then
  FLUTTER_BIN="$HOME/SDKs/flutter/bin/flutter"
else
  echo "ERROR: flutter not found in PATH and not at \$HOME/SDKs/flutter/bin/flutter"
  echo "Please ensure Flutter is installed and on PATH."
  exit 1
fi

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$PROJECT_ROOT/apps/mobile"

echo "==> Flutter at: $FLUTTER_BIN"
echo "==> Project root: $PROJECT_ROOT"
echo "==> App dir: $APP_DIR"
echo "==> Target simulator device: $DEVICE_NAME"

pushd "$APP_DIR" >/dev/null

echo "==> Flutter version"
"$FLUTTER_BIN" --version

echo "==> Flutter doctor (sanity)"
"$FLUTTER_BIN" doctor -v || true

echo "==> Flutter pub get"
"$FLUTTER_BIN" pub get

# Open Simulator app (non-fatal if already open)
echo "==> Opening iOS Simulator app"
open -a Simulator || true

# Boot the requested simulator device (ignore failure if already booted)
echo "==> Booting simulator device: $DEVICE_NAME (if needed)"
if xcrun simctl list devices | grep -q "$DEVICE_NAME"; then
  xcrun simctl boot "$DEVICE_NAME" 2>/dev/null || true
else
  echo "WARNING: Simulator device \"$DEVICE_NAME\" not found in list."
  echo "Available devices:"
  xcrun simctl list devices
  echo "Continuing; Flutter may pick a default simulator."
fi

# Optional CocoaPods step (Flutter usually triggers this as needed)
if command -v pod >/dev/null 2>&1; then
  echo "==> Ensuring CocoaPods setup (non-fatal)"
  (cd ios && pod install --repo-update) || true
else
  echo "NOTE: CocoaPods not found; Flutter will try to manage Pods during build."
fi

# Ensure a clean build for simulator target
echo "==> Flutter run on iOS Simulator"
# Using -d to target specific simulator; if it fails, fallback to generic iOS
if ! "$FLUTTER_BIN" run -d "$DEVICE_NAME" -t lib/main.dart; then
  echo "==> Fallback: running on default iOS simulator device"
  "$FLUTTER_BIN" run -d ios -t lib/main.dart
fi

popd >/dev/null

echo "==> Done. App should be running in the iOS Simulator."
