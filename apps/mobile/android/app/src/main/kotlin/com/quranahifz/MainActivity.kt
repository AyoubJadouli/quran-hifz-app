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
