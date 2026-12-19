import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// Confirmation right after paying: everything needed on the day, plus the QR code.
struct TicketView: View {
    let booking: Booking
    let language: AppLanguage
    let onViewTrips: @MainActor () -> Void
    let onDone: @MainActor () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.nlTeal)
                    .padding(.top, 12)

                Text(L10n.text(.ticketBooked, language))
                    .font(.nlTitle)
                    .foregroundStyle(Color.nlDeep)

                NLCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(booking.title[language])
                            .font(.headline)
                            .foregroundStyle(Color.nlDeep)

                        detailRow("calendar", L10n.date(booking.day, template: "yMMMEd", language))
                        detailRow("clock", booking.startTime)
                        detailRow("person.2", L10n.format(.bookingGuestCount, language, booking.guests))
                        detailRow("mappin.and.ellipse", booking.meetingPoint[language])
                        detailRow("creditcard", Formatting.twd(booking.totalPrice))

                        if let summary = booking.policySummary {
                            BookingPolicySummary(summary: summary, language: language)
                        }

                        Divider()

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

                if booking.isDemo {
                    SampleDataBadge(L10n.text(.bookingDemoNote, language))
                }

                Button(L10n.text(.ticketGoTrips, language)) { onViewTrips() }
                    .buttonStyle(NLPrimaryButtonStyle(fullWidth: true))

                Button(L10n.text(.done, language)) { onDone() }
                    .buttonStyle(NLSecondaryButtonStyle())
            }
            .padding(NLMetrics.pagePadding)
        }
    }

    private func detailRow(_ icon: String, _ text: String) -> some View {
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
