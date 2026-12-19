import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// Everything the visitor has booked: upcoming first, then past and cancelled.
public struct TripsView: View {
    @Environment(BookingStore.self) private var store
    @Environment(\.appLanguage) private var language

    private let onExplore: @MainActor () -> Void

    public init(onExplore: @escaping @MainActor () -> Void) {
        self.onExplore = onExplore
    }

    public var body: some View {
        Group {
            if store.bookings.isEmpty {
                ContentUnavailableView {
                    Label(L10n.text(.tripsEmptyTitle, language), systemImage: "water.waves")
                } description: {
                    Text(L10n.text(.tripsEmptyBody, language))
                } actions: {
                    Button(L10n.text(.tripsExplore, language)) { onExplore() }
                        .buttonStyle(NLPrimaryButtonStyle())
                }
            } else {
                List {
                    if !store.upcoming.isEmpty {
                        Section {
                            ForEach(store.upcoming) { booking in
                                NavigationLink(value: booking.id) {
                                    TripRow(booking: booking, language: language)
                                }
                            }
                        } header: {
                            Text(L10n.text(.tripsUpcoming, language))
                        }
                    }
                    if !store.past.isEmpty {
                        Section {
                            ForEach(store.past) { booking in
                                NavigationLink(value: booking.id) {
                                    TripRow(booking: booking, language: language)
                                }
                            }
                        } header: {
                            Text(L10n.text(.tripsPast, language))
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .background(Color.nlSand.ignoresSafeArea())
        .navigationTitle(L10n.text(.tripsTitle, language))
        .navigationDestination(for: UUID.self) { id in
            TripDetailView(bookingID: id)
        }
    }
}

private struct TripRow: View {
    let booking: Booking
    let language: AppLanguage

    var body: some View {
        HStack(spacing: 12) {
            PhotoView(name: booking.heroImage, caption: booking.title[language])
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(booking.title[language])
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.nlDeep)
                    .lineLimit(2)
                Text(L10n.date(booking.day, template: "MMMEd", language) + " · " + booking.startTime)
                    .font(.caption)
                    .foregroundStyle(Color.nlMuted)
                HStack(spacing: 6) {
                    Text(L10n.format(.bookingGuestCount, language, booking.guests))
                    if booking.status == .cancelled {
                        Text(L10n.text(.tripsCancelled, language))
                            .foregroundStyle(Color.nlCoral)
                    }
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.nlOcean)
            }
        }
        .padding(.vertical, 4)
    }
}
