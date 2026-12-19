import Foundation

/// Whether an experience runs on the days the visitor cares about. A plain value
/// so the feed card can show it without computing anything.
public enum SeasonStatus: Hashable, Sendable {
    case inSeason
    /// `opensInMonth` is nil when the experience has no season months at all.
    case outOfSeason(opensInMonth: Int?)

    public var isInSeason: Bool {
        self == .inSeason
    }
}
