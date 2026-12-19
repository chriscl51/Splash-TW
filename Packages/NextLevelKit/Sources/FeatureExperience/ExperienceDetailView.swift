import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// Answers "what will I do?" first. The place name comes last, once it means something.
public struct ExperienceDetailView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.baseCity) private var baseCity

    private let experience: Experience
    /// Choices from Discover, handed on untouched to booking.
    private let prefill: BookingPrefill
    private let onBook: @MainActor (Experience, BookingPrefill) -> Void

    public init(
        experience: Experience,
        prefill: BookingPrefill = .empty,
        onBook: @escaping @MainActor (Experience, BookingPrefill) -> Void
    ) {
        self.experience = experience
        self.prefill = prefill
        self.onBook = onBook
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                gallery
                VStack(alignment: .leading, spacing: 22) {
                    headline
                    facts
                    itinerary
                    listCard(L10n.text(.detailIncluded, language), items: experience.included, icon: "checkmark.circle.fill")
                    listCard(L10n.text(.detailBring, language), items: experience.bring, icon: "bag.fill")
                    listCard(L10n.text(.detailGoodFor, language), items: experience.goodFor, icon: "heart.fill")
                    whereItIs
                    BeforeYouBookSection(experience: experience, language: language)
                    if experience.isSampleData {
                        SampleDataBadge(L10n.text(.sampleBadge, language))
                    }
                }
                .padding(NLMetrics.pagePadding)
            }
        }
        .background(Color.nlSand.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .bottom) { bookingBar }
    }

    // MARK: Sections

    private var gallery: some View {
        TabView {
            ForEach(experience.allImages, id: \.self) { name in
                PhotoView(name: name, caption: experience.title[language])
            }
        }
        .tabViewStyle(.page)
        .frame(height: 420)
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(experience.title[language])
                .font(.nlTitle)
                .foregroundStyle(Color.nlDeep)
            Text(experience.summary[language])
                .font(.body)
                .foregroundStyle(Color.nlDeep.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var facts: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            if let travel = experience.travel(from: baseCity) {
                FactTile(
                    icon: "tram.fill",
                    title: L10n.text(.detailTravel, language),
                    value: L10n.travel(from: travel.city, minutes: travel.minutes, language)
                )
            }
            FactTile(
                icon: "clock.fill",
                title: L10n.name(experience.length, language),
                value: L10n.format(.detailDuration, language, hoursText)
            )
            FactTile(
                icon: "figure.pool.swim",
                title: L10n.text(.detailSwim, language),
                value: L10n.name(experience.swimLevel, language)
            )
            FactTile(
                icon: "sun.max.fill",
                title: L10n.text(.detailSeason, language),
                value: L10n.season(experience.bestMonths, language)
            )
            if experience.minAge > 0 {
                FactTile(
                    icon: "person.2.fill",
                    title: L10n.text(.bookingGuests, language),
                    value: L10n.format(.detailMinAge, language, experience.minAge)
                )
            }
        }
    }

    private var hoursText: String {
        experience.durationHours.formatted(.number.precision(.fractionLength(0...1)))
    }

    private var itinerary: some View {
        VStack(alignment: .leading, spacing: 12) {
            NLSectionTitle(L10n.text(.detailWhatYoullDo, language))
            NLCard {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(experience.itinerary.enumerated()), id: \.offset) { _, step in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(step.time)
                                .font(.subheadline.monospacedDigit().weight(.semibold))
                                .foregroundStyle(Color.nlTeal)
                                .frame(width: 52, alignment: .leading)
                            Text(step.text[language])
                                .font(.subheadline)
                                .foregroundStyle(Color.nlDeep)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private func listCard(_ title: String, items: [LocalizedText], icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            NLSectionTitle(title)
            NLCard {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                        NLBulletRow(item[language], systemImage: icon)
                    }
                }
            }
        }
    }

    private var whereItIs: some View {
        VStack(alignment: .leading, spacing: 12) {
            NLSectionTitle(L10n.text(.detailWhere, language))
            NLCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label(experience.place[language], systemImage: "mappin.and.ellipse")
                        .font(.headline)
                        .foregroundStyle(Color.nlDeep)
                    Text(experience.regionHint[language])
                        .font(.subheadline)
                        .foregroundStyle(Color.nlMuted)
                    Divider()
                    Text(L10n.text(.detailMeetingPoint, language))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.nlMuted)
                    Text(experience.meetingPoint[language])
                        .font(.subheadline)
                        .foregroundStyle(Color.nlDeep)
                }
            }
        }
    }

    private var bookingBar: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(Formatting.twd(experience.priceFrom))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.nlDeep)
                Text(L10n.text(.perPerson, language))
                    .font(.caption)
                    .foregroundStyle(Color.nlMuted)
            }
            Spacer()
            Button(L10n.text(.detailBookNow, language)) {
                onBook(experience, prefill)
            }
            .buttonStyle(NLPrimaryButtonStyle())
        }
        .padding(.horizontal, NLMetrics.pagePadding)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }
}

private struct FactTile: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(Color.nlTeal)
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.nlMuted)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.nlDeep)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .topLeading)
        .background(Color.nlCard, in: RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous))
    }
}
