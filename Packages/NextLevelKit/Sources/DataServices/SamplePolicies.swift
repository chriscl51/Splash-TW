import Foundation
import CoreModels

// Ref: domestic tour contract tiers, adapted for short sample activities.
enum SamplePolicies {
    private static func text(_ en: String, _ zh: String, _ ja: String, _ ko: String) -> LocalizedText {
        LocalizedText(en: en, zh: zh, ja: ja, ko: ko)
    }

    private static let standardRefund = RefundPolicy(tiers: [
        RefundTier(daysBefore: 3, refundPercent: 100),
        RefundTier(daysBefore: 1, refundPercent: 50),
        RefundTier(daysBefore: 0, refundPercent: 0)
    ])

    private static let islandRefund = RefundPolicy(tiers: [
        RefundTier(daysBefore: 7, refundPercent: 100),
        RefundTier(daysBefore: 3, refundPercent: 70),
        RefundTier(daysBefore: 1, refundPercent: 50),
        RefundTier(daysBefore: 0, refundPercent: 0)
    ])

    private static let flexibleRefund = RefundPolicy(tiers: [
        RefundTier(daysBefore: 1, refundPercent: 100),
        RefundTier(daysBefore: 0, refundPercent: 0)
    ])

    private static let operatorDecides = text(
        "The operator decides based on safety conditions.",
        "由業者依安全狀況決定。",
        "事業者が安全状況に基づいて判断します。",
        "운영자가 안전 상황에 따라 결정합니다."
    )

    private static let options: Set<WeatherPolicyOption> = [.fullRefund, .freeReschedule]

    private static let sea = WeatherPolicy(
        decisionMaker: operatorDecides,
        noticeHoursBefore: 18,
        options: options,
        note: text(
            "The operator checks wind, waves and official warnings. Visitors are told by 18:00 Taipei time the day before; 05:30–06:30 departures may also have an on-site guide safety call. Northeast monsoon conditions can cancel northeast and east-coast departures in winter.",
            "業者依風勢、浪況與官方警報決定。最晚於前一天台北時間 18:00 通知；05:30–06:30 出發也可能由教練現場做安全決定。冬季東北季風可能取消東北與東岸航次。",
            "事業者が風、波、公式警報を確認して判断します。前日の台北時間18:00までに通知し、05:30〜06:30出発は現地でガイドが安全判断する場合があります。冬は北東モンスーンにより北東部・東海岸の便が欠航することがあります。",
            "운영자가 바람, 파도, 공식 경보를 확인해 결정합니다. 전날 타이베이 시간 18:00까지 알리며, 05:30~06:30 출발은 현장에서 가이드가 안전 판단을 할 수 있습니다. 겨울 북동계절풍에는 북동부와 동해안 출발이 취소될 수 있습니다."
        )
    )

    private static let river = WeatherPolicy(
        decisionMaker: operatorDecides,
        noticeHoursBefore: 18,
        options: options,
        note: text(
            "The operator checks river level after heavy rain and official typhoon warnings. Visitors are told by 18:00 Taipei time the day before.",
            "業者依豪雨後河川水位與官方颱風警報決定。最晚於前一天台北時間 18:00 通知。",
            "事業者が大雨後の河川水位と公式の台風警報を確認して判断します。前日の台北時間18:00までに通知します。",
            "운영자가 폭우 후 하천 수위와 공식 태풍 경보를 확인해 결정합니다. 전날 타이베이 시간 18:00까지 알립니다."
        )
    )

    private static let lake = WeatherPolicy(
        decisionMaker: operatorDecides,
        noticeHoursBefore: 18,
        options: options,
        note: text(
            "The operator checks for lightning and strong wind. Visitors are told by 18:00 Taipei time the day before; early departures may also have an on-site guide safety call.",
            "業者依雷電與強風狀況決定。最晚於前一天台北時間 18:00 通知；清晨出發也可能由教練現場做安全決定。",
            "事業者が落雷と強風を確認して判断します。前日の台北時間18:00までに通知し、早朝出発は現地でガイドが安全判断する場合があります。",
            "운영자가 낙뢰와 강풍을 확인해 결정합니다. 전날 타이베이 시간 18:00까지 알리며, 이른 출발은 현장에서 가이드가 안전 판단을 할 수 있습니다."
        )
    )

    private static let hotSpring = WeatherPolicy(
        decisionMaker: operatorDecides,
        noticeHoursBefore: 18,
        options: options,
        note: text(
            "The operator cancels only for official typhoon warnings or road closures. Visitors are told by 18:00 Taipei time the day before.",
            "僅在官方颱風警報或道路封閉時取消。最晚於前一天台北時間 18:00 通知。",
            "公式の台風警報または道路閉鎖の場合のみ中止します。前日の台北時間18:00までに通知します。",
            "공식 태풍 경보 또는 도로 통제 때만 취소합니다. 전날 타이베이 시간 18:00까지 알립니다."
        )
    )

    // Ref: short-activity group notice; visitors are told by 18:00 Taipei time two days before.
    static let minimumGroupNotice = text(
        "If the minimum group is not reached, you will be told by 18:00 Taipei time two days before and can choose a full refund or a free date change.",
        "若未達成團人數，最晚於出發前兩天台北時間 18:00 通知，可選全額退款或免費改期。",
        "最低催行人数に達しない場合は、出発2日前の台北時間18:00までにお知らせし、全額返金または無料の日程変更を選べます。",
        "최소 인원이 모이지 않으면 출발 이틀 전 타이베이 시간 18:00까지 알리며, 전액 환불 또는 무료 날짜 변경을 선택할 수 있습니다."
    )

    static let refundByExperienceID: [String: RefundPolicy] = [
        "xiaoliuqiu-turtles": islandRefund, "guishan-whales": islandRefund,
        "jiaoxi-hotspring": flexibleRefund, "guanziling-mud": flexibleRefund,
        "kenting-reef": standardRefund, "qingshui-kayak": standardRefund,
        "longdong-snorkel": standardRefund, "waiao-surf": standardRefund,
        "xiuguluan-rafting": standardRefund, "wulai-canyoning": standardRefund,
        "bitan-sup": standardRefund, "sunmoonlake-sup": standardRefund
    ]

    static let weatherByExperienceID: [String: WeatherPolicy] = [
        "xiaoliuqiu-turtles": sea, "kenting-reef": sea, "guishan-whales": sea,
        "qingshui-kayak": sea, "longdong-snorkel": sea, "waiao-surf": sea,
        "xiuguluan-rafting": river, "wulai-canyoning": river,
        "bitan-sup": lake, "sunmoonlake-sup": lake,
        "jiaoxi-hotspring": hotSpring, "guanziling-mud": hotSpring
    ]

    static let minimumGuestsByExperienceID: [String: Int] = [
        "sunmoonlake-sup": 2, "guishan-whales": 8, "xiaoliuqiu-turtles": 4,
        "kenting-reef": 2, "qingshui-kayak": 2, "longdong-snorkel": 2,
        "waiao-surf": 1, "xiuguluan-rafting": 4, "wulai-canyoning": 4,
        "bitan-sup": 2, "jiaoxi-hotspring": 1, "guanziling-mud": 1
    ]
}
