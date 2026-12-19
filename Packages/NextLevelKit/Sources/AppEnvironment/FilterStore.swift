import Foundation
import Observation
import CoreModels

/// Remembers the Discover filter between launches as JSON in UserDefaults.
/// Screens read it from the environment and call `save()` when the filter changes.
@MainActor
@Observable
public final class FilterStore {
    /// Versioned so a future, incompatible filter format starts fresh instead of failing.
    public static let storageKey = "nl.discoverFilter.v1"

    public var filter: ExperienceFilter

    private let defaults: UserDefaults

    /// Loads the saved filter, normalised for `now` (clamped party size, no expired
    /// or hidden date choice). Missing or undecodable data gives the default filter.
    public init(defaults: UserDefaults = .standard, now: Date = Date()) {
        self.defaults = defaults
        self.filter = Self.load(from: defaults, now: now)
    }

    /// Writes the current filter. The default filter removes the saved entry,
    /// so "Reset" and "Clear filters" also clear what's stored.
    public func save() {
        guard filter != ExperienceFilter() else {
            defaults.removeObject(forKey: Self.storageKey)
            return
        }
        guard let data = try? JSONEncoder().encode(filter) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    public func reset() {
        filter = ExperienceFilter()
        save()
    }

    private static func load(from defaults: UserDefaults, now: Date) -> ExperienceFilter {
        guard let data = defaults.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode(ExperienceFilter.self, from: data) else {
            return ExperienceFilter()
        }
        return saved.normalized(now: now)
    }
}
