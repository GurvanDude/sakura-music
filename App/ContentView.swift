import SwiftUI

/// Écran provisoire de l'étape 1 : il sert à valider la chaîne d'installation.
struct ContentView: View {
    let player: PlayerModel

    private let accent = Color(red: 1.0, green: 0.62, blue: 0.74)
    private var isPlaying: Bool { player.state == .playing }

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            Text("Sakura Music")
                .font(.largeTitle.bold())
            Text("Son de test")
                .foregroundStyle(.secondary)

            Button(action: player.togglePlayback) {
                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 96))
                    .contentTransition(.symbolEffect(.replace))
            }
            .tint(accent)
            .accessibilityLabel(isPlaying ? "Pause" : "Lecture")
            .accessibilityIdentifier("playPause")

            TimelineView(.periodic(from: .now, by: 0.25)) { _ in
                Text("\(format(player.currentTime)) / \(format(player.duration))")
                    .monospacedDigit()
                    .accessibilityIdentifier("time")
            }

            if let message = player.errorMessage {
                Text(message)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("error")
            }
            Spacer()
            Text("Build \(buildNumber) · Lancement n° \(player.launchCount)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var buildNumber: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
    }

    private func format(_ time: TimeInterval) -> String {
        Duration.seconds(time).formatted(.time(pattern: .minuteSecond))
    }
}
