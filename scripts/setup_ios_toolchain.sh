#!/usr/bin/env bash
set -euo pipefail

# Quran Hifz App - iOS toolchain setup
# This script configures Xcode CLI path, runs Xcode first-launch tasks,
# installs CocoaPods, and verifies Simulator tooling (simctl).
#
# Usage:
#   scripts/setup_ios_toolchain.sh
#
# Notes:
# - Requires: Xcode installed at /Applications/Xcode.app
# - Will prompt for sudo for xcode-select / xcodebuild initialization.

log() { printf "==> %s\n" "$*"; }
warn() { printf "WARNING: %s\n" "$*" >&2; }
err() { printf "ERROR: %s\n" "$*" >&2; }

# 1) Ensure Xcode is installed
if [[ ! -d "/Applications/Xcode.app" ]]; then
  err "Xcode not found at /Applications/Xcode.app"
  echo "Please install Xcode from the App Store or:"
  echo "  https://developer.apple.com/xcode/"
  exit 2
fi

# 2) Point xcode-select to full Xcode (not CLT)
log "Selecting Xcode developer dir"
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer

# 3) Run first launch steps to agree licenses, etc.
log "Running Xcode first-launch tasks"
sudo xcodebuild -runFirstLaunch || true

# 4) Verify simctl exists (part of Xcode)
if ! command -v xcrun >/dev/null 2>&1; then
  err "xcrun not found in PATH after switching to Xcode. Something is off with your Xcode install."
  exit 3
fi

if ! xcrun simctl help >/dev/null 2>&1; then
  warn "simctl not responding; ensure Xcode was opened once and Command Line Tools are configured in Xcode Preferences."
fi

# 5) Install CocoaPods if missing
if ! command -v pod >/dev/null 2>&1; then
  log "Installing CocoaPods via Homebrew"
  if ! command -v brew >/dev/null 2>&1; then
    err "Homebrew not found. Install from https://brew.sh then re-run this script."
    exit 4
  fi
  brew update
  brew install cocoapods
else
  log "CocoaPods already installed ($(pod --version))."
fi

# 6) CocoaPods repo update (non-fatal)
log "Updating CocoaPods specs repo (non-fatal)"
pod setup || true
pod repo update || true

# 7) Show available simulators for convenience
log "Listing available iOS simulators:"
xcrun simctl list devices | sed -n '/== Devices ==/,$p' || true

log "iOS toolchain setup completed."
echo "Next steps:"
echo "  - If you haven't launched Xcode yet, open it once to finish any GUI prompts."
echo "  - You can now run: scripts/run_ios_sim.sh \"iPhone 15\""
