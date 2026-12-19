import SwiftUI

/// Gently falling snow. Purely decorative: never takes touches, hidden from
/// VoiceOver, and stays still when Reduce Motion is on.
public struct SnowfallView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let flakeCount: Int
    private let opacity: Double

    public init(flakeCount: Int = 60, opacity: Double = 0.85) {
        self.flakeCount = flakeCount
        self.opacity = opacity
    }

    public var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<flakeCount {
                    let flake = Flake(index: index)
                    // Each flake falls at its own speed and sways side to side, wrapping at the bottom.
                    let travel = size.height + 20
                    let y = (flake.startY * travel + time * flake.speed).truncatingRemainder(dividingBy: travel) - 10
                    let x = flake.startX * size.width + sin(time * flake.swaySpeed + flake.phase) * flake.sway
                    let rect = CGRect(x: x, y: y, width: flake.size, height: flake.size)
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(flake.alpha * opacity)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Fixed per-flake values derived from its index, so the pattern is stable between frames.
private struct Flake {
    let startX: Double
    let startY: Double
    let size: Double
    let speed: Double
    let sway: Double
    let swaySpeed: Double
    let phase: Double
    let alpha: Double

    init(index: Int) {
        func unit(_ salt: Int) -> Double {
            // Cheap deterministic hash in 0..<1.
            var value = UInt64(truncatingIfNeeded: index &* 2_654_435_761 &+ salt &* 40_503)
            value ^= value >> 13
            value = value &* 0x5bd1e995
            value ^= value >> 15
            return Double(value % 10_000) / 10_000
        }
        startX = unit(1)
        startY = unit(2)
        size = 2 + unit(3) * 4
        speed = 18 + unit(4) * 40
        sway = 6 + unit(5) * 14
        swaySpeed = 0.4 + unit(6) * 0.8
        phase = unit(7) * .pi * 2
        alpha = 0.45 + unit(8) * 0.55
    }
}

/// A string of coloured Christmas lights for the top of a screen.
public struct NLGarland: View {
    private let colors: [Color] = [.nlHolly, .nlSun, .nlPine, Color(hex: 0x3ED3CB)]

    public init() {}

    public var body: some View {
        GeometryReader { proxy in
            let spacing: CGFloat = 26
            let count = max(Int(proxy.size.width / spacing), 1)
            ZStack(alignment: .topLeading) {
                // The wire droops between bulbs.
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 4))
                    for index in 0...count {
                        let x = CGFloat(index) * spacing
                        path.addQuadCurve(
                            to: CGPoint(x: x + spacing, y: 4),
                            control: CGPoint(x: x + spacing / 2, y: 14)
                        )
                    }
                }
                .stroke(Color.nlPine.opacity(0.7), lineWidth: 1.5)

                ForEach(0..<count, id: \.self) { index in
                    Capsule()
                        .fill(colors[index % colors.count])
                        .frame(width: 7, height: 11)
                        .shadow(color: colors[index % colors.count].opacity(0.8), radius: 4)
                        .offset(x: CGFloat(index) * spacing + spacing / 2 - 3.5, y: 9)
                }
            }
        }
        .frame(height: 24)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Page background: plain sand on regular days; at Christmas, a frosty
/// snow-white wash with a light flurry.
public struct NLPageBackground: View {
    public init() {}

    public var body: some View {
        if NLSeason.isChristmas {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0xE3ECF8), Color.nlSand, .white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                // Pale-blue flakes so they show on the light background.
                SnowfallView(flakeCount: 30, opacity: 1)
                    .colorMultiply(Color(hex: 0xA9C3E6))
            }
            .ignoresSafeArea()
        } else {
            Color.nlSand.ignoresSafeArea()
        }
    }
}

#Preview("Page background") {
    NLPageBackground()
}

#Preview("Snow on navy") {
    ZStack {
        Color.nlDeep.ignoresSafeArea()
        SnowfallView()
    }
}
