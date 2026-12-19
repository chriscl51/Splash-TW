import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// Step 1 of the flow: full-screen photo cards, one per experience.
/// Swipe up for the next; tap to see the day and book.
public struct DiscoverView: View {
    @Environment(\.appServices) private var services
    @Environment(\.appLanguage) private var language
    @Environment(\.baseCity) private var baseCity
    @Environment(\.scenePhase) private var scenePhase
    @Environment(FilterStore.self) private var filterStore
    @Environment(AvailabilityStore.self) private var availability

    @State private var experiences: [Experience] = []
    @State private var isLoading = true
    @State private var loadFailed = false
    @State private var showFilters = false
    @State private var showDatePicker = false
    /// Refreshed when the app comes back to the foreground, so "Tomorrow",
    /// hidden presets and seasons stay right after midnight.
    @State private var now = Date()
    /// The card on screen; reset to the first card when the filter changes.
    @State private var scrolledID: String?

    private let onSelect: @MainActor (Experience, BookingPrefill) -> Void
    private let onMatchVibe: @MainActor () -> Void

    public init(
        onSelect: @escaping @MainActor (Experience, BookingPrefill) -> Void,
        onMatchVibe: @escaping @MainActor () -> Void
    ) {
        self.onSelect = onSelect
        self.onMatchVibe = onMatchVibe
    }

    private var filter: Binding<ExperienceFilter> {
        Bindable(filterStore).filter
    }

    public var body: some View {
        // Computed once per render and passed down.
        let current = filterStore.filter
        let visible = visibleExperiences(filter: current, now: now)
        let request = AvailabilityStore.Request(
            experiences: current.apply(to: experiences, baseCity: baseCity, now: now),
            filter: current,
            now: now
        )

        ZStack(alignment: .top) {
            Color.nlDeep.ignoresSafeArea()
            content(visible: visible, filter: current)
            if NLSeason.isChristmas {
                SnowfallView(flakeCount: 45, opacity: 0.7)
                    .ignoresSafeArea()
            }
            VStack(spacing: 0) {
                if NLSeason.isChristmas {
                    NLGarland()
                        .padding(.horizontal, NLMetrics.pagePadding)
                }
                header(activeCount: current.activeCount)
                QuickFilterBar(filter: filter, language: language, now: now) {
                    showDatePicker = true
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showFilters) {
            FilterSheet(
                filter: filter,
                experiences: experiences,
                unavailableIDs: availability.unavailableIDs,
                baseCity: baseCity,
                language: language,
                now: now
            )
        }
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(filter: filter, language: language, now: now)
        }
        .task { await load() }
        // A new request (filter, visible list or day) cancels the previous load.
        .task(id: request) { await availability.refresh(request) }
        .onChange(of: current) { _, newFilter in
            filterStore.save()
            scrolledID = visibleExperiences(filter: newFilter, now: now).first?.id
        }
        // Availability can hide the card on screen; never leave a stale page behind.
        .onChange(of: visible.map(\.id)) { _, ids in
            if let scrolledID, !ids.contains(scrolledID) {
                self.scrolledID = ids.first
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { now = Date() }
        }
    }

    private func visibleExperiences(filter: ExperienceFilter, now: Date) -> [Experience] {
        ExperienceSearch.results(
            experiences: experiences,
            filter: filter,
            baseCity: baseCity,
            now: now,
            nextAvailable: availability.nextAvailableDates,
            unavailableIDs: availability.unavailableIDs
        )
    }

    @ViewBuilder
    private func content(visible: [Experience], filter: ExperienceFilter) -> some View {
        if isLoading {
            ProgressView()
                .tint(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if loadFailed {
            messageView(
                title: L10n.text(.loadFailed, language),
                detail: nil,
                buttonTitle: L10n.text(.retry, language)
            ) {
                Task { await load() }
            }
        } else if visible.isEmpty {
            emptyState(filter: filter)
        } else {
            feed(visible: visible, filter: filter)
        }
    }

    // MARK: Feed

    private func feed(visible: [Experience], filter: ExperienceFilter) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 0) {
                ForEach(visible) { experience in
                    card(for: experience, filter: filter)
                        .containerRelativeFrame([.horizontal, .vertical])
                }
            }
            .scrollTargetLayout()
        }
        // Snap to each card rather than to fixed pages: page-size paging drifts when the
        // card height and the scroll view's height differ slightly, and then skips cards.
        .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
        .scrollPosition(id: $scrolledID)
        .ignoresSafeArea(edges: .top)
    }

    private func card(for experience: Experience, filter: ExperienceFilter) -> some View {
        let season = ExperienceSearch.seasonStatus(for: experience, filter: filter, now: now)
        let status = availability.status(for: experience.id)
        return ExperienceFeedCard(
            experience: experience,
            seasonStatus: season,
            slotLine: SlotSummary.cardLine(status: status, season: season),
            now: now,
            language: language,
            baseCity: baseCity
        ) {
            onSelect(experience, BookingPrefill.make(from: filter, nextSlot: status.slot))
        }
    }

    // MARK: Header

    private func header(activeCount: Int) -> some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                if NLSeason.isChristmas {
                    Image(systemName: "snowflake")
                        .foregroundStyle(Color(hex: 0x3ED3CB))
                        .accessibilityHidden(true)
                }
                // Follows the Display Name set in Xcode.
                Text(verbatim: AppInfo.displayName)
                    .foregroundStyle(.white)
            }
            .font(.system(.title3, design: .rounded).weight(.heavy))

            Spacer()

            Button {
                onMatchVibe()
            } label: {
                Label(L10n.text(.discoverMatchVibe, language), systemImage: "sparkles")
                    .labelStyle(.titleAndIcon)
            }
            .buttonStyle(HeaderButtonStyle())

            Button {
                showFilters = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .overlay(alignment: .topTrailing) {
                        if activeCount > 0 {
                            Text("\(activeCount)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color.nlDeep)
                                .padding(4)
                                .background(Color.nlSun, in: Circle())
                                .offset(x: 10, y: -10)
                        }
                    }
            }
            .buttonStyle(HeaderButtonStyle())
            .accessibilityLabel(L10n.text(.discoverFilters, language))
        }
        .padding(.horizontal, NLMetrics.pagePadding)
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    // MARK: Messages

    private func emptyState(filter: ExperienceFilter) -> some View {
        let suggestion = ExperienceSearch.suggestion(
            experiences: experiences,
            filter: filter,
            baseCity: baseCity,
            now: now,
            unavailableIDs: availability.unavailableIDs
        )
        return DiscoverEmptyState(
            language: language,
            suggestionText: suggestion.map {
                L10n.removalSuggestion(
                    L10n.criterionLabel($0.criterion, in: filter, baseCity: baseCity, language),
                    count: $0.resultCount,
                    language
                )
            },
            onApplySuggestion: {
                if let suggestion { filterStore.filter = filter.removing(suggestion.criterion) }
            },
            onReset: { filterStore.reset() }
        )
    }

    private func messageView(
        title: String,
        detail: String?,
        buttonTitle: String,
        action: @escaping @MainActor () -> Void
    ) -> some View {
        VStack(spacing: 14) {
            Image(systemName: NLSeason.isChristmas ? "snowflake" : "water.waves")
                .font(.system(size: 44))
                .foregroundStyle(NLSeason.isChristmas ? Color(hex: 0x3ED3CB) : Color.nlTeal)
            Text(title)
                .font(.nlTitle)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            if let detail {
                Text(detail)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            Button(buttonTitle) { action() }
                .buttonStyle(NLPrimaryButtonStyle())
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Loading

    private func load() async {
        isLoading = experiences.isEmpty
        loadFailed = false
        do {
            experiences = try await services.experiences.allExperiences()
        } catch {
            loadFailed = true
        }
        isLoading = false
    }
}

private struct HeaderButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(.white.opacity(NLSeason.isChristmas ? 0.35 : 0), lineWidth: 1))
            .environment(\.colorScheme, .dark)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
