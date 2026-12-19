import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// One screen from "I want this" to a ticket: date → time → guests → pay.
public struct BookingView: View {
    @Environment(\.appServices) private var services
    @Environment(\.appLanguage) private var language
    @Environment(BookingStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let experience: Experience
    private let prefill: BookingPrefill
    private let onViewTrips: @MainActor () -> Void

    @State private var slots: [Slot] = []
    @State private var isLoading = true
    @State private var selectedDay: Date?
    @State private var selectedSlotID: String?
    @State private var guests = 2
    @State private var phase: Phase = .choosing

    enum Phase: Equatable {
        case choosing
        case paying
        case failed
        case done(Booking)
    }

    public init(
        experience: Experience,
        prefill: BookingPrefill = .empty,
        onViewTrips: @escaping @MainActor () -> Void
    ) {
        self.experience = experience
        self.prefill = prefill
        self.onViewTrips = onViewTrips
    }

    public var body: some View {
        NavigationStack {
            Group {
                if case .done(let booking) = phase {
                    TicketView(
                        booking: booking,
                        language: language,
                        onViewTrips: {
                            dismiss()
                            onViewTrips()
                        },
                        onDone: { dismiss() }
                    )
                } else {
                    form
                }
            }
            .background(Color.nlSand.ignoresSafeArea())
            .navigationTitle(L10n.text(.bookingTitle, language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.text(.close, language)) { dismiss() }
                }
            }
        }
        .tint(Color.nlTeal)
        .interactiveDismissDisabled(phase == .paying)
        .task { await loadSlots() }
    }

    // MARK: Derived values

    private var days: [Date] {
        var seen = Set<Date>()
        return slots.compactMap { slot in
            seen.insert(slot.day).inserted ? slot.day : nil
        }
    }

    private func slotsOn(_ day: Date) -> [Slot] {
        slots.filter { $0.day == day }
    }

    private var selectedSlot: Slot? {
        slots.first { $0.id == selectedSlotID }
    }

    private var maxGuests: Int {
        max(1, min(8, selectedSlot?.remaining ?? 8))
    }

    private var total: Int {
        Pricing.total(unitPrice: experience.priceFrom, guests: guests)
    }

    // MARK: Form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                if isLoading {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(L10n.text(.bookingLoading, language))
                            .foregroundStyle(Color.nlMuted)
                    }
                } else if days.isEmpty {
                    NLCard {
                        Text(L10n.text(.bookingNoDates, language))
                            .foregroundStyle(Color.nlDeep)
                    }
                } else {
                    dateSection
                    timeSection
                    guestsSection
                }

                if phase == .failed {
                    Label(L10n.text(.bookingFailed, language), systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.nlCoral)
                }

                Text(L10n.text(.bookingDemoNote, language))
                    .font(.caption)
                    .foregroundStyle(Color.nlMuted)
            }
            .padding(NLMetrics.pagePadding)
        }
        .safeAreaInset(edge: .bottom) { payBar }
    }

    private var header: some View {
        HStack(spacing: 14) {
            PhotoView(name: experience.heroImage, caption: experience.title[language])
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(experience.title[language])
                    .font(.headline)
                    .foregroundStyle(Color.nlDeep)
                    .lineLimit(2)
                Text(L10n.priceFrom(experience.priceFrom, language) + " · " + L10n.text(.perPerson, language))
                    .font(.caption)
                    .foregroundStyle(Color.nlMuted)
            }
        }
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            NLSectionTitle(L10n.text(.bookingDate, language))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(days, id: \.self) { day in
                        dayPill(day)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func dayPill(_ day: Date) -> some View {
        let daySlots = slotsOn(day)
        let seats = daySlots.reduce(0) { $0 + $1.remaining }
        let soldOut = seats == 0
        let isSelected = selectedDay == day

        return Button {
            select(day: day)
        } label: {
            VStack(spacing: 4) {
                Text(L10n.date(day, template: "EEE", language))
                    .font(.caption.weight(.semibold))
                Text(L10n.date(day, template: "d", language))
                    .font(.title3.weight(.bold))
                Text(L10n.date(day, template: "MMM", language))
                    .font(.caption2)
                Text(soldOut ? L10n.text(.bookingSoldOut, language) : L10n.format(.bookingSeatsLeft, language, seats))
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: 70, height: 104)
            .foregroundStyle(isSelected ? Color.white : (soldOut ? Color.nlMuted : Color.nlDeep))
            .background(
                isSelected ? Color.nlTeal : Color.nlCard,
                in: RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous)
            )
            .opacity(soldOut ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .disabled(soldOut || phase == .paying)
    }

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            NLSectionTitle(L10n.text(.bookingTime, language))
            if let selectedDay {
                HStack(spacing: 10) {
                    ForEach(slotsOn(selectedDay)) { slot in
                        let isSelected = slot.id == selectedSlotID
                        Button {
                            selectedSlotID = slot.id
                            guests = min(guests, max(1, slot.remaining))
                        } label: {
                            VStack(spacing: 2) {
                                Text(slot.startTime)
                                    .font(.headline.monospacedDigit())
                                Text(slot.isSoldOut ? L10n.text(.bookingSoldOut, language) : L10n.format(.bookingSeatsLeft, language, slot.remaining))
                                    .font(.caption2)
                                Text(groupStatusText(for: slot))
                                    .font(.caption2)
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .foregroundStyle(isSelected ? Color.white : Color.nlDeep)
                            .background(
                                isSelected ? Color.nlTeal : Color.nlCard,
                                in: RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous)
                            )
                            .opacity(slot.isSoldOut ? 0.5 : 1)
                        }
                        .buttonStyle(.plain)
                        .disabled(slot.isSoldOut || phase == .paying)
                    }
                }
            }
        }
    }

    private var guestsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            NLSectionTitle(L10n.text(.bookingGuests, language))
            NLCard {
                Stepper(value: $guests, in: 1...maxGuests) {
                    Text(L10n.format(.bookingGuestCount, language, guests))
                        .font(.headline)
                        .foregroundStyle(Color.nlDeep)
                }
                .disabled(phase == .paying)
            }
        }
    }

    private var payBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let selectedDay {
                BookingPolicySummary(
                    summary: PolicySummary.make(for: experience, day: selectedDay),
                    language: language
                )
            }
            HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.text(.bookingTotal, language))
                    .font(.caption)
                    .foregroundStyle(Color.nlMuted)
                Text(Formatting.twd(total))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.nlDeep)
            }
            Spacer()
            Button {
                Task { await pay() }
            } label: {
                if phase == .paying {
                    HStack(spacing: 8) {
                        ProgressView().tint(.white)
                        Text(L10n.text(.bookingProcessing, language))
                    }
                } else {
                    Label(L10n.format(.bookingPay, language, Formatting.twd(total)), systemImage: "creditcard.fill")
                }
            }
            .buttonStyle(NLPrimaryButtonStyle())
            .disabled(selectedSlot == nil || phase == .paying)
            .opacity(selectedSlot == nil ? 0.5 : 1)
            }
        }
        .padding(.horizontal, NLMetrics.pagePadding)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }

    // MARK: Actions

    private func select(day: Date) {
        selectedDay = day
        let firstOpen = slotsOn(day).first { !$0.isSoldOut }
        selectedSlotID = firstOpen?.id
        if let firstOpen {
            guests = min(guests, max(1, firstOpen.remaining))
        }
    }

    private func groupStatusText(for slot: Slot) -> String {
        switch SlotGroupStatus.make(slot: slot, minGuestsToRun: experience.minGuestsToRun) {
        case .confirmed: return L10n.text(.slotConfirmed, language)
        case .needsMore(let count): return L10n.format(.slotNeedsMore, language, count)
        }
    }

    private func loadSlots() async {
        guard slots.isEmpty else { return }
        isLoading = true
        slots = (try? await services.availability.slots(for: experience, from: Date(), days: 21)) ?? []
        isLoading = false
        if let prefilled = prefill.matchingSlot(in: slots) {
            // The departure picked in Discover is still there with enough seats.
            selectedDay = prefilled.day
            selectedSlotID = prefilled.id
            if let wanted = prefill.guests {
                guests = min(wanted, maxGuests)
            }
        } else if let firstOpenDay = days.first(where: { day in slotsOn(day).contains { !$0.isSoldOut } }) {
            select(day: firstOpenDay)
        }
    }

    private func pay() async {
        guard let slot = selectedSlot, phase != .paying else { return }
        phase = .paying
        do {
            let receipt = try await services.payment.pay(amount: total, reference: experience.id)
            let booking = Booking.make(experience: experience, slot: slot, guests: guests, receipt: receipt)
            await store.add(booking, language: language)
            phase = .done(booking)
        } catch {
            phase = .failed
        }
    }
}
