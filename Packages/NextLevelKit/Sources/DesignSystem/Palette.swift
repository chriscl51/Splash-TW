import SwiftUI
import CoreModels

/// Which look the app wears. Christmas runs on the same dates as the
/// Christmas app icon (Dec 1 – Jan 6, Taipei time), then the regular look returns.
public enum NLSeason {
    /// Decided once at launch; a season change shows on the next launch.
    public static let isChristmas = SeasonalIcon.christmas.isActive(on: Date())
}

public extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    // Each colour has a regular value and a Christmas value (matched to the
    // Splash snowman icon); `NLSeason` picks one.

    /// Deep ocean / midnight navy: backgrounds behind photos, primary text on light surfaces.
    static var nlDeep: Color { Color(hex: NLSeason.isChristmas ? 0x0B1F4D : 0x062B4A) }
    /// Main brand blue.
    static var nlOcean: Color { Color(hex: NLSeason.isChristmas ? 0x1D4E9E : 0x0B5FA5) }
    /// Turquoise accent: buttons, selected states. Dark enough for white text.
    static var nlTeal: Color { Color(hex: NLSeason.isChristmas ? 0x0E9A92 : 0x12A89D) }
    /// Warm sand / frosty snow: page background.
    static var nlSand: Color { Color(hex: NLSeason.isChristmas ? 0xF1F5FB : 0xF6F1E7) }
    /// Coral / berry red: warnings, sold out, cancel.
    static var nlCoral: Color { Color(hex: NLSeason.isChristmas ? 0xD7263D : 0xF0604D) }
    /// Sun / gold star: highlights and badges.
    static var nlSun: Color { Color(hex: NLSeason.isChristmas ? 0xF4C542 : 0xFFC94A) }
    static var nlMuted: Color { Color(hex: NLSeason.isChristmas ? 0x5A6680 : 0x5E6E80) }
    static let nlCard = Color.white

    /// Holly red: main call-to-action buttons.
    static let nlHolly = Color(hex: 0xC8102E)
    /// Pine green: festive accents.
    static let nlPine = Color(hex: 0x1E6B4A)
}

public enum NLMetrics {
    public static let cornerRadius: CGFloat = 20
    public static let smallCornerRadius: CGFloat = 14
    public static let pagePadding: CGFloat = 20
}

public extension Font {
    /// Big, friendly headlines on photos.
    static let nlHero = Font.system(.largeTitle, design: .rounded).weight(.heavy)
    static let nlTitle = Font.system(.title2, design: .rounded).weight(.bold)
    static let nlSection = Font.system(.headline, design: .rounded)
}
