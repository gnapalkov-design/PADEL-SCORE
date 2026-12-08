import SwiftUI
import UIKit

@main
struct PadelScoreboardApp: App {
    @StateObject private var match = MatchStore()

    var body: some Scene {
        WindowGroup {
            ScoreboardView()
                .environmentObject(match)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
                .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        }
    }
}
