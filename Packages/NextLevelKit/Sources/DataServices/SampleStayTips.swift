import Foundation
import CoreModels

// Ref: travel guides and public bus, ferry and HSR timetables; areas only, no hotel names.
enum SampleStayTips {
    private static func text(_ en: String, _ zh: String, _ ja: String, _ ko: String) -> LocalizedText {
        LocalizedText(en: en, zh: zh, ja: ja, ko: ko)
    }

    static let byExperienceID: [String: StayTip] = [
        // 5 min walk.
        "sunmoonlake-sup": StayTip(
            areaName: text("Shuishe village", "水社", "水社エリア", "수이서 마을"),
            reason: text(
                "The 05:30 meet-up is before the first buses; hotels cluster next to Shuishe Pier.",
                "05:30 集合時還沒有首班公車；旅館集中在水社碼頭旁。",
                "05:30の集合は始発バスより前です。宿は水社埠頭のそばに集まっています。",
                "05:30 집결은 첫 버스보다 이릅니다. 숙소는 수이서 선착장 옆에 모여 있어요."
            ),
            travelMinutesToMeetingPoint: 5
        ),
        // 10 min drive; Hualien city is the fallback at about 40 min.
        "qingshui-kayak": StayTip(
            areaName: text("Xincheng / Chongde", "新城、崇德一帶", "新城・崇徳エリア", "신청·충더 일대"),
            reason: text(
                "Sunrise departures meet at Chongde Beach around dawn. Hualien city also works but is about 40 min away.",
                "日出場次在清晨於崇德海灘集合。住花蓮市區也可以，但車程約 40 分鐘。",
                "日の出の回は夜明け頃に崇徳ビーチに集合します。花蓮市内でも可能ですが、車で約40分かかります。",
                "일출 회차는 새벽에 충더 해변에서 모입니다. 화롄 시내도 가능하지만 차로 약 40분 걸려요."
            ),
            travelMinutesToMeetingPoint: 10
        ),
        // 5–10 min walk; the upper bound is stored.
        "xiaoliuqiu-turtles": StayTip(
            areaName: text("Donggang, near the ferry terminal", "東港碼頭附近", "東港フェリーターミナル周辺", "둥강 페리 터미널 근처"),
            reason: text(
                "Ferries to the island start around 07:00 and the trip meets at 08:00.",
                "往小琉球的渡輪約 07:00 開始，行程 08:00 集合。",
                "島へのフェリーは7:00頃から運航し、ツアーは8:00集合です。",
                "섬으로 가는 페리는 07:00쯤 시작하고, 투어는 08:00에 모입니다."
            ),
            travelMinutesToMeetingPoint: 10
        ),
        // 20 min drive.
        "kenting-reef": StayTip(
            areaName: text("Hengchun town", "恆春鎮", "恒春鎮", "헝춘 읍내"),
            reason: text(
                "Kenting is about 2h20 by the Kenting Express bus from Zuoying HSR, too far for an 08:30 start from Taichung.",
                "從高鐵左營站搭墾丁快線約 2 小時 20 分，從台中出發趕不上 08:30 的場次。",
                "高鉄左営駅から墾丁快線バスで約2時間20分。台中からでは8:30開始に間に合いません。",
                "고속철 쭤잉역에서 컨딩 특급버스로 약 2시간 20분이라, 타이중에서 출발하면 08:30 시작에 맞추기 어려워요."
            ),
            travelMinutesToMeetingPoint: 20
        ),
        // 15 min drive.
        "guishan-whales": StayTip(
            areaName: text("Toucheng or Jiaoxi", "頭城、礁溪", "頭城・礁渓", "터우청 또는 자오시"),
            reason: text(
                "Check-in is 30 minutes before the boat leaves Wushi Harbor.",
                "需在開船前 30 分鐘於烏石港報到。",
                "烏石港の出港30分前にチェックインが必要です。",
                "우스항 출항 30분 전까지 체크인해야 해요."
            ),
            travelMinutesToMeetingPoint: 15
        ),
        // 10 min drive.
        "xiuguluan-rafting": StayTip(
            areaName: text("Ruisui hot spring area", "瑞穗溫泉區", "瑞穂温泉エリア", "루이쑤이 온천 지구"),
            reason: text(
                "Full-day trip starting 08:00 at the Ruisui rafting centre.",
                "全天行程，08:00 於瑞穗泛舟中心出發。",
                "瑞穂ラフティングセンターを8:00に出発する終日ツアーです。",
                "루이쑤이 래프팅 센터에서 08:00에 시작하는 종일 투어예요."
            ),
            travelMinutesToMeetingPoint: 10
        ),
        // 5 min walk.
        "guanziling-mud": StayTip(
            areaName: text("Xinying, near the station", "新營火車站附近", "新営駅周辺", "신잉역 근처"),
            reason: text(
                "Meet-up is at Xinying station at 09:30; or stay in the Guanziling hot spring village after the trip.",
                "09:30 於新營火車站集合；也可以行程結束後住在關子嶺溫泉區。",
                "9:30に新営駅で集合です。ツアー後に関子嶺温泉街に泊まるのもおすすめです。",
                "09:30에 신잉역에서 모입니다. 투어 후 관쯔링 온천 마을에서 묵는 것도 좋아요."
            ),
            travelMinutesToMeetingPoint: 5
        )
    ]
}
