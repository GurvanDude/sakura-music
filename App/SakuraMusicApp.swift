import SwiftUI

@main
struct SakuraMusicApp: App {
    @State private var player = PlayerModel()

    var body: some Scene {
        WindowGroup {
            ContentView(player: player)
                .preferredColorScheme(.dark)
        }
    }
}
