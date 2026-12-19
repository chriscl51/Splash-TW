import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// "Next: Tomorrow 08:30 · 3 left", "Fully booked for your dates", or nothing while loading.
struct FeedSlotLine: View {
    let line: CardSlotLine
    let now: Date
    let language: AppLanguage
    let minGuestsToRun: Int

    var body: some View {
        switch line {
        case .hidden:
            EmptyView()
        case .next(let slot, let isLow):
            HStack(spacing: 6) {
                Label(L10n.nextSlot(slot, now: now, language), systemImage: "calendar.badge.clock")
                Text(L10n.seatsLeft(slot.remaining, language))
                    .padding(.horizontal, isLow ? 8 : 0)
                    .padding(.vertical, isLow ? 2 : 0)
                    .background {
                        if isLow { Capsule().fill(Color.nlTeal) }
                    }
                GroupStatusLabel(slot: slot, minGuestsToRun: minGuestsToRun, language: language)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .transition(.opacity)
        case .fullyBooked:
            Label(L10n.text(.slotFullyBooked, language), systemImage: "calendar.badge.exclamationmark")
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .transition(.opacity)
        }
    }
}

private struct GroupStatusLabel: View {
    let slot: Slot
    let minGuestsToRun: Int
    let language: AppLanguage

    var body: some View {
        switch SlotGroupStatus.make(slot: slot, minGuestsToRun: minGuestsToRun) {
        case .confirmed:
            Text(L10n.text(.slotConfirmed, language))
        case .needsMore(let count):
            Text(L10n.format(.slotNeedsMore, language, count))
        }
    }
}
