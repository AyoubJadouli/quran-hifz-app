#!/usr/bin/env bash
set -euo pipefail

# Quran Hifz App - iOS Simulator runtime/device setup + run
# Usage:
#   scripts/setup_ios_simulator.sh [DEVICE_NAME]
# Example:
#   scripts/setup_ios_simulator.sh "iPhone 15"
#
# Steps:
#  - Ensure Xcode CLT points to full Xcode
#  - Ensure at least one iOS Simulator runtime is installed
#  - Create requested simulator device if missing
#  - Boot device and run the Flutter app

DEVICE_NAME="${1:-iPhone 15}"

log() { printf "==> %s\n" "$*"; }
warn() { printf "WARNING: %s\n" "$*" >&2; }
err() { printf "ERROR: %s\n" "$*" >&2; }

# 0) Pre-flight
if [[ ! -d "/Applications/Xcode.app" ]]; then
  err "Xcode not found at /Applications/Xcode.app"
  echo "Install Xcode from the App Store, then re-run this script."
  exit 2
fi

# 1) Ensure xcode-select points to the full Xcode (not CLT)
CURRENT_DEVELOPER_DIR="$(xcode-select -p 2>/dev/null || true)"
if [[ "$CURRENT_DEVELOPER_DIR" != "/Applications/Xcode.app/Contents/Developer" ]]; then
  log "Selecting Xcode developer dir (requires sudo)"
  sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
fi

# 2) Ensure iOS platform runtime is installed
have_ios_runtime() {
  xcrun simctl list runtimes 2>/dev/null | grep -q "com.apple.CoreSimulator.SimRuntime.iOS"
}
if ! have_ios_runtime; then
  log "No iOS simulator runtime found; downloading iOS platform (requires sudo)"
  # On modern Xcode, this downloads the iOS platform and associated runtimes
  sudo xcodebuild -downloadPlatform iOS || {
    warn "xcodebuild -downloadPlatform iOS failed or not supported. Open Xcode > Settings > Platforms and install an iOS runtime, then re-run."
    exit 3
  }
fi

# 3) Determine a runtime identifier (pick the first available iOS runtime that is available)
RUNTIME_ID="$(xcrun simctl list runtimes -j \
  | /usr/bin/python3 -c 'import sys,json; d=json.load(sys.stdin); ios=[r for r in d.get("runtimes",[]) if "iOS" in r.get("name","") and r.get("isAvailable",False)]; print(ios[0]["identifier"] if ios else "")' 2>/dev/null || true)"

if [[ -z "${RUNTIME_ID:-}" ]]; then
  err "Could not determine an available iOS runtime identifier. Install an iOS simulator runtime in Xcode, then re-run."
  exit 4
fi
log "Using iOS runtime: $RUNTIME_ID"

# 4) Resolve a device type that matches the requested device name
# Try exact type by name; fallback to iPhone 15 if present; else pick the first iPhone device type.
DEVICETYPE_ID="$(
  xcrun simctl list devicetypes 2>/dev/null \
    | awk -v name="$DEVICE_NAME" -F '[()]' '
      tolower($0) ~ tolower(name) {print $2; exit}
    '
)"
if [[ -z "${DEVICETYPE_ID:-}" ]]; then
  # Try iPhone 15
  DEVICETYPE_ID="$(xcrun simctl list devicetypes 2>/dev/null | awk -F '[()]' '/iPhone 15/ {print $2; exit}')"
fi
if [[ -z "${DEVICETYPE_ID:-}" ]]; then
  # Pick first iPhone device type
  DEVICETYPE_ID="$(xcrun simctl list devicetypes 2>/dev/null | awk -F '[()]' '/iPhone/ {print $2; exit}')"
fi
if [[ -z "${DEVICETYPE_ID:-}" ]]; then
  err "Could not find any iPhone simulator device types. Verify Xcode installation."
  exit 5
fi
log "Using device type: $DEVICETYPE_ID"

# 5) Check if a device with DEVICE_NAME already exists for that runtime
DEVICE_EXISTS="$(xcrun simctl list devices -j 2>/dev/null \
  | /usr/bin/python3 -c "import sys,json; d=json.load(sys.stdin); import re; print(any(dev.get('name')=='$DEVICE_NAME' and dev.get('isAvailable',False) for runt in d.get('devices',{}).values() for dev in runt))")"
if [[ "$DEVICE_EXISTS" != "True" ]]; then
  log "Creating simulator device \"$DEVICE_NAME\""
  xcrun simctl create "$DEVICE_NAME" "$DEVICETYPE_ID" "$RUNTIME_ID" >/dev/null
else
  log "Simulator device \"$DEVICE_NAME\" already exists."
fi

# 6) Boot simulator and open the Simulator app
log "Opening Simulator app"
open -a Simulator || true

log "Booting \"$DEVICE_NAME\" (if needed)"
xcrun simctl boot "$DEVICE_NAME" 2>/dev/null || true

# 7) Hand off to Flutter runner script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/run_ios_sim.sh" "$DEVICE_NAME"
