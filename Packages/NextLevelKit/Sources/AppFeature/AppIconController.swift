import UIKit
import CoreModels

/// Switches between the main icon and the seasonal alternate icons.
/// iOS only allows this while the app is in the foreground, and it shows its own
/// "icon changed" notice each time.
@MainActor
enum AppIconController {
    static var supportsAlternateIcons: Bool {
        UIApplication.shared.supportsAlternateIcons
    }

    /// nil means the main AppIcon.
    static var currentIconName: String? {
        UIApplication.shared.alternateIconName
    }

    static func setIcon(_ name: String?) async {
        guard supportsAlternateIcons, currentIconName != name else { return }
        try? await UIApplication.shared.setAlternateIconName(name)
    }

    /// Applies the right icon for today when the visitor has opted in, and always
    /// switches back to the main icon once a season is over.
    static func applySeason(enabled: Bool, now: Date = Date()) async {
        if enabled, let season = SeasonalIcon.active(on: now) {
            await setIcon(season.iconName)
        } else if SeasonalIcon.isSeasonalIconName(currentIconName) {
            await setIcon(nil)
        }
    }
}
