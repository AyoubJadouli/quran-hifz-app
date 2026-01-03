#!/usr/bin/env bash
set -euo pipefail

echo "Scaffolding native stubs for iOS (Swift) and Android (Kotlin)..."

# Ensure directories exist
mkdir -p apps/mobile/ios/Runner
mkdir -p apps/mobile/ios/Runner/Swift
mkdir -p apps/mobile/ios/Runner/Swift/Playback
mkdir -p apps/mobile/ios/Runner/Swift/Recording
mkdir -p apps/mobile/ios/Runner/Swift/Effects
mkdir -p apps/mobile/ios/Runner/Resources

mkdir -p apps/mobile/android/app/src/main
mkdir -p apps/mobile/android/app/src/main/kotlin/com/quranahifz
mkdir -p apps/mobile/android/app/src/main/kotlin/com/quranahifz/playback
mkdir -p apps/mobile/android/app/src/main/kotlin/com/quranahifz/recording
mkdir -p apps/mobile/android/app/src/main/kotlin/com/quranahifz/effects
mkdir -p apps/mobile/android/app/src/main/res/xml

# -------------------------
# iOS: Info.plist (minimal)
# -------------------------
cat > apps/mobile/ios/Runner/Info.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>Runner</string>
  <key>CFBundleIdentifier</key>
  <string>com.quranahifz.app</string>
  <key>CFBundleName</key>
  <string>QuranHifz</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>CFBundleShortVersionString</key>
  <string>0.0.1</string>

  <!-- Background audio -->
  <key>UIBackgroundModes</key>
  <array>
    <string>audio</string>
  </array>

  <!-- Mic permission -->
  <key>NSMicrophoneUsageDescription</key>
  <string>Record your Quran recitation</string>
</dict>
</plist>
EOF

# -----------------------------------
# iOS: AudioEnginePlugin and helpers
# -----------------------------------
cat > apps/mobile/ios/Runner/Swift/AudioEnginePlugin.swift <<'EOF'
import Foundation
import AVFoundation
import MediaPlayer
import Flutter

public class AudioEnginePlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private var eventSink: FlutterEventSink?
    private let playbackController = PlaybackController()

    public static func register(with registrar: FlutterPluginRegistrar) {
        let methodChannel = FlutterMethodChannel(name: "com.quranahifz.audio", binaryMessenger: registrar.messenger())
        let instance = AudioEnginePlugin()
        registrar.addMethodCallDelegate(instance, channel: methodChannel)

        let eventChannel = FlutterEventChannel(name: "com.quranahifz.audio/events", binaryMessenger: registrar.messenger())
        eventChannel.setStreamHandler(instance)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "startPlayback":
            guard let args = call.arguments as? [String: Any],
                  let filePath = args["filePath"] as? String else {
                result(FlutterError(code: "ARG_ERROR", message: "Missing filePath", details: nil))
                return
            }
            let speed = args["speed"] as? Double ?? 1.0
            do {
                try configureAudioSession()
                try playbackController.play(filePath: filePath, speed: speed)
                result(nil)
            } catch {
                result(FlutterError(code: "PLAYBACK_ERROR", message: error.localizedDescription, details: nil))
            }

        case "pause":
            playbackController.pause()
            result(nil)

        case "resume":
            playbackController.resume()
            result(nil)

        case "stop":
            playbackController.stop()
            result(nil)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
        try session.setActive(true)
    }

    // MARK: FlutterStreamHandler
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        // Emit a dummy state initially
        events(["isPlaying": false, "positionMs": 0])
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    // Optionally: send progress updates
    private func sendProgress(positionMs: Int) {
        eventSink?(["isPlaying": true, "positionMs": positionMs])
    }
}
EOF

cat > apps/mobile/ios/Runner/Swift/Playback/PlaybackController.swift <<'EOF'
import Foundation
import AVFoundation

final class PlaybackController {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var audioFile: AVAudioFile?

    init() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)
        do {
            try engine.start()
        } catch {
            print("AudioEngine start error: \(error)")
        }
    }

    func play(filePath: String, speed: Double = 1.0) throws {
        stop()
        let url = URL(fileURLWithPath: filePath)
        audioFile = try AVAudioFile(forReading: url)
        guard let file = audioFile else { return }

        player.rate = Float(speed)
        player.scheduleFile(file, at: nil, completionHandler: nil)
        player.play()
    }

    func pause() {
        player.pause()
    }

    func resume() {
        player.play()
    }

    func stop() {
        player.stop()
    }
}
EOF

cat > apps/mobile/ios/Runner/Swift/Recording/AudioRecorder.swift <<'EOF'
import Foundation
import AVFoundation

final class AudioRecorder {
    private var recorder: AVAudioRecorder?

    func startRecording(to url: URL) throws {
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVNumberOfChannelsKey: 1,
            AVSampleRateKey: 44100,
            AVEncoderBitRateKey: 96000
        ]
        recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder?.record()
    }

    func stop() {
        recorder?.stop()
        recorder = nil
    }
}
EOF

# ------------------------------------
# Android: AndroidManifest (minimal)
# ------------------------------------
cat > apps/mobile/android/app/src/main/AndroidManifest.xml <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.quranahifz.app">
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />

    <application
        android:label="QuranHifz"
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher">
        <service
            android:name=".playback.AudioPlaybackService"
            android:foregroundServiceType="mediaPlayback"
            android:enabled="true"
            android:exported="false" />
    </application>
</manifest>
EOF

# -----------------------------------
# Android: AudioEnginePlugin (Kotlin)
# -----------------------------------
cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/AudioEnginePlugin.kt <<'EOF'
package com.quranahifz

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import com.quranahifz.playback.PlaybackController

class AudioEnginePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var context: Context? = null
    private lateinit var playback: PlaybackController
    private var eventsSink: EventChannel.EventSink? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        methodChannel = MethodChannel(binding.binaryMessenger, "com.quranahifz.audio")
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, "com.quranahifz.audio/events")
        eventChannel.setStreamHandler(this)

        playback = PlaybackController(context!!)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startPlayback" -> {
                val filePath = call.argument<String>("filePath") ?: run {
                    result.error("ARG_ERROR", "Missing filePath", null); return
                }
                val speed = call.argument<Double>("speed") ?: 1.0
                playback.play(filePath, speed)
                result.success(null)
            }
            "pause" -> { playback.pause(); result.success(null) }
            "resume" -> { playback.resume(); result.success(null) }
            "stop" -> { playback.stop(); result.success(null) }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventsSink = events
        events?.success(mapOf("isPlaying" to false, "positionMs" to 0))
    }

    override fun onCancel(arguments: Any?) {
        eventsSink = null
    }
}
EOF

# -----------------------------------
# Android: Playback Controller/Service
# -----------------------------------
cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/playback/PlaybackController.kt <<'EOF'
package com.quranahifz.playback

import android.content.Context
import android.net.Uri

class PlaybackController(private val context: Context) {

    fun play(filePath: String, speed: Double) {
        // TODO: Implement with ExoPlayer. Stub for now.
        android.util.Log.i("PlaybackController", "play($filePath) speed=$speed")
    }

    fun pause() { android.util.Log.i("PlaybackController", "pause") }
    fun resume() { android.util.Log.i("PlaybackController", "resume") }
    fun stop() { android.util.Log.i("PlaybackController", "stop") }
}
EOF

cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/playback/AudioPlaybackService.kt <<'EOF'
package com.quranahifz.playback

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder

class AudioPlaybackService : Service() {
    private val channelId = "quran_hifz_audio"

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        createNotificationChannel()
        val notification = Notification.Builder(this, channelId)
            .setContentTitle("Quran Hifz")
            .setContentText("Playing audio")
            .setSmallIcon(android.R.drawable.ic_media_play)
            .build()
        startForeground(1001, notification)
        return START_STICKY
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val mgr = getSystemService(NotificationManager::class.java)
            val channel = NotificationChannel(channelId, "Audio Playback", NotificationManager.IMPORTANCE_LOW)
            mgr.createNotificationChannel(channel)
        }
    }
}
EOF

cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/recording/AudioRecorder.kt <<'EOF'
package com.quranahifz.recording

import android.content.Context
import android.media.MediaRecorder

class AudioRecorder(private val context: Context) {
    private var recorder: MediaRecorder? = null

    fun start(outputPath: String) {
        // TODO: configure MediaRecorder (or better, use AudioRecord)
    }

    fun stop() {
        recorder?.stop()
        recorder?.release()
        recorder = null
    }
}
EOF

cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/effects/DspProcessor.kt <<'EOF'
package com.quranahifz.effects

class DspProcessor {
    fun apply(input: ShortArray): ShortArray {
        // Placeholder for DSP processing
        return input
    }
}
EOF

cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/effects/ReverbEffect.kt <<'EOF'
package com.quranahifz.effects

class ReverbEffect {
    var amount: Float = 0f
}
EOF

cat > apps/mobile/android/app/src/main/kotlin/com/quranahifz/effects/AmbientMixer.kt <<'EOF'
package com.quranahifz.effects

class AmbientMixer {
    fun mix(input: ShortArray, ambient: ShortArray): ShortArray {
        // Placeholder: return input for now
        return input
    }
}
EOF

echo "Native stubs generated."
