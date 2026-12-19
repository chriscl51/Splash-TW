import SwiftUI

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

    /// Deep ocean: backgrounds behind photos, primary text on light surfaces.
    static let nlDeep = Color(hex: 0x062B4A)
    /// Main brand blue.
    static let nlOcean = Color(hex: 0x0B5FA5)
    /// Turquoise accent: buttons, selected states.
    static let nlTeal = Color(hex: 0x12A89D)
    /// Warm sand: page background.
    static let nlSand = Color(hex: 0xF6F1E7)
    /// Coral: warnings, sold out, cancel.
    static let nlCoral = Color(hex: 0xF0604D)
    /// Sun: highlights and badges.
    static let nlSun = Color(hex: 0xFFC94A)
    static let nlMuted = Color(hex: 0x5E6E80)
    static let nlCard = Color.white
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
