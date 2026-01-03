# Native Code Guidelines (Kotlin & Swift)

## Platform Channels Architecture

### Flutter ↔ Native Communication
```
Flutter (Dart)
    ↓ MethodChannel
Platform Interface (core/audio/)
    ↓
Native Implementation
    ├─ Android (Kotlin + ExoPlayer)
    └─ iOS (Swift + AVAudioEngine)
```

### Channel Naming Convention
- Use reverse domain: `com.quranahifz.audio`
- Consistent across platforms
- Document all methods

## Android (Kotlin)

### File Organization
```
android/app/src/main/kotlin/com/quranahifz/
├── AudioEnginePlugin.kt        # Main plugin entry
├── playback/
│   ├── PlaybackController.kt
│   ├── MediaSessionManager.kt  # Media controls
│   └── ForegroundService.kt    # Background playback
├── recording/
│   └── AudioRecorder.kt
└── effects/
    ├── DspProcessor.kt
    ├── ReverbEffect.kt
    └── AmbientMixer.kt
```

### Background Playback Requirements
**CRITICAL** for passive listening:

```kotlin
// 1. Foreground Service (mandatory for background audio)
class AudioPlaybackService : Service() {
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Create notification
        val notification = createNotification()
        startForeground(NOTIFICATION_ID, notification)
        return START_STICKY
    }
}

// 2. MediaSession for controls
private fun setupMediaSession() {
    mediaSession = MediaSessionCompat(context, "AudioPlayback")
    mediaSession.setCallback(object : MediaSessionCompat.Callback() {
        override fun onPlay() { /* handle play */ }
        override fun onPause() { /* handle pause */ }
        override fun onSeekTo(pos: Long) { /* handle seek */ }
    })
}

// 3. Audio Focus handling
audioManager.requestAudioFocus(/* ... */)
```

### Audio Processing
```kotlin
// ExoPlayer setup
val player = ExoPlayer.Builder(context)
    .setAudioAttributes(
        AudioAttributes.Builder()
            .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
            .setUsage(C.USAGE_MEDIA)
            .build(),
        true // Handle audio focus
    )
    .build()

// DSP effects (hardware acceleration where available)
val audioEffect = when {
    LoudnessEnhancer.isAvailable() -> LoudnessEnhancer(player.audioSessionId)
    else -> null // Fallback to software
}
```

### Error Handling
```kotlin
sealed class AudioError {
    data class PlaybackError(val message: String) : AudioError()
    data class RecordingError(val message: String) : AudioError()
    data class PermissionError(val permission: String) : AudioError()
}

// Return to Flutter
result.error("PLAYBACK_ERROR", "Failed to start", details)
```

## iOS (Swift)

### File Organization
```
ios/Runner/Swift/
├── AudioEnginePlugin.swift      # Main plugin entry
├── Playback/
│   ├── PlaybackController.swift
│   └── RemoteCommandManager.swift  # Control center
├── Recording/
│   └── AudioRecorder.swift
└── Effects/
    ├── DspProcessor.swift
    ├── ReverbEffect.swift
    └── AmbientMixer.swift
```

### Background Playback Requirements
**CRITICAL** for passive listening:

```swift
// 1. Configure AVAudioSession BEFORE playback
func configureAudioSession() {
    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(
        .playback,
        mode: .spokenAudio,
        options: [.mixWithOthers]
    )
    try? session.setActive(true)
}

// 2. Set up remote command center (lock screen controls)
func setupRemoteCommands() {
    let commandCenter = MPRemoteCommandCenter.shared()
    
    commandCenter.playCommand.addTarget { [weak self] _ in
        self?.play()
        return .success
    }
    
    commandCenter.pauseCommand.addTarget { [weak self] _ in
        self?.pause()
        return .success
    }
}

// 3. Update Now Playing info
func updateNowPlaying(chunk: ChunkInfo) {
    MPNowPlayingInfoCenter.default().nowPlayingInfo = [
        MPMediaItemPropertyTitle: chunk.title,
        MPMediaItemPropertyPlaybackDuration: chunk.duration,
        MPNowPlayingInfoPropertyElapsedPlaybackTime: chunk.currentTime
    ]
}
```

### Required Info.plist Entries
```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>

<key>NSMicrophoneUsageDescription</key>
<string>Record your Quran recitation</string>
```

### Audio Processing
```swift
// AVAudioEngine for DSP
let audioEngine = AVAudioEngine()
let playerNode = AVAudioPlayerNode()
let reverbEffect = AVAudioUnitReverb()

audioEngine.attach(playerNode)
audioEngine.attach(reverbEffect)

// Connect nodes
audioEngine.connect(
    playerNode,
    to: reverbEffect,
    format: audioFile.processingFormat
)
audioEngine.connect(
    reverbEffect,
    to: audioEngine.mainMixerNode,
    format: audioFile.processingFormat
)
```

## Platform Channel Contract

### Method Channel Interface (Shared)
```dart
// core/audio/audio_platform.dart
class AudioPlatform {
  static const MethodChannel _channel = 
      MethodChannel('com.quranahifz.audio');
  
  Future<void> startPlayback(String filePath, PlaybackConfig config) async {
    await _channel.invokeMethod('startPlayback', {
      'filePath': filePath,
      'speed': config.speed,
      'verseRepetitions': config.verseRepetitions,
      'chunkRepetitions': config.chunkRepetitions,
    });
  }
  
  Stream<PlaybackState> get playbackState {
    return EventChannel('com.quranahifz.audio/events')
        .receiveBroadcastStream()
        .map((event) => PlaybackState.fromMap(event));
  }
}
```

### Event Channel (For Streaming Updates)
- Playback progress
- Buffering status
- Errors

## Performance Optimization

### Android
- Use ExoPlayer's default buffer sizes (usually optimal)
- Hardware acceleration: Check `AudioEffect.isAvailable()`
- Wake lock: Only during playback
- Thread priority: `Process.THREAD_PRIORITY_AUDIO`

### iOS  
- Use `.spokenAudio` mode for voice content
- Enable hardware acceleration in AVAudioEngine
- Minimize main thread work
- Use `@escaping` closures properly

## Testing Native Code

### Android
```kotlin
@RunWith(AndroidJUnit4::class)
class PlaybackControllerTest {
    @Test
    fun testPlaybackStartStop() {
        val controller = PlaybackController(context)
        controller.play(testFile)
        assert(controller.isPlaying)
        controller.stop()
        assert(!controller.isPlaying)
    }
}
```

### iOS
```swift
class PlaybackControllerTests: XCTestCase {
    func testPlaybackStartStop() {
        let controller = PlaybackController()
        controller.play(testURL)
        XCTAssertTrue(controller.isPlaying)
        controller.stop()
        XCTAssertFalse(controller.isPlaying)
    }
}
```

## Common Pitfalls

### Android
❌ Forgetting foreground service notification
❌ Not handling audio focus
❌ Missing wake lock release
❌ Buffer size too small (causes crackling)

### iOS
❌ Not configuring AVAudioSession before playback
❌ Missing background mode in Info.plist
❌ Not setting up remote commands
❌ Forgetting to update Now Playing info

## Debugging

### Android
```bash
adb logcat | grep AudioEngine
adb shell dumpsys media.audio_flinger
```

### iOS
```bash
# Enable audio debugging in Xcode
# Product > Scheme > Edit Scheme > Run > Arguments
# Add: -com.apple.CoreAudio.AudioComponentLatency 1
```

## Battery Optimization

- Release wake locks when not playing
- Use efficient audio codecs (AAC/Opus)
- Minimize DSP processing
- Batch updates to Flutter (don't send every frame)

---

**Remember**: Native code is ONLY for platform-specific functionality. Keep business logic in Dart domain layer!
