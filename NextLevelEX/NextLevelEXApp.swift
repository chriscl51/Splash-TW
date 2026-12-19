import SwiftUI
import AppFeature

/// The app target stays thin: it only picks which services to run with.
/// All screens and logic live in Packages/NextLevelKit; Siri glue lives in NextLevelEX/Siri.
@main
struct NextLevelEXApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView(services: .live)
                .task {
                    // Spotlight + Siri AI can find experiences on iOS 18+; iOS 17 simply skips this.
                    if #available(iOS 18.0, *) {
                        await ExperienceSpotlightIndexer.indexAll()
                    }
                }
        }
    }
}
