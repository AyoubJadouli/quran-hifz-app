import Foundation
import AVFoundation
import MediaPlayer
import Flutter

public class AudioEnginePlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private var eventSink: FlutterEventSink?
    private let playbackController = PlaybackController()
    private let audioRecorder = AudioRecorder()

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

        case "startRecording":
            guard let args = call.arguments as? [String: Any],
                  let filePath = args["filePath"] as? String else {
                result(FlutterError(code: "ARG_ERROR", message: "Missing filePath", details: nil))
                return
            }
            do {
                try configureAudioSessionForRecording()
                let url = URL(fileURLWithPath: filePath)
                try audioRecorder.startRecording(to: url)
                result(nil)
            } catch {
                result(FlutterError(code: "RECORDING_ERROR", message: error.localizedDescription, details: nil))
            }

        case "stopRecording":
            audioRecorder.stop()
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

    private func configureAudioSessionForRecording() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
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
