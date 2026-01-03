#!/usr/bin/env bash
# Prepare a real Flutter app in apps/mobile using Flutter SDK and merge the Dart + native stubs we scaffolded.
# Safe to run multiple times; creates a timestamped backup of current files, generates a proper Flutter project,
# and restores our lib/, pubspec.yaml, iOS Swift stubs, and Android Kotlin stubs.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." &>/dev/null && pwd)"
APP_DIR="$ROOT_DIR/apps/mobile"

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: Flutter SDK not found in PATH. Install Flutter and ensure 'flutter' is on PATH, then re-run:"
  echo "  bash tmp/scripts/init_flutter_project.sh"
  exit 1
fi

echo "Initializing real Flutter project under $APP_DIR ..."
cd "$APP_DIR"

TS="$(date +%s)"
BK="$APP_DIR/.bootstrap_backup_$TS"
mkdir -p "$BK"

echo "Backup current app files to $BK ..."
# Backup key content that we authored
[ -d lib ] && mv lib "$BK/lib"
[ -f pubspec.yaml ] && mv pubspec.yaml "$BK/pubspec.yaml"
# iOS stubs
[ -d ios/Runner/Swift ] && mkdir -p "$BK/ios/Runner" && mv ios/Runner/Swift "$BK/ios/Runner/Swift"
[ -d ios/Runner/Resources ] && mkdir -p "$BK/ios/Runner" && mv ios/Runner/Resources "$BK/ios/Runner/Resources"
[ -f ios/Runner/Info.plist ] && mkdir -p "$BK/ios/Runner" && mv ios/Runner/Info.plist "$BK/ios/Runner/Info.plist"
[ -f ios/Runner/AppDelegate.swift ] && mkdir -p "$BK/ios/Runner" && mv ios/Runner/AppDelegate.swift "$BK/ios/Runner/AppDelegate.swift"
# Android stubs
[ -d android/app/src/main/kotlin/com/quranahifz ] && mkdir -p "$BK/android/app/src/main/kotlin/com" && mv android/app/src/main/kotlin/com/quranahifz "$BK/android/app/src/main/kotlin/com/quranahifz"
[ -f android/app/src/main/AndroidManifest.xml ] && mkdir -p "$BK/android/app/src/main" && mv android/app/src/main/AndroidManifest.xml "$BK/android/app/src/main/AndroidManifest.xml"

# Also back up analysis options if present
[ -f analysis_options.yaml ] && mv analysis_options.yaml "$BK/analysis_options.yaml"

echo "Running 'flutter create' (will generate proper iOS/Android projects and Flutter boilerplate) ..."
# Create proper Flutter app; --overwrite to ensure consistent structure, then we'll restore ours.
flutter create \
  --org com.quranahifz \
  --project-name quran_hifz_mobile \
  --platforms=ios,android \
  --ios-language swift \
  --android-language kotlin \
  --overwrite \
  .

echo "Merging our Dart and native files back into the generated project ..."
# Restore pubspec (use ours with local path dependencies)
if [ -f "$BK/pubspec.yaml" ]; then
  cp -f "$BK/pubspec.yaml" pubspec.yaml
fi

# Restore lib (our Clean Architecture structure)
if [ -d "$BK/lib" ]; then
  rm -rf lib
  cp -R "$BK/lib" ./lib
fi

# Restore analysis options if we had one
if [ -f "$BK/analysis_options.yaml" ]; then
  cp -f "$BK/analysis_options.yaml" analysis_options.yaml
fi

# Restore iOS stubs
if [ -d "$BK/ios/Runner/Swift" ]; then
  mkdir -p ios/Runner/Swift
  cp -R "$BK/ios/Runner/Swift/." ios/Runner/Swift/
fi
if [ -d "$BK/ios/Runner/Resources" ]; then
  mkdir -p ios/Runner/Resources
  cp -R "$BK/ios/Runner/Resources/." ios/Runner/Resources/
fi
if [ -f "$BK/ios/Runner/Info.plist" ]; then
  cp -f "$BK/ios/Runner/Info.plist" ios/Runner/Info.plist
fi
if [ -f "$BK/ios/Runner/AppDelegate.swift" ]; then
  cp -f "$BK/ios/Runner/AppDelegate.swift" ios/Runner/AppDelegate.swift
fi

# Restore Android stubs
if [ -d "$BK/android/app/src/main/kotlin/com/quranahifz" ]; then
  mkdir -p android/app/src/main/kotlin/com
  cp -R "$BK/android/app/src/main/kotlin/com/quranahifz" android/app/src/main/kotlin/com/
fi
if [ -f "$BK/android/app/src/main/AndroidManifest.xml" ]; then
  cp -f "$BK/android/app/src/main/AndroidManifest.xml" android/app/src/main/AndroidManifest.xml
fi

# Ensure package name consistent in manifest (com.quranahifz)
if [ -f "android/app/src/main/AndroidManifest.xml" ]; then
  # macOS/BSD sed compatibility
  sed -i '' 's/package="com.quranahifz.app"/package="com.quranahifz"/g' android/app/src/main/AndroidManifest.xml || true
fi

echo "Fetching dependencies ..."
flutter pub get

echo "Done."
echo "Next steps:"
echo "  iOS:   cd apps/mobile && flutter build ios    (or: open ios/Runner.xcworkspace in Xcode)"
echo "  Android: cd apps/mobile && flutter build apk"
echo "  Run:   cd apps/mobile && flutter run"
