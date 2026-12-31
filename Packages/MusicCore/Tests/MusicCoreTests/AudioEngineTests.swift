import AVFAudio
import XCTest
@testable import MusicCore

@MainActor
final class AudioEngineTests: XCTestCase {
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!
    private let chunk: AVAudioFrameCount = 4_096

    func testPlayWithoutFileThrows() {
        let engine = AudioEngine()
        XCTAssertThrowsError(try engine.play()) {
            XCTAssertEqual($0 as? AudioEngineError, .noFileLoaded)
        }
        XCTAssertEqual(engine.state, .stopped)
    }

    func testLoadingInvalidFileThrows() throws {
        let url = temporaryURL()
        try Data("pas de l'audio".utf8).write(to: url)
        XCTAssertThrowsError(try AudioEngine().load(url))
    }

    func testDuration() throws {
        let engine = AudioEngine()
        try engine.load(makeTone(seconds: 2))
        XCTAssertEqual(engine.duration, 2, accuracy: 0.001)
    }

    func testPlayingProducesSound() throws {
        let engine = try makeOfflineEngine(seconds: 1)
        try engine.play()
        XCTAssertEqual(engine.state, .playing)

        var peak: Float = 0
        for _ in 0..<5 { peak = max(peak, Self.peak(try engine.renderOffline(frames: chunk))) }
        XCTAssertGreaterThan(peak, 0.3)
    }

    func testPauseKeepsPositionThenResumes() throws {
        let engine = try makeOfflineEngine(seconds: 2)
        try engine.play()
        for _ in 0..<5 { _ = try engine.renderOffline(frames: chunk) }
        engine.pause()

        let position = engine.currentTime
        XCTAssertEqual(engine.state, .paused)
        XCTAssertGreaterThan(position, 0.2)

        try engine.play()
        for _ in 0..<3 { _ = try engine.renderOffline(frames: chunk) }
        XCTAssertEqual(engine.state, .playing)
        XCTAssertGreaterThan(engine.currentTime, position)
    }

    func testStopsAtEndAndCanReplay() async throws {
        let engine = try makeOfflineEngine(seconds: 0.5)
        try engine.play()
        try await renderUntilStopped(engine)
        XCTAssertEqual(engine.state, .stopped)
        XCTAssertEqual(engine.currentTime, 0)

        try engine.play()
        var peak: Float = 0
        for _ in 0..<3 { peak = max(peak, Self.peak(try engine.renderOffline(frames: chunk))) }
        XCTAssertGreaterThan(peak, 0.3, "La deuxième lecture doit aussi produire du son")
    }

    // MARK: - Outils

    private func makeOfflineEngine(seconds: Double) throws -> AudioEngine {
        let engine = AudioEngine()
        try engine.enableOfflineRendering(format: format, maxFrames: chunk)
        try engine.load(makeTone(seconds: seconds))
        return engine
    }

    private func renderUntilStopped(_ engine: AudioEngine) async throws {
        for _ in 0..<200 where engine.state == .playing {
            _ = try engine.renderOffline(frames: chunk)
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    private func temporaryURL() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).wav")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
    }

    private func makeTone(seconds: Double) throws -> URL {
        let url = temporaryURL()
        let frames = AVAudioFrameCount(seconds * format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        for channel in 0..<Int(format.channelCount) {
            for i in 0..<Int(frames) {
                buffer.floatChannelData![channel][i] = 0.5 * sin(2 * .pi * 440 * Float(i) / 44_100)
            }
        }
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        try file.write(from: buffer)
        return url
    }

    private static func peak(_ buffer: AVAudioPCMBuffer) -> Float {
        let samples = UnsafeBufferPointer(start: buffer.floatChannelData![0], count: Int(buffer.frameLength))
        return samples.map(abs).max() ?? 0
    }
}
