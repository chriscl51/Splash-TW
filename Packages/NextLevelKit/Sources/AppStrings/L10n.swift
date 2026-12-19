import Foundation
import CoreModels

/// All interface text in four languages. Content (experience titles etc.) lives in
/// `LocalizedText` on the models; this table is only for the app's own UI.
public enum L10n {
    public enum Key: String, CaseIterable, Sendable {
        // Tabs
        case tabDiscover, tabMatch, tabTrips, tabProfile
        // Discover
        case discoverMatchVibe, discoverFilters, discoverSeeExperience, discoverSeeDetails
        case travelFrom, priceFrom, perPerson
        case emptyFilterTitle, emptyFilterBody, emptyFilterReset
        case emptySuggestionOne, emptySuggestionOther
        case loadFailed, retry
        case seasonOpensIn
        // Filters
        case filterTitle, filterVibe, filterLength, filterWater, filterAny
        case filterReset, filterShowCountOne, filterShowCountOther
        case filterDate, dateThisWeekend, datePick
        case filterBudget, budgetUpTo
        case filterPeople, filterPartySize, partyCountOne, partyCountOther
        case filterKids, ageAdultsOnly, ageUnder12, ageUnder6, ageUnder3
        case filterTimeOfDay, timeEarlyMorning, timeMorning, timeAfternoon, timeEvening
        case filterTravel, travelWithin
        case filterSwim, swimAbilityCannot, swimAbilityBasic, swimAbilityConfident
        case filterSort, sortRecommended, sortPriceLow, sortNearest, sortSoonest
        // Next bookable slot (feed cards)
        case dayToday, dayTomorrow, slotNext, slotFullyBooked
        case slotConfirmed, slotNeedsMore, filterConfirmedDepartures
        // Trait names
        case vibeChill, vibeThrill
        case lengthHalfDay, lengthFullDay
        case waterSea, waterRiver, waterLake, waterHotSpring
        case swimNone, swimBasic, swimConfident
        case cityTaipei, cityTaichung, cityKaohsiung, cityHualien
        // Vibe match
        case matchTitle, matchSubtitle, matchStep, matchResultsTitle, matchResultsBody, matchRestart
        // Experience detail
        case detailWhatYoullDo, detailIncluded, detailBring, detailGoodFor
        case detailSeason, detailAllYear, detailWhere, detailMeetingPoint
        case detailDuration, detailMinAge, detailBookNow, detailTravel, detailSwim
        case policyBeforeBooking, policyFreeCancellationUntil, policyWeather, policyAboutOperator
        case policyRegistration, policyInsurance, policyCertification, policyContact, policyFullDetails, policyRefundTier
        // Booking
        case bookingTitle, bookingDate, bookingTime, bookingGuests, bookingGuestCount
        case bookingTotal, bookingPay, bookingDemoNote, bookingSoldOut, bookingSeatsLeft
        case bookingProcessing, bookingFailed, bookingNoDates, bookingLoading, close
        // Ticket
        case ticketBooked, ticketShowCode, ticketGoTrips, done
        // Trips
        case tripsTitle, tripsUpcoming, tripsPast, tripsEmptyTitle, tripsEmptyBody, tripsExplore
        case tripsCancelled, tripReminderNote, tripReschedule, tripCancel
        case tripCancelConfirm, tripKeep, rescheduleTitle, rescheduleConfirm, rescheduleNone
        // Profile
        case profileTitle, profileLanguage, profileBaseCity, profileBaseCityNote
        case profileAbout, profileSampleNote, profileVersion
        case profileSeasonalIcon, profileSeasonalIconNote
        // Seasonal icon prompt
        case seasonalPromptTitle, seasonalPromptBody, seasonalPromptYes, seasonalPromptNo
        // Shared
        case sampleBadge
        // Notifications
        case notifDayBeforeTitle, notifDayBeforeBody, notifDayOfTitle, notifDayOfBody
    }

    public static func text(_ key: Key, _ language: AppLanguage) -> String {
        guard let entry = table[key] else { return key.rawValue }
        return entry[language] ?? entry[.en] ?? key.rawValue
    }

    /// Format strings use positional arguments (%1$@, %2$@) so each language can
    /// reorder them.
    public static func format(_ key: Key, _ language: AppLanguage, _ arguments: any CVarArg...) -> String {
        String(format: text(key, language), locale: language.locale, arguments: arguments)
    }

    // MARK: - Names for model values

    public static func name(_ vibe: Vibe, _ language: AppLanguage) -> String {
        switch vibe {
        case .chill: return text(.vibeChill, language)
        case .thrill: return text(.vibeThrill, language)
        }
    }

    public static func name(_ length: TripLength, _ language: AppLanguage) -> String {
        switch length {
        case .halfDay: return text(.lengthHalfDay, language)
        case .fullDay: return text(.lengthFullDay, language)
        }
    }

    public static func name(_ water: WaterType, _ language: AppLanguage) -> String {
        switch water {
        case .sea: return text(.waterSea, language)
        case .river: return text(.waterRiver, language)
        case .lake: return text(.waterLake, language)
        case .hotSpring: return text(.waterHotSpring, language)
        }
    }

    public static func name(_ swim: SwimLevel, _ language: AppLanguage) -> String {
        switch swim {
        case .none: return text(.swimNone, language)
        case .basic: return text(.swimBasic, language)
        case .confident: return text(.swimConfident, language)
        }
    }

    public static func name(_ city: BaseCity, _ language: AppLanguage) -> String {
        switch city {
        case .taipei: return text(.cityTaipei, language)
        case .taichung: return text(.cityTaichung, language)
        case .kaohsiung: return text(.cityKaohsiung, language)
        case .hualien: return text(.cityHualien, language)
        }
    }

    // MARK: - Composite text

    /// "1h 30m" / "1 小時 30 分" / "1時間30分" / "1시간 30분"
    public static func duration(minutes: Int, _ language: AppLanguage) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        switch language {
        case .en:
            if hours == 0 { return "\(mins)m" }
            return mins == 0 ? "\(hours)h" : "\(hours)h \(mins)m"
        case .zh:
            if hours == 0 { return "\(mins) 分鐘" }
            return mins == 0 ? "\(hours) 小時" : "\(hours) 小時 \(mins) 分"
        case .ja:
            if hours == 0 { return "\(mins)分" }
            return mins == 0 ? "\(hours)時間" : "\(hours)時間\(mins)分"
        case .ko:
            if hours == 0 { return "\(mins)분" }
            return mins == 0 ? "\(hours)시간" : "\(hours)시간 \(mins)분"
        }
    }

    /// "1h 30m from Taipei"
    public static func travel(from city: BaseCity, minutes: Int, _ language: AppLanguage) -> String {
        format(.travelFrom, language, duration(minutes: minutes, language), name(city, language))
    }

    /// "from NT$1,600"
    public static func priceFrom(_ amount: Int, _ language: AppLanguage) -> String {
        format(.priceFrom, language, Formatting.twd(amount))
    }

    /// "May – Oct", or "All year".
    public static func season(_ months: Set<Int>, _ language: AppLanguage) -> String {
        let valid = months.filter { (1...12).contains($0) }
        if valid.isEmpty || valid.count == 12 { return text(.detailAllYear, language) }

        let formatter = DateFormatter()
        formatter.locale = language.locale
        let names = formatter.shortMonthSymbols ?? []
        guard names.count == 12 else { return text(.detailAllYear, language) }

        func previous(_ month: Int) -> Int { month == 1 ? 12 : month - 1 }
        func next(_ month: Int) -> Int { month == 12 ? 1 : month + 1 }

        // A run starts at a month whose previous month is not included.
        guard let start = valid.sorted().first(where: { !valid.contains(previous($0)) }) else {
            return text(.detailAllYear, language)
        }
        var end = start
        var length = 1
        while valid.contains(next(end)) && length < 12 {
            end = next(end)
            length += 1
        }
        if length == valid.count {
            return "\(names[start - 1]) – \(names[end - 1])"
        }
        // Not one continuous run: list the months.
        return valid.sorted().map { names[$0 - 1] }.joined(separator: ", ")
    }

    /// Date text in the visitor's language, always in Taipei time.
    public static func date(_ date: Date, template: String, _ language: AppLanguage) -> String {
        let formatter = DateFormatter()
        formatter.locale = language.locale
        formatter.timeZone = TaipeiTime.timeZone
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: date)
    }

    // MARK: - Table

    private static func t(_ en: String, _ zh: String, _ ja: String, _ ko: String) -> [AppLanguage: String] {
        [.en: en, .zh: zh, .ja: ja, .ko: ko]
    }

    static let table: [Key: [AppLanguage: String]] = [
        .tabDiscover: t("Discover", "探索", "見つける", "탐색"),
        .tabMatch: t("Match", "配對", "マッチ", "매칭"),
        .tabTrips: t("My Trips", "我的行程", "マイトリップ", "내 여행"),
        .tabProfile: t("Profile", "個人", "プロフィール", "프로필"),

        .discoverMatchVibe: t("Match my vibe", "幫我配對", "気分で選ぶ", "취향 매칭"),
        .discoverFilters: t("Filters", "篩選", "絞り込み", "필터"),
        .discoverSeeExperience: t("See experience", "看看這個體驗", "詳しく見る", "자세히 보기"),
        .discoverSeeDetails: t("See details", "查看詳情", "詳細を見る", "상세 정보 보기"),
        .travelFrom: t("%1$@ from %2$@", "從%2$@出發約 %1$@", "%2$@から約%1$@", "%2$@에서 약 %1$@"),
        .priceFrom: t("from %1$@", "%1$@ 起", "%1$@〜", "%1$@부터"),
        .perPerson: t("per person", "每人", "1名あたり", "1인당"),
        .emptyFilterTitle: t("Nothing matches yet", "目前沒有符合的體驗", "条件に合う体験がありません", "조건에 맞는 체험이 없어요"),
        .emptyFilterBody: t("Try loosening a filter or two.", "試著放寬一兩個篩選條件。", "条件を少しゆるめてみてください。", "필터를 조금 풀어 보세요."),
        .emptyFilterReset: t("Clear filters", "清除篩選", "条件をクリア", "필터 초기화"),
        .emptySuggestionOne: t("Remove \"%1$@\" to see %2$d experience", "移除「%1$@」可看到 %2$d 個體驗", "「%1$@」を外すと%2$d件の体験が見つかります", "'%1$@'을(를) 빼면 체험 %2$d개를 볼 수 있어요"),
        .emptySuggestionOther: t("Remove \"%1$@\" to see %2$d experiences", "移除「%1$@」可看到 %2$d 個體驗", "「%1$@」を外すと%2$d件の体験が見つかります", "'%1$@'을(를) 빼면 체험 %2$d개를 볼 수 있어요"),
        .loadFailed: t("Couldn't load experiences.", "無法載入體驗。", "体験を読み込めませんでした。", "체험을 불러오지 못했어요."),
        .retry: t("Try again", "再試一次", "再試行", "다시 시도"),
        .seasonOpensIn: t("Opens in %1$@", "%1$@開放", "%1$@から開催", "%1$@부터 운영"),

        .filterTitle: t("Filters", "篩選", "絞り込み", "필터"),
        .filterVibe: t("Vibe", "感覺", "気分", "분위기"),
        .filterLength: t("Time", "時間", "所要時間", "시간"),
        .filterWater: t("Water", "水域", "水辺", "물"),
        .filterAny: t("Any", "不限", "指定なし", "전체"),
        .filterReset: t("Reset", "重設", "リセット", "초기화"),
        .filterShowCountOne: t("Show %1$d experience", "顯示 %1$d 個體驗", "%1$d件の体験を見る", "체험 %1$d개 보기"),
        .filterShowCountOther: t("Show %1$d experiences", "顯示 %1$d 個體驗", "%1$d件の体験を見る", "체험 %1$d개 보기"),
        .filterDate: t("Date", "日期", "日程", "날짜"),
        .dateThisWeekend: t("This weekend", "這個週末", "今週末", "이번 주말"),
        .datePick: t("Pick a date", "選擇日期", "日付を選ぶ", "날짜 선택"),
        .filterBudget: t("Budget", "預算", "予算", "예산"),
        .budgetUpTo: t("Up to %1$@", "%1$@ 以內", "%1$@まで", "%1$@ 이하"),
        .filterPeople: t("People", "人數", "人数", "인원"),
        .filterPartySize: t("How many of you", "同行人數", "参加人数", "함께하는 인원"),
        .partyCountOne: t("%1$d person", "%1$d 人", "%1$d名", "%1$d명"),
        .partyCountOther: t("%1$d people", "%1$d 人", "%1$d名", "%1$d명"),
        .filterKids: t("Travelling with kids", "帶小孩同行", "お子さま連れ", "아이와 함께"),
        .ageAdultsOnly: t("No kids", "沒有小孩", "子どもなし", "아이 없음"),
        .ageUnder12: t("Kids under 12", "12 歲以下小孩", "12歳未満の子ども", "12세 미만 아이"),
        .ageUnder6: t("Kids under 6", "6 歲以下小孩", "6歳未満の子ども", "6세 미만 아이"),
        .ageUnder3: t("Kids under 3", "3 歲以下小孩", "3歳未満の子ども", "3세 미만 아이"),
        .filterTimeOfDay: t("Time of day", "出發時段", "時間帯", "시간대"),
        .timeEarlyMorning: t("Early morning", "清晨", "早朝", "이른 아침"),
        .timeMorning: t("Morning", "上午", "午前", "오전"),
        .timeAfternoon: t("Afternoon", "下午", "午後", "오후"),
        .timeEvening: t("Evening", "傍晚", "夕方", "저녁"),
        .filterTravel: t("Travel time", "交通時間", "移動時間", "이동 시간"),
        .travelWithin: t("Within %1$@ of %2$@", "距離%2$@ %1$@內", "%2$@から%1$@以内", "%2$@에서 %1$@ 이내"),
        .filterSwim: t("Swimming", "游泳能力", "泳力", "수영"),
        .swimAbilityCannot: t("Can't swim", "不會游泳", "泳げない", "수영 못 해요"),
        .swimAbilityBasic: t("A little", "會一點", "少し泳げる", "조금 해요"),
        .swimAbilityConfident: t("Confident", "很會游", "自信あり", "자신 있어요"),
        .filterSort: t("Sort", "排序", "並べ替え", "정렬"),
        .sortRecommended: t("Recommended", "推薦", "おすすめ", "추천순"),
        .sortPriceLow: t("Lowest price", "價格由低到高", "価格が安い順", "낮은 가격순"),
        .sortNearest: t("Closest", "距離最近", "近い順", "가까운 순"),
        .sortSoonest: t("Soonest available", "最快可訂", "早く予約できる順", "빠른 예약 가능순"),

        .dayToday: t("Today", "今天", "今日", "오늘"),
        .dayTomorrow: t("Tomorrow", "明天", "明日", "내일"),
        .slotNext: t("Next: %1$@ %2$@", "最近場次：%1$@ %2$@", "次回：%1$@ %2$@", "다음: %1$@ %2$@"),
        .slotFullyBooked: t("Fully booked for your dates", "你選的日期已額滿", "ご希望の日程は満席です", "선택한 날짜는 모두 매진이에요"),
        .slotConfirmed: t("Confirmed to run", "已確認出發", "催行決定", "출발 확정"),
        .slotNeedsMore: t("%1$d more to go · full refund if it doesn't run", "還差 %1$d 人 · 未成團可全額退款", "あと%1$d人 · 催行されない場合は全額返金", "%1$d명 더 필요 · 출발하지 않으면 전액 환불"),
        .filterConfirmedDepartures: t("Confirmed departures only", "只看已確認出發", "催行決定のみ", "출발 확정만 보기"),

        .vibeChill: t("Chill", "放鬆", "のんびり", "힐링"),
        .vibeThrill: t("Thrill", "刺激", "スリル", "스릴"),
        .lengthHalfDay: t("Half day", "半天", "半日", "반나절"),
        .lengthFullDay: t("Full day", "一整天", "1日", "하루"),
        .waterSea: t("Sea", "海", "海", "바다"),
        .waterRiver: t("River", "溪流", "川", "계곡"),
        .waterLake: t("Lake", "湖", "湖", "호수"),
        .waterHotSpring: t("Hot spring", "溫泉", "温泉", "온천"),
        .swimNone: t("No swimming needed", "不需會游泳", "泳げなくてもOK", "수영 못해도 OK"),
        .swimBasic: t("Basic swimming", "會基本游泳", "少し泳げればOK", "기본 수영"),
        .swimConfident: t("Confident swimmer", "需熟悉水性", "泳ぎに自信がある方", "수영에 자신 있는 분"),
        .cityTaipei: t("Taipei", "台北", "台北", "타이베이"),
        .cityTaichung: t("Taichung", "台中", "台中", "타이중"),
        .cityKaohsiung: t("Kaohsiung", "高雄", "高雄", "가오슝"),
        .cityHualien: t("Hualien", "花蓮", "花蓮", "화롄"),

        .matchTitle: t("Match my vibe", "幫我配對", "気分で選ぶ", "취향 매칭"),
        .matchSubtitle: t("Pick the photo you like most. No place names, just feelings.", "選你最喜歡的照片。不用懂地名，跟著感覺走。", "いちばん好きな写真を選んでください。地名は知らなくて大丈夫。", "가장 마음에 드는 사진을 고르세요. 지명은 몰라도 괜찮아요."),
        .matchStep: t("%1$d of %2$d", "第 %1$d / %2$d 題", "%1$d / %2$d", "%1$d / %2$d"),
        .matchResultsTitle: t("Your top 3", "最適合你的 3 個體驗", "あなたにぴったりの3つ", "나에게 딱 맞는 3가지"),
        .matchResultsBody: t("Tap one to see the day and book.", "點一個看看行程內容並訂購。", "タップして内容を確認・予約できます。", "눌러서 일정을 보고 예약하세요."),
        .matchRestart: t("Start over", "重新選擇", "やり直す", "다시 하기"),

        .detailWhatYoullDo: t("What you'll do", "你會做什麼", "体験の流れ", "이렇게 즐겨요"),
        .detailIncluded: t("Included", "費用包含", "料金に含まれるもの", "포함 사항"),
        .detailBring: t("Bring", "請攜帶", "持ち物", "준비물"),
        .detailGoodFor: t("Good for", "適合誰", "こんな方に", "이런 분께 추천"),
        .detailSeason: t("Season", "季節", "シーズン", "시즌"),
        .detailAllYear: t("All year", "全年", "通年", "연중"),
        .detailWhere: t("Where it is", "在哪裡", "場所", "위치"),
        .detailMeetingPoint: t("Meeting point", "集合地點", "集合場所", "집결지"),
        .detailDuration: t("About %1$@ hours", "約 %1$@ 小時", "約%1$@時間", "약 %1$@시간"),
        .detailMinAge: t("Ages %1$d+", "%1$d 歲以上", "%1$d歳以上", "%1$d세 이상"),
        .detailBookNow: t("Book now", "立即訂購", "今すぐ予約", "지금 예약"),
        .detailTravel: t("Getting there", "交通時間", "アクセス", "이동 시간"),
        .detailSwim: t("Swimming", "游泳能力", "泳力", "수영"),
        .policyBeforeBooking: t("Before you book", "訂購前須知", "予約前のご案内", "예약 전 안내"),
        .policyFreeCancellationUntil: t("Free cancellation until %1$@", "可免費取消至 %1$@", "%1$@まで無料キャンセル", "%1$@까지 무료 취소"),
        .policyWeather: t("Weather: %1$@", "天候：%1$@", "天候：%1$@", "날씨: %1$@"),
        .policyAboutOperator: t("About the operator", "關於業者", "事業者について", "운영자 정보"),
        .policyRegistration: t("Registration: %1$@", "登記編號：%1$@", "登録番号：%1$@", "등록 번호: %1$@"),
        .policyInsurance: t("Insurance valid until %1$@", "保險有效至 %1$@", "保険有効期限：%1$@", "보험 유효 기간: %1$@"),
        .policyCertification: t("Certification: %1$@", "證照：%1$@", "認定：%1$@", "자격: %1$@"),
        .policyContact: t("Contact: %1$@", "聯絡方式：%1$@", "連絡先：%1$@", "연락처: %1$@"),
        .policyFullDetails: t("Full policy details", "完整政策內容", "ポリシーの詳細", "정책 전체 보기"),
        .policyRefundTier: t("%1$d+ days before: %2$d%% refund", "%1$d 天前：退款 %2$d%%", "%1$d日前まで：%2$d%%返金", "%1$d일 전까지: %2$d%% 환불"),

        .bookingTitle: t("Book", "訂購", "予約", "예약"),
        .bookingDate: t("Pick a date", "選擇日期", "日付を選ぶ", "날짜 선택"),
        .bookingTime: t("Start time", "出發時間", "開始時間", "시작 시간"),
        .bookingGuests: t("Guests", "人數", "人数", "인원"),
        .bookingGuestCount: t("%1$d guests", "%1$d 人", "%1$d名", "%1$d명"),
        .bookingTotal: t("Total", "總計", "合計", "합계"),
        .bookingPay: t("Pay %1$@", "付款 %1$@", "%1$@を支払う", "%1$@ 결제"),
        .bookingDemoNote: t("Demo checkout: no real payment is taken.", "示範結帳：不會真的扣款。", "デモ決済です。実際の請求はありません。", "데모 결제입니다. 실제로 결제되지 않아요."),
        .bookingSoldOut: t("Sold out", "已額滿", "満席", "매진"),
        .bookingSeatsLeft: t("%1$d left", "剩 %1$d 位", "残り%1$d席", "%1$d자리 남음"),
        .bookingProcessing: t("Confirming…", "確認中…", "確認中…", "확인 중…"),
        .bookingFailed: t("Payment didn't go through. Please try again.", "付款沒有成功，請再試一次。", "決済できませんでした。もう一度お試しください。", "결제가 완료되지 않았어요. 다시 시도해 주세요."),
        .bookingNoDates: t("No dates in the next 3 weeks. It may be out of season.", "未來 3 週沒有可訂日期，可能不在季節內。", "今後3週間に空きがありません。シーズン外の可能性があります。", "앞으로 3주간 예약 가능한 날이 없어요. 시즌이 아닐 수 있어요."),
        .bookingLoading: t("Checking availability…", "查詢名額中…", "空き状況を確認中…", "예약 가능 여부 확인 중…"),
        .close: t("Close", "關閉", "閉じる", "닫기"),

        .ticketBooked: t("You're booked!", "訂購完成！", "予約が完了しました！", "예약 완료!"),
        .ticketShowCode: t("Show this code at the meeting point.", "到集合地點時出示這個 QR code。", "集合場所でこのコードを提示してください。", "집결지에서 이 코드를 보여 주세요."),
        .ticketGoTrips: t("Go to My Trips", "前往我的行程", "マイトリップへ", "내 여행으로 가기"),
        .done: t("Done", "完成", "完了", "완료"),

        .tripsTitle: t("My Trips", "我的行程", "マイトリップ", "내 여행"),
        .tripsUpcoming: t("Upcoming", "即將出發", "これから", "다가오는 여행"),
        .tripsPast: t("Past & cancelled", "已結束與已取消", "過去・キャンセル済み", "지난 여행·취소됨"),
        .tripsEmptyTitle: t("No trips yet", "還沒有行程", "まだ予定がありません", "아직 여행이 없어요"),
        .tripsEmptyBody: t("Find something to splash into.", "找個地方去玩水吧。", "水遊びの予定を立てましょう。", "물놀이할 곳을 찾아보세요."),
        .tripsExplore: t("Discover experiences", "探索體驗", "体験を探す", "체험 둘러보기"),
        .tripsCancelled: t("Cancelled", "已取消", "キャンセル済み", "취소됨"),
        .tripReminderNote: t("We'll remind you the evening before and two hours before you need to leave.", "我們會在前一晚，以及出發前兩小時提醒你。", "前日の夜と、出発の2時間前にお知らせします。", "전날 저녁과 출발 2시간 전에 알려 드릴게요."),
        .tripReschedule: t("Change date", "更改日期", "日程を変更", "날짜 변경"),
        .tripCancel: t("Cancel booking", "取消訂購", "予約をキャンセル", "예약 취소"),
        .tripCancelConfirm: t("Cancel this booking?", "確定要取消這筆訂購嗎？", "この予約をキャンセルしますか？", "이 예약을 취소할까요?"),
        .tripKeep: t("Keep it", "保留", "キャンセルしない", "유지하기"),
        .rescheduleTitle: t("Pick a new date", "選擇新日期", "新しい日付を選ぶ", "새 날짜 선택"),
        .rescheduleConfirm: t("Move my booking", "改到這一天", "この日に変更", "이 날짜로 변경"),
        .rescheduleNone: t("No other dates with enough seats.", "沒有其他名額足夠的日期。", "十分な空きのある日がありません。", "좌석이 충분한 다른 날짜가 없어요."),

        .profileTitle: t("Profile", "個人", "プロフィール", "프로필"),
        .profileLanguage: t("Language", "語言", "言語", "언어"),
        .profileBaseCity: t("Where are you staying?", "你住在哪個城市？", "滞在している都市", "어디에 머무르나요?"),
        .profileBaseCityNote: t("Travel times are shown from this city.", "交通時間會以這個城市為起點計算。", "移動時間はこの都市から表示されます。", "이동 시간은 이 도시 기준으로 보여 드려요."),
        .profileAbout: t("About", "關於", "このアプリについて", "앱 정보"),
        .profileSampleNote: t("This is an early version. Prices, times and seats are sample data, and checkout is a demo.", "這是早期版本。價格、時刻與名額都是示範資料，結帳也是示範流程。", "これは初期バージョンです。料金・時間・空席はサンプルで、決済もデモです。", "초기 버전입니다. 가격·시간·좌석은 샘플 데이터이며 결제도 데모입니다."),
        .profileVersion: t("Version", "版本", "バージョン", "버전"),
        .profileSeasonalIcon: t("Holiday icons", "節慶主題 icon", "季節のアイコン", "시즌 아이콘"),
        .profileSeasonalIconNote: t("Switches the app icon for holidays, like a Santa hat from Dec 1 to Jan 6, and back again afterwards.", "節慶期間自動換上主題 icon，例如 12/1 到 1/6 的聖誕帽，結束後自動換回。", "祝日シーズンにアプリのアイコンを切り替えます（例：12/1〜1/6はサンタ帽）。期間後は元に戻ります。", "명절 시즌에 앱 아이콘을 바꿔요(예: 12/1~1/6 산타 모자). 기간이 끝나면 원래대로 돌아와요."),
        .seasonalPromptTitle: t("Holiday icon is here!", "節慶 icon 來了！", "ホリデーアイコンが登場！", "홀리데이 아이콘이 왔어요!"),
        .seasonalPromptBody: t("Give the app icon a Santa hat until Jan 6? It switches back on its own afterwards.", "要讓 app icon 戴上聖誕帽到 1/6 嗎？之後會自動換回原本的 icon。", "1月6日までアプリのアイコンにサンタ帽をかぶせますか？期間後は自動で元に戻ります。", "1월 6일까지 앱 아이콘에 산타 모자를 씌울까요? 이후 자동으로 원래대로 돌아와요."),
        .seasonalPromptYes: t("Yes, switch", "好，換上", "切り替える", "바꿀게요"),
        .seasonalPromptNo: t("Not now", "先不要", "今はしない", "나중에"),

        .sampleBadge: t("Sample data", "示範資料", "サンプルデータ", "샘플 데이터"),

        .notifDayBeforeTitle: t("Tomorrow: %1$@", "明天：%1$@", "明日：%1$@", "내일: %1$@"),
        .notifDayBeforeBody: t("Starts %1$@. Meet at %2$@.", "%1$@ 開始，集合地點：%2$@。", "%1$@開始。集合場所：%2$@", "%1$@ 시작. 집결지: %2$@"),
        .notifDayOfTitle: t("Time to get ready", "準備出發囉", "そろそろ準備の時間です", "출발 준비할 시간이에요"),
        .notifDayOfBody: t("%1$@ starts at %2$@. Don't forget your ticket code.", "%1$@ 將在 %2$@ 開始，別忘了你的票券 QR code。", "%1$@は%2$@開始です。チケットコードをお忘れなく。", "%1$@ 시작 시간은 %2$@예요. 티켓 코드를 잊지 마세요.")
    ]
}
