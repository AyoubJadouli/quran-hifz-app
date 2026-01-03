import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  private var isPlaying: Bool = false
  private var startTime: TimeInterval = 0
  private var timer: Timer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let ok = super.application(application, didFinishLaunchingWithOptions: launchOptions)

    guard let controller = window?.rootViewController as? FlutterViewController else {
      return ok
    }

    // Method channel for audio control
    let methodChannel = FlutterMethodChannel(
      name: "com.quranahifz.audio",
      binaryMessenger: controller.binaryMessenger
    )

    methodChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard let self = self else { return }
      switch call.method {
      case "startPlayback":
        // Minimal stub: configure audio session and mark playing
        do {
          try self.configurePlaybackSession()
          self.isPlaying = true
          self.startTime = Date().timeIntervalSince1970
          self.startProgressTimer()
          result(nil)
        } catch {
          result(FlutterError(code: "PLAYBACK_ERROR", message: error.localizedDescription, details: nil))
        }

      case "pause":
        self.isPlaying = false
        self.stopProgressTimer()
        result(nil)

      case "resume":
        self.isPlaying = true
        self.startProgressTimer()
        result(nil)

      case "stop":
        self.isPlaying = false
        self.stopProgressTimer()
        result(nil)

      case "startRecording":
        // Minimal stub: just succeed; native recorder can be wired later
        do {
          try self.configureRecordingSession()
          result(nil)
        } catch {
          result(FlutterError(code: "RECORDING_ERROR", message: error.localizedDescription, details: nil))
        }

      case "stopRecording":
        result(nil)

      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // Event channel for playback state
    let eventChannel = FlutterEventChannel(
      name: "com.quranahifz.audio/events",
      binaryMessenger: controller.binaryMessenger
    )
    eventChannel.setStreamHandler(self)

    GeneratedPluginRegistrant.register(with: self)
    return ok
  }

  // MARK: - FlutterStreamHandler
  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    // Emit an initial state
    events(["isPlaying": isPlaying, "positionMs": 0])
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    stopProgressTimer()
    return nil
  }

  // MARK: - Helpers
  private func configurePlaybackSession() throws {
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
    try session.setActive(true)
  }

  private func configureRecordingSession() throws {
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
    try session.setActive(true)
  }

  private func startProgressTimer() {
    stopProgressTimer()
    timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
      guard let self = self, let sink = self.eventSink else { return }
      let now = Date().timeIntervalSince1970
      let elapsedMs = max(0, Int((now - self.startTime) * 1000))
      sink(["isPlaying": self.isPlaying, "positionMs": elapsedMs])
    }
  }

  private func stopProgressTimer() {
    timer?.invalidate()
    timer = nil
  }
}
