import AVFAudio
import MusicCore
import Observation

/// Fait le lien entre le moteur audio (MusicCore) et l'interface SwiftUI.
@MainActor
@Observable
final class PlayerModel {
    private(set) var state: PlaybackState = .stopped
    private(set) var errorMessage: String?

    /// Compteur enregistré sur l'iPhone : s'il continue après une
    /// réinstallation, les données ont bien été conservées.
    let launchCount: Int

    private let engine = AudioEngine()

    var currentTime: TimeInterval { engine.currentTime }
    var duration: TimeInterval { engine.duration }

    init() {
        let defaults = UserDefaults.standard
        launchCount = defaults.integer(forKey: "launchCount") + 1
        defaults.set(launchCount, forKey: "launchCount")

        engine.onStateChange = { [weak self] in self?.state = $0 }
        do {
            guard let url = Bundle.main.url(forResource: "test-tone", withExtension: "wav") else {
                throw CocoaError(.fileNoSuchFile)
            }
            try engine.load(url)
        } catch {
            errorMessage = "Son de test illisible : \(error.localizedDescription)"
        }
    }

    func togglePlayback() {
        if state == .playing {
            engine.pause()
            return
        }
        do {
            // .playback : le son sort même si l'iPhone est en mode silencieux.
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback)
            try session.setActive(true)
            try engine.play()
            errorMessage = nil
        } catch {
            errorMessage = "Lecture impossible : \(error.localizedDescription)"
        }
    }
}
