import Foundation
import Observation
import CoreModels

/// Lets code outside the screens (Siri, Spotlight, notifications) ask the app to
/// show something. `AppRootView` watches `pendingExperience` and navigates.
@MainActor
@Observable
public final class AppRouter {
    public static let shared = AppRouter()

    /// Set to open an experience's detail page; cleared once the app has navigated.
    public var pendingExperience: Experience?

    public init() {}

    public func open(_ experience: Experience) {
        pendingExperience = experience
    }
}
