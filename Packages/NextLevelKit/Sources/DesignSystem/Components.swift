import SwiftUI

/// Big call-to-action: turquoise, or holly red with a frosty rim at Christmas.
public struct NLPrimaryButtonStyle: ButtonStyle {
    private let fullWidth: Bool

    public init(fullWidth: Bool = false) {
        self.fullWidth = fullWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.vertical, 15)
            .padding(.horizontal, 26)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background {
                if NLSeason.isChristmas {
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color(hex: 0xE0304A), Color.nlHolly],
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .overlay(Capsule().strokeBorder(.white.opacity(0.55), lineWidth: 1.5))
                        .shadow(color: Color.nlHolly.opacity(0.35), radius: 8, y: 4)
                } else {
                    Capsule().fill(Color.nlTeal)
                }
            }
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Quiet outlined button.
public struct NLSecondaryButtonStyle: ButtonStyle {
    private let tint: Color

    public init(tint: Color = .nlOcean) {
        self.tint = tint
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.vertical, 12)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
            .background(tint.opacity(0.08), in: Capsule())
            .overlay(Capsule().stroke(tint.opacity(0.35), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Small rounded label. `onPhoto` uses a dark glass look that stays readable on images.
public struct NLChip: View {
    private let text: String
    private let systemImage: String?
    private let onPhoto: Bool

    public init(_ text: String, systemImage: String? = nil, onPhoto: Bool = false) {
        self.text = text
        self.systemImage = systemImage
        self.onPhoto = onPhoto
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(text)
        }
        .font(.caption.weight(.bold))
        .lineLimit(1)
        .foregroundStyle(onPhoto ? Color.white : Color.nlOcean)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background {
            if onPhoto {
                Capsule().fill(.black.opacity(0.35))
            } else {
                Capsule().fill(Color.nlOcean.opacity(0.1))
            }
        }
    }
}

/// Marks screens that still use made-up prices and seats.
public struct SampleDataBadge: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Label(text, systemImage: "flask")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Color.nlDeep)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.nlSun, in: Capsule())
    }
}

/// White rounded card used on sand backgrounds.
public struct NLCard<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.nlCard, in: RoundedRectangle(cornerRadius: NLMetrics.cornerRadius, style: .continuous))
            .shadow(color: Color.nlDeep.opacity(0.08), radius: 12, y: 5)
    }
}

/// Section heading, with a small holly-red snowflake at Christmas.
public struct NLSectionTitle: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        HStack(spacing: 6) {
            if NLSeason.isChristmas {
                Image(systemName: "snowflake")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.nlHolly)
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(.nlSection)
                .foregroundStyle(Color.nlDeep)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A bullet line inside a card.
public struct NLBulletRow: View {
    private let text: String
    private let systemImage: String

    public init(_ text: String, systemImage: String = "checkmark.circle.fill") {
        self.text = text
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(Color.nlTeal)
            Text(text)
                .foregroundStyle(Color.nlDeep)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
    }
}
