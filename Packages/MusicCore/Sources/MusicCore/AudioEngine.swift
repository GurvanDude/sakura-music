import AVFAudio

public enum PlaybackState: Equatable, Sendable {
    case stopped, playing, paused
}

public enum AudioEngineError: Error, Equatable {
    case noFileLoaded
}

/// Lit un fichier audio avec AVAudioEngine. Ne connaît rien de l'interface :
/// celle-ci s'abonne à `onStateChange`.
@MainActor
public final class AudioEngine {
    public private(set) var state: PlaybackState = .stopped {
        didSet { if state != oldValue { onStateChange?(state) } }
    }
    public var onStateChange: ((PlaybackState) -> Void)?

    private let engine = AVAudioEngine()
    private let node = AVAudioPlayerNode()
    private var file: AVAudioFile?

    /// Change à chaque nouvelle lecture ou arrêt. `stop()` déclenche aussi la
    /// fin de lecture du morceau précédent : ce numéro permet de l'ignorer.
    private var playbackID = 0
    private var pausedTime: TimeInterval = 0

    public init() {
        engine.attach(node)
    }

    public var duration: TimeInterval {
        guard let file else { return 0 }
        return Double(file.length) / file.processingFormat.sampleRate
    }

    public var currentTime: TimeInterval {
        switch state {
        case .stopped: return 0
        case .paused: return pausedTime
        case .playing: return min(renderedTime ?? pausedTime, duration)
        }
    }

    private var renderedTime: TimeInterval? {
        guard let last = node.lastRenderTime,
              let time = node.playerTime(forNodeTime: last) else { return nil }
        return max(0, Double(time.sampleTime) / time.sampleRate)
    }

    public func load(_ url: URL) throws {
        stop()
        let newFile = try AVAudioFile(forReading: url)
        engine.disconnectNodeOutput(node)
        engine.connect(node, to: engine.mainMixerNode, format: newFile.processingFormat)
        file = newFile
    }

    public func play() throws {
        guard let file else { throw AudioEngineError.noFileLoaded }
        guard state != .playing else { return }

        if !engine.isRunning { try engine.start() }

        if state == .stopped {
            playbackID += 1
            let id = playbackID
            // .dataPlayedBack attend la fin réelle au haut-parleur, mais n'existe pas
            // sans sortie audio : en rendu hors ligne, on utilise .dataRendered.
            let endSignal: AVAudioPlayerNodeCompletionCallbackType =
                engine.isInManualRenderingMode ? .dataRendered : .dataPlayedBack
            node.scheduleSegment(
                file,
                startingFrame: 0,
                frameCount: AVAudioFrameCount(file.length),
                at: nil,
                completionCallbackType: endSignal
            ) { @Sendable [weak self] _ in
                // Appelé depuis un thread audio : on revient sur le thread principal.
                Task { @MainActor in self?.playbackDidEnd(id) }
            }
        }
        node.play()
        state = .playing
    }

    public func pause() {
        guard state == .playing else { return }
        pausedTime = currentTime
        node.pause()
        engine.pause()
        state = .paused
    }

    public func stop() {
        playbackID += 1
        node.stop()
        engine.stop()
        pausedTime = 0
        state = .stopped
    }

    private func playbackDidEnd(_ id: Int) {
        guard id == playbackID else { return }
        stop()
    }
}

// MARK: - Rendu hors ligne (tests)

extension AudioEngine {
    /// Calcule le son en mémoire au lieu de l'envoyer au haut-parleur, pour
    /// vérifier les échantillons sur une machine sans carte son.
    func enableOfflineRendering(format: AVAudioFormat, maxFrames: AVAudioFrameCount) throws {
        try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: maxFrames)
    }

    func renderOffline(frames: AVAudioFrameCount) throws -> AVAudioPCMBuffer {
        let buffer = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: frames)!
        _ = try engine.renderOffline(frames, to: buffer)
        return buffer
    }
}
