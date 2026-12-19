import Foundation

/// The four languages the app ships with.
public enum AppLanguage: String, CaseIterable, Identifiable, Codable, Sendable {
    case en
    case zh
    case ja
    case ko

    public var id: String { rawValue }

    /// Name shown in the language picker, always in its own language.
    public var displayName: String {
        switch self {
        case .en: return "English"
        case .zh: return "中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }

    public var locale: Locale {
        switch self {
        case .en: return Locale(identifier: "en_US")
        case .zh: return Locale(identifier: "zh_Hant_TW")
        case .ja: return Locale(identifier: "ja_JP")
        case .ko: return Locale(identifier: "ko_KR")
        }
    }

    /// First-launch default from the device's preferred languages, falling back to English.
    public static var systemDefault: AppLanguage {
        for preferred in Locale.preferredLanguages {
            let code = preferred.lowercased()
            if code.hasPrefix("zh") { return .zh }
            if code.hasPrefix("ja") { return .ja }
            if code.hasPrefix("ko") { return .ko }
            if code.hasPrefix("en") { return .en }
        }
        return .en
    }
}

/// A piece of user-facing content written in all four languages.
public struct LocalizedText: Hashable, Codable, Sendable {
    public let en: String
    public let zh: String
    public let ja: String
    public let ko: String

    public init(en: String, zh: String, ja: String, ko: String) {
        self.en = en
        self.zh = zh
        self.ja = ja
        self.ko = ko
    }

    public subscript(language: AppLanguage) -> String {
        switch language {
        case .en: return en
        case .zh: return zh
        case .ja: return ja
        case .ko: return ko
        }
    }

    /// True when every language has non-empty text (used by data tests).
    public var isComplete: Bool {
        AppLanguage.allCases.allSatisfy { !self[$0].trimmingCharacters(in: .whitespaces).isEmpty }
    }
}
