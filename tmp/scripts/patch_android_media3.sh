#!/usr/bin/env bash
# Patch Android app Gradle to include Media3 ExoPlayer dependency for PlaybackController
set -euo pipefail

APP_DIR="apps/mobile/android/app"
GRADLE_GROOVY="$APP_DIR/build.gradle"
GRADLE_KTS="$APP_DIR/build.gradle.kts"
EXO_VER="1.4.1"
DEP_COORD_GROOVY="implementation \"androidx.media3:media3-exoplayer:${EXO_VER}\""
DEP_COORD_KTS="implementation(\"androidx.media3:media3-exoplayer:${EXO_VER}\")"

if [ -f "$GRADLE_GROOVY" ]; then
  echo "Detected Groovy Gradle at $GRADLE_GROOVY"
  if grep -q 'media3-exoplayer' "$GRADLE_GROOVY"; then
    echo "Media3 ExoPlayer dependency already present (Groovy)."
  else
    echo "Injecting Media3 ExoPlayer dependency into $GRADLE_GROOVY ..."
    # Insert right after the first occurrence of 'dependencies {'
    awk -v dep="$DEP_COORD_GROOVY" '
      BEGIN { injected=0 }
      { print $0 }
      /dependencies[[:space:]]*\{/ && injected==0 {
        print "    " dep
        injected=1
      }
    ' "$GRADLE_GROOVY" > "$GRADLE_GROOVY.tmp"
    mv "$GRADLE_GROOVY.tmp" "$GRADLE_GROOVY"
  fi
  echo "Done (Groovy)."
  exit 0
fi

if [ -f "$GRADLE_KTS" ]; then
  echo "Detected Kotlin Gradle at $GRADLE_KTS"
  if grep -q 'media3-exoplayer' "$GRADLE_KTS"; then
    echo "Media3 ExoPlayer dependency already present (KTS)."
  else
    echo "Injecting Media3 ExoPlayer dependency into $GRADLE_KTS ..."
    # Insert right after the first occurrence of 'dependencies {'
    awk -v dep="$DEP_COORD_KTS" '
      BEGIN { injected=0 }
      { print $0 }
      /dependencies[[:space:]]*\{/ && injected==0 {
        print "    " dep
        injected=1
      }
    ' "$GRADLE_KTS" > "$GRADLE_KTS.tmp"
    mv "$GRADLE_KTS.tmp" "$GRADLE_KTS"
  fi
  echo "Done (KTS)."
  exit 0
fi

echo "No Gradle app file found yet. Run: bash tmp/scripts/init_flutter_project.sh, then re-run this script."
