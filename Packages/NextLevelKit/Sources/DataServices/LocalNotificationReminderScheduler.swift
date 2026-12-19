import Foundation
import CoreModels
import AppStrings
#if canImport(UserNotifications)
import UserNotifications

/// Two local notifications per booking: the evening before (19:00 Taipei time)
/// and two hours before the start time.
public struct LocalNotificationReminderScheduler: ReminderScheduling {
    public init() {}

    public func schedule(for booking: Booking, language: AppLanguage) async {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return }

        await cancel(for: booking.id)

        let calendar = TaipeiTime.calendar
        let title = booking.title[language]
        let now = Date()

        if let dayBefore = calendar.date(byAdding: .day, value: -1, to: booking.day) {
            let fireDate = TaipeiTime.date(on: dayBefore, at: "19:00")
            if fireDate > now {
                let content = UNMutableNotificationContent()
                content.title = L10n.format(.notifDayBeforeTitle, language, title)
                content.body = L10n.format(.notifDayBeforeBody, language, booking.startTime, booking.meetingPoint[language])
                content.sound = .default
                await add(content, at: fireDate, id: identifier(booking.id, "daybefore"), calendar: calendar, center: center)
            }
        }

        let dayOf = booking.startDate.addingTimeInterval(-2 * 60 * 60)
        if dayOf > now {
            let content = UNMutableNotificationContent()
            content.title = L10n.text(.notifDayOfTitle, language)
            content.body = L10n.format(.notifDayOfBody, language, title, booking.startTime)
            content.sound = .default
            await add(content, at: dayOf, id: identifier(booking.id, "dayof"), calendar: calendar, center: center)
        }
    }

    public func cancel(for bookingID: UUID) async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [identifier(bookingID, "daybefore"), identifier(bookingID, "dayof")]
        )
    }

    private func identifier(_ id: UUID, _ kind: String) -> String {
        "booking-\(id.uuidString)-\(kind)"
    }

    private func add(
        _ content: UNMutableNotificationContent,
        at date: Date,
        id: String,
        calendar: Calendar,
        center: UNUserNotificationCenter
    ) async {
        // Only the fields the trigger should match; `calendar` is already in Taipei time.
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        components.timeZone = TaipeiTime.timeZone
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await center.add(request)
    }
}
#endif
