import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// Move a booking to another departure that has enough seats for the whole group.
struct RescheduleView: View {
    @Environment(\.appServices) private var services
    @Environment(\.appLanguage) private var language
    @Environment(BookingStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let booking: Booking

    @State private var options: [Slot] = []
    @State private var selectedID: String?
    @State private var isLoading = true
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if options.isEmpty {
                    ContentUnavailableView(L10n.text(.rescheduleNone, language), systemImage: "calendar.badge.exclamationmark")
                } else {
                    List(options) { slot in
                        Button {
                            selectedID = slot.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.date(slot.day, template: "yMMMEd", language))
                                        .foregroundStyle(Color.nlDeep)
                                    Text(slot.startTime + " · " + L10n.format(.bookingSeatsLeft, language, slot.remaining))
                                        .font(.caption)
                                        .foregroundStyle(Color.nlMuted)
                                }
                                Spacer()
                                if selectedID == slot.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.nlTeal)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(L10n.text(.rescheduleTitle, language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.text(.close, language)) { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(L10n.text(.rescheduleConfirm, language)) {
                    Task { await save() }
                }
                .buttonStyle(NLPrimaryButtonStyle(fullWidth: true))
                .disabled(selectedID == nil || isSaving)
                .opacity(selectedID == nil ? 0.5 : 1)
                .padding(NLMetrics.pagePadding)
                .background(.regularMaterial)
            }
        }
        .tint(Color.nlTeal)
        .task { await load() }
    }

    private func load() async {
        defer { isLoading = false }
        guard let experience = try? await services.experiences.experience(id: booking.experienceID) else {
            return
        }
        let slots = (try? await services.availability.slots(for: experience, from: Date(), days: 30)) ?? []
        options = slots.filter { slot in
            slot.remaining >= booking.guests
                && !(slot.day == booking.day && slot.startTime == booking.startTime)
        }
    }

    private func save() async {
        guard let slot = options.first(where: { $0.id == selectedID }) else { return }
        isSaving = true
        await store.reschedule(id: booking.id, to: slot, language: language)
        isSaving = false
        dismiss()
    }
}
