import SwiftUI

@main
struct BrachaApp: App {
    init() {
        #if DEBUG
        if ProcessInfo.processInfo.environment["UITEST_RESET"] != nil {
            for key in ["nusach", "seenGuide", "favorites"] { UserDefaults.standard.removeObject(forKey: key) }
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "he"))
                .tint(Theme.cobalt)
        }
    }
}
