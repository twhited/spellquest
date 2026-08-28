import AVFoundation

final class SoundEffects {
    static let shared = SoundEffects()
    private var players: [String: AVAudioPlayer] = [:]

    private init() {}

    private func play(_ name: String) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers, .mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)

        if let existing = players[name] {
            existing.currentTime = 0
            existing.play()
            return
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.prepareToPlay()
        players[name] = player
        player.play()
    }

    func playMagicSuccess() { play("magic_success") }
    func playGentleRetry() { play("gentle_retry") }
}
