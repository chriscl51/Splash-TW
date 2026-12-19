import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// The ticket for one booking, plus change-date and cancel.
struct TripDetailView: View {
    @Environment(BookingStore.self) private var store
    @Environment(\.appLanguage) private var language
    @Environment(\.appServices) private var services

    let bookingID: UUID

    @State private var showReschedule = false
    @State private var confirmCancel = false

    var body: some View {
        Group {
            if let booking = store.booking(id: bookingID) {
                content(booking)
            } else {
                ContentUnavailableView(L10n.text(.tripsEmptyTitle, language), systemImage: "ticket")
            }
        }
        .background(Color.nlSand.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ booking: Booking) -> some View {
        let isActive = booking.isUpcoming()

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PhotoView(name: booking.heroImage, caption: booking.title[language])
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: NLMetrics.cornerRadius, style: .continuous))

                Text(booking.title[language])
                    .font(.nlTitle)
                    .foregroundStyle(Color.nlDeep)

                if booking.status == .cancelled {
                    NLChip(L10n.text(.tripsCancelled, language), systemImage: "xmark.circle")
                }

                NLCard {
                    VStack(alignment: .leading, spacing: 12) {
                        row("calendar", L10n.date(booking.day, template: "yMMMEd", language))
                        row("clock", booking.startTime)
                        row("person.2", L10n.format(.bookingGuestCount, language, booking.guests))
                        row("mappin.and.ellipse", booking.meetingPoint[language])
                        if let summary = booking.policySummary {
                            if let deadline = summary.freeCancellationUntil {
                                row("calendar.badge.checkmark", L10n.format(.policyFreeCancellationUntil, language, L10n.date(deadline, template: "yMMMd", language)))
                            }
                            if let weatherNote = summary.weatherNote {
                                row("cloud.sun", L10n.format(.policyWeather, language, weatherNote[language]))
                            }
                        }
                    }
                }

                if isActive {
                    NLCard {
                        VStack(spacing: 8) {
                            QRCodeView(text: booking.ticketCode)
                                .frame(width: 200, height: 200)
                            Text(booking.ticketCode)
                                .font(.headline.monospaced())
                                .foregroundStyle(Color.nlDeep)
                            Text(L10n.text(.ticketShowCode, language))
                                .font(.caption)
                                .foregroundStyle(Color.nlMuted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                if !booking.bring.isEmpty {
                    NLSectionTitle(L10n.text(.detailBring, language))
                    NLCard {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(booking.bring.enumerated()), id: \.offset) { _, item in
                                NLBulletRow(item[language], systemImage: "bag.fill")
                            }
                        }
                    }
                }

                if isActive {
                    Label(L10n.text(.tripReminderNote, language), systemImage: "bell.badge")
                        .font(.footnote)
                        .foregroundStyle(Color.nlMuted)

                    Button(L10n.text(.tripReschedule, language)) { showReschedule = true }
                        .buttonStyle(NLSecondaryButtonStyle())

                    Button(L10n.text(.tripCancel, language)) { confirmCancel = true }
                        .buttonStyle(NLSecondaryButtonStyle(tint: .nlCoral))
                }
            }
            .padding(NLMetrics.pagePadding)
        }
        .sheet(isPresented: $showReschedule) {
            RescheduleView(booking: booking)
                .environment(store)
                .environment(\.appLanguage, language)
                .environment(\.appServices, services)
        }
        .confirmationDialog(
            L10n.text(.tripCancelConfirm, language),
            isPresented: $confirmCancel,
            titleVisibility: .visible
        ) {
            Button(L10n.text(.tripCancel, language), role: .destructive) {
                Task { await store.cancel(id: booking.id) }
            }
            Button(L10n.text(.tripKeep, language), role: .cancel) {}
        }
    }

    private func row(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(Color.nlTeal)
                .frame(width: 22)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Color.nlDeep)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
