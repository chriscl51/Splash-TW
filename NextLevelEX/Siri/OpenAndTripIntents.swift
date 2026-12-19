import AppIntents
import AppFeature

/// Opens an experience's detail page (from Siri results or Spotlight).
/// Booking itself always happens in the app, where the visitor confirms payment.
struct OpenExperienceIntent: OpenIntent {
    static let title: LocalizedStringResource = "Open water experience"
    static let description = IntentDescription("Opens the experience in the app so you can see the day and book it.")

    @Parameter(title: "Experience")
    var target: ExperienceEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        if let experience = try await AppServices.live.experiences.experience(id: target.id) {
            AppRouter.shared.open(experience)
        }
        return .result()
    }
}

/// "When and where is my next trip?"
struct NextTripIntent: AppIntent {
    static let title: LocalizedStringResource = "Show my next water trip"
    static let description = IntentDescription("Tells you the date, start time and meeting point of your next booked experience.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let language = SiriContext.language
        let bookings = (try? await AppServices.live.bookingPersistence.load()) ?? []
        let next = bookings
            .filter { $0.isUpcoming() }
            .min { $0.startDate < $1.startDate }

        guard let next else {
            return .result(dialog: "\(SiriText.noTrips(language))")
        }
        let text = SiriText.nextTrip(
            title: next.title[language],
            date: L10n.date(next.day, template: "MMMEd", language),
            time: next.startTime,
            meetingPoint: next.meetingPoint[language],
            language
        )
        return .result(dialog: "\(text)")
    }
}

/// What Siri says, in the four app languages.
enum SiriText {
    static func found(_ count: Int, _ language: AppLanguage) -> String {
        switch language {
        case .en: return count == 1 ? "Here's one water experience for you." : "Here are \(count) water experiences for you."
        case .zh: return "幫你找到 \(count) 個玩水體驗。"
        case .ja: return "あなたにぴったりの水遊び体験が\(count)件見つかりました。"
        case .ko: return "딱 맞는 물놀이 체험 \(count)개를 찾았어요."
        }
    }

    static func noMatch(_ language: AppLanguage) -> String {
        switch language {
        case .en: return "I couldn't find a match. Try a different mood or time."
        case .zh: return "沒有找到符合的體驗，換個感覺或時間試試看。"
        case .ja: return "条件に合う体験が見つかりませんでした。気分や時間を変えてみてください。"
        case .ko: return "맞는 체험을 찾지 못했어요. 분위기나 시간을 바꿔 보세요."
        }
    }

    static func noTrips(_ language: AppLanguage) -> String {
        switch language {
        case .en: return "You don't have any upcoming trips yet."
        case .zh: return "你目前沒有即將出發的行程。"
        case .ja: return "予定されている体験はまだありません。"
        case .ko: return "아직 예정된 여행이 없어요."
        }
    }

    static func nextTrip(title: String, date: String, time: String, meetingPoint: String, _ language: AppLanguage) -> String {
        switch language {
        case .en: return "\(title) on \(date) at \(time). Meet at \(meetingPoint)."
        case .zh: return "\(title)：\(date) \(time) 開始，集合地點是\(meetingPoint)。"
        case .ja: return "\(title)は\(date) \(time)開始です。集合場所は\(meetingPoint)です。"
        case .ko: return "\(title)은(는) \(date) \(time)에 시작해요. 집결지는 \(meetingPoint)예요."
        }
    }
}
