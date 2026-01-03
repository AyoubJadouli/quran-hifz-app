#!/usr/bin/env bash
set -euo pipefail

echo "Adding platform entrypoints and fixing Android package name..."

# Android MainActivity.kt with plugin registration
mkdir -p apps/mobile/android/app/src/main/kotlin/com/quranahifz
cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/MainActivity.kt <<'EOF'
package com.quranahifz

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    // Register our in-app plugin so MethodChannel works
    flutterEngine.plugins.add(AudioEnginePlugin())
  }
}
EOF

# iOS AppDelegate.swift with plugin registration
mkdir -p apps/mobile/ios/Runner
cat > apps/mobile/ios/Runner/AppDelegate.swift <<'EOF'
import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let controller = window?.rootViewController as? FlutterViewController {
      // Register our in-app audio plugin
      let registrar = controller.registrar(forPlugin: "AudioEnginePlugin")
      AudioEnginePlugin.register(with: registrar)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
EOF

# Fix Android package name in manifest to match MainActivity package
if [ -f "apps/mobile/android/app/src/main/AndroidManifest.xml" ]; then
  sed -i '' 's/package="com.quranahifz.app"/package="com.quranahifz"/g' apps/mobile/android/app/src/main/AndroidManifest.xml || true
fi

echo "Done:"
echo " - apps/mobile/android/app/src/main/kotlin/com/quranahifz/MainActivity.kt"
echo " - apps/mobile/ios/Runner/AppDelegate.swift"
echo " - Updated AndroidManifest package to com.quranahifz (if present)"
