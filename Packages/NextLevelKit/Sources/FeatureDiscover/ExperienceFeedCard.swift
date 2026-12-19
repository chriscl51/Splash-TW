import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// One full-screen card: the photo does the selling, the text answers
/// "what is it, how far, how much". The place name is deliberately absent.
struct ExperienceFeedCard: View {
    let experience: Experience
    let seasonStatus: SeasonStatus
    let slotLine: CardSlotLine
    let now: Date
    let language: AppLanguage
    let baseCity: BaseCity
    let onOpen: @MainActor () -> Void

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PhotoView(name: experience.heroImage, caption: experience.title[language])

            LinearGradient(
                colors: [.clear, .black.opacity(0.15), .black.opacity(0.8)],
                startPoint: .center,
                endPoint: .bottom
            )
            .allowsHitTesting(false)

            content
        }
        .contentShape(Rectangle())
        .onTapGesture { onOpen() }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 12) {
            if case .outOfSeason(let month?) = seasonStatus {
                NLChip(L10n.opensIn(month: month, language), systemImage: "calendar", onPhoto: true)
            }

            HStack(spacing: 6) {
                NLChip(L10n.name(experience.vibe, language), systemImage: experience.vibe == .thrill ? "bolt.fill" : "leaf.fill", onPhoto: true)
                NLChip(L10n.name(experience.length, language), systemImage: "clock", onPhoto: true)
                NLChip(L10n.name(experience.waterType, language), systemImage: "drop.fill", onPhoto: true)
            }

            Text(experience.title[language])
                .font(.nlHero)
                .foregroundStyle(.white)
                .lineLimit(3)
                .minimumScaleFactor(0.7)

            Text(experience.tagline[language])
                .font(.body)
                .foregroundStyle(.white.opacity(0.9))
                .lineLimit(2)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 16) {
                    if let travel = experience.travel(from: baseCity) {
                        Label(L10n.travel(from: travel.city, minutes: travel.minutes, language), systemImage: "tram.fill")
                    }
                    Label(L10n.priceFrom(experience.priceFrom, language), systemImage: "tag.fill")
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)

                FeedSlotLine(line: slotLine, now: now, language: language, minGuestsToRun: experience.minGuestsToRun)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .animation(.easeOut(duration: 0.2), value: slotLine)

            HStack {
                Button {
                    onOpen()
                } label: {
                    // Out of season: still tappable, but the label doesn't promise a booking.
                    Text(L10n.text(seasonStatus.isInSeason ? .discoverSeeExperience : .discoverSeeDetails, language))
                }
                .buttonStyle(NLPrimaryButtonStyle())

                Spacer()

                if experience.isSampleData {
                    SampleDataBadge(L10n.text(.sampleBadge, language))
                }
            }
        }
        .padding(.horizontal, NLMetrics.pagePadding)
        .padding(.bottom, 28)
    }
}
