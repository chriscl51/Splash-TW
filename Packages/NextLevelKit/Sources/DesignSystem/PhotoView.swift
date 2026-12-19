import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Shows the photo named `name` from the app's Assets catalog, filling whatever
/// frame it is given. Photos are added by the team; until an image with this
/// name exists, a labelled placeholder shows exactly which slot to fill.
///
/// Language versions: when `\.photoLanguageSuffix` is set (e.g. "zh"), an image
/// named `name_zh` is used if it exists; otherwise the regular `name` image.
public struct PhotoView: View {
    @Environment(\.photoLanguageSuffix) private var languageSuffix

    private let name: String
    private let caption: String?

    public init(name: String, caption: String? = nil) {
        self.name = name
        self.caption = caption
    }

    /// The asset that will actually be shown, or nil if neither version exists.
    private var resolvedName: String? {
        if let languageSuffix {
            let localized = "\(name)_\(languageSuffix)"
            if Self.hasImage(named: localized) { return localized }
        }
        return Self.hasImage(named: name) ? name : nil
    }

    public var body: some View {
        Color.clear
            .overlay {
                if let resolvedName {
                    Image(resolvedName)
                        .resizable()
                        .scaledToFill()
                } else {
                    placeholder
                }
            }
            .clipped()
            .accessibilityLabel(caption ?? "")
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [.nlOcean, .nlTeal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 6) {
                Image(systemName: "photo.badge.plus")
                    .font(.title)
                Text(name)
                    .font(.caption.monospaced())
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(.white.opacity(0.75))
            .padding()
        }
    }

    static func hasImage(named name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #else
        return false
        #endif
    }
}

private struct PhotoLanguageSuffixKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

public extension EnvironmentValues {
    /// Suffix for language-specific photos, e.g. "zh" looks for `name_zh` first.
    /// nil means always use the regular image.
    var photoLanguageSuffix: String? {
        get { self[PhotoLanguageSuffixKey.self] }
        set { self[PhotoLanguageSuffixKey.self] = newValue }
    }
}
