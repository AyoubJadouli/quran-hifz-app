import Foundation
import AVFoundation

final class PlaybackController {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let timePitch = AVAudioUnitTimePitch()
    private var audioFile: AVAudioFile?

    init() {
        engine.attach(player)
        engine.attach(timePitch)
        // player -> timePitch -> main mixer
        engine.connect(player, to: timePitch, format: nil)
        engine.connect(timePitch, to: engine.mainMixerNode, format: nil)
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

        timePitch.rate = Float(speed)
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
