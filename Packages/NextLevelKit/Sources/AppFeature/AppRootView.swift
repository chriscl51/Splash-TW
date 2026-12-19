import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment
import FeatureDiscover
import FeatureVibeMatch
import FeatureExperience
import FeatureBooking
import FeatureTrips
import FeatureProfile

/// Composition root. Feature modules never import each other; they hand control
/// back through closures, and this view decides where to go next.
@MainActor
public struct AppRootView: View {
    enum Tab: Hashable {
        case discover, match, trips, profile
    }

    @AppStorage("nl.language") private var languageRaw: String = AppLanguage.systemDefault.rawValue
    @AppStorage("nl.baseCity") private var baseCityRaw: String = BaseCity.taipei.rawValue
    /// Opt-in for holiday icons. Off until the visitor says yes (prompt or Profile toggle).
    @AppStorage("nl.seasonalIcons") private var seasonalIconsEnabled = false
    /// The season the visitor was last asked about, so the prompt shows once per season.
    @AppStorage("nl.seasonalPromptedKey") private var seasonalPromptedKey = ""

    @Environment(\.scenePhase) private var scenePhase
    @State private var seasonalPrompt: SeasonalIcon?

    @State private var store: BookingStore
    @State private var filterStore = FilterStore()
    @State private var availability: AvailabilityStore
    @State private var selectedTab: Tab = .discover
    @State private var discoverPath: [DiscoverRoute] = []
    @State private var matchPath: [Experience] = []
    @State private var tripsPath = NavigationPath()
    @State private var bookingTarget: BookingTarget?
    @State private var router = AppRouter.shared

    private let services: AppServices

    public init(services: AppServices) {
        self.services = services
        _store = State(initialValue: BookingStore(
            persistence: services.bookingPersistence,
            reminders: services.reminders
        ))
        _availability = State(initialValue: AvailabilityStore(service: services.availability))
    }

    private var language: AppLanguage {
        AppLanguage(rawValue: languageRaw) ?? .en
    }

    private var baseCity: BaseCity {
        BaseCity(rawValue: baseCityRaw) ?? .taipei
    }

    public var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack(path: $discoverPath) {
                DiscoverView(
                    onSelect: { discoverPath.append(DiscoverRoute(experience: $0, prefill: $1)) },
                    onMatchVibe: { selectedTab = .match }
                )
                .navigationDestination(for: DiscoverRoute.self) { route in
                    ExperienceDetailView(experience: route.experience, prefill: route.prefill) {
                        bookingTarget = BookingTarget(experience: $0, prefill: $1)
                    }
                }
            }
            .tabItem { Label(L10n.text(.tabDiscover, language), systemImage: "water.waves") }
            .tag(Tab.discover)

            NavigationStack(path: $matchPath) {
                VibeMatchView(onSelect: { matchPath.append($0) })
                    .navigationDestination(for: Experience.self) { experience in
                        ExperienceDetailView(experience: experience) {
                            bookingTarget = BookingTarget(experience: $0, prefill: $1)
                        }
                    }
            }
            .tabItem { Label(L10n.text(.tabMatch, language), systemImage: "sparkles") }
            .tag(Tab.match)

            NavigationStack(path: $tripsPath) {
                TripsView(onExplore: { selectedTab = .discover })
            }
            .tabItem { Label(L10n.text(.tabTrips, language), systemImage: "ticket.fill") }
            .tag(Tab.trips)

            NavigationStack {
                ProfileView(
                    language: Binding(
                        get: { language },
                        set: { languageRaw = $0.rawValue }
                    ),
                    baseCity: Binding(
                        get: { baseCity },
                        set: { baseCityRaw = $0.rawValue }
                    ),
                    seasonalIcons: $seasonalIconsEnabled
                )
            }
            .tabItem { Label(L10n.text(.tabProfile, language), systemImage: "person.crop.circle") }
            .tag(Tab.profile)
        }
        .tint(Color.nlTeal)
        .sheet(item: $bookingTarget) { target in
            BookingView(experience: target.experience, prefill: target.prefill) {
                bookingTarget = nil
                tripsPath = NavigationPath()
                selectedTab = .trips
            }
            .modifier(sharedEnvironment)
        }
        .modifier(sharedEnvironment)
        .task { await store.load() }
        // Siri or Spotlight asked to open an experience (also handles a request made before launch).
        .onChange(of: router.pendingExperience?.id, initial: true) { _, _ in
            openPendingExperience()
        }
        // Holiday icon: check each time the app comes to the foreground.
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            Task { await checkSeasonalIcon() }
        }
        // Profile toggle: apply or undo right away.
        .onChange(of: seasonalIconsEnabled) { _, enabled in
            Task { await AppIconController.applySeason(enabled: enabled) }
        }
        .alert(
            L10n.text(.seasonalPromptTitle, language),
            isPresented: Binding(
                get: { seasonalPrompt != nil },
                set: { if !$0 { seasonalPrompt = nil } }
            )
        ) {
            Button(L10n.text(.seasonalPromptYes, language)) {
                markSeasonalPromptShown()
                seasonalIconsEnabled = true
            }
            Button(L10n.text(.seasonalPromptNo, language), role: .cancel) {
                markSeasonalPromptShown()
            }
        } message: {
            Text(L10n.text(.seasonalPromptBody, language))
        }
    }

    /// In season: switch if the visitor already opted in, otherwise ask once per season.
    /// Out of season: switch back to the main icon.
    private func checkSeasonalIcon() async {
        let now = Date()
        if let season = SeasonalIcon.active(on: now),
           !seasonalIconsEnabled,
           AppIconController.supportsAlternateIcons,
           seasonalPromptedKey != season.seasonKey(for: now) {
            seasonalPrompt = season
            return
        }
        await AppIconController.applySeason(enabled: seasonalIconsEnabled, now: now)
    }

    private func markSeasonalPromptShown() {
        if let season = seasonalPrompt ?? SeasonalIcon.active(on: Date()) {
            seasonalPromptedKey = season.seasonKey(for: Date())
        }
        seasonalPrompt = nil
    }

    private func openPendingExperience() {
        guard let experience = router.pendingExperience else { return }
        router.pendingExperience = nil
        bookingTarget = nil
        selectedTab = .discover
        // Siri and Spotlight carry no filter choices, so booking starts from its defaults.
        discoverPath = [DiscoverRoute(experience: experience, prefill: .empty)]
    }

    private var sharedEnvironment: SharedEnvironment {
        SharedEnvironment(
            services: services,
            store: store,
            filterStore: filterStore,
            availability: availability,
            language: language,
            baseCity: baseCity
        )
    }
}

/// A Discover card opened with the choices made while browsing.
private struct DiscoverRoute: Hashable {
    let experience: Experience
    let prefill: BookingPrefill
}

/// What the booking sheet opens with.
private struct BookingTarget: Identifiable {
    let experience: Experience
    let prefill: BookingPrefill

    var id: String { experience.id }
}

/// Applied to the root and to every sheet so presented screens always see the same values.
private struct SharedEnvironment: ViewModifier {
    let services: AppServices
    let store: BookingStore
    let filterStore: FilterStore
    let availability: AvailabilityStore
    let language: AppLanguage
    let baseCity: BaseCity

    func body(content: Content) -> some View {
        content
            .environment(\.appServices, services)
            .environment(\.appLanguage, language)
            .environment(\.baseCity, baseCity)
            .environment(store)
            .environment(filterStore)
            .environment(availability)
            .environment(\.locale, language.locale)
            // Chinese gets `_zh` photos when they exist; every other language uses the regular (English) photo.
            .environment(\.photoLanguageSuffix, language == .zh ? "zh" : nil)
    }
}

#Preview {
    AppRootView(services: .preview)
}
