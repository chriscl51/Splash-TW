import Foundation
import CoreModels

// SAMPLE DATA. Places and activities are real kinds of trips in Taiwan, but
// prices, start times, seats and travel times are rough demo values.
// Photos are NOT included: each `exp_*` name is an empty slot to fill in the
// app's Assets catalog (see README / PHOTO_SLOTS).

private func L(_ en: String, _ zh: String, _ ja: String, _ ko: String) -> LocalizedText {
    LocalizedText(en: en, zh: zh, ja: ja, ko: ko)
}

private func step(_ time: String, _ en: String, _ zh: String, _ ja: String, _ ko: String) -> ItineraryStep {
    ItineraryStep(time: time, text: L(en, zh, ja, ko))
}

private func images(_ id: String) -> (hero: String, gallery: [String]) {
    ("exp_\(id)_hero", ["exp_\(id)_1", "exp_\(id)_2"])
}

private let summer: Set<Int> = [5, 6, 7, 8, 9, 10]
private let warmMonths: Set<Int> = [4, 5, 6, 7, 8, 9, 10]
private let allYear: Set<Int> = Set(1...12)

// Shared "included" and "bring" lines.
private let guide = L("Certified local guide", "合格在地教練", "資格を持つ現地ガイド", "자격증 있는 현지 가이드")
private let insurance = L("Activity insurance", "活動保險", "アクティビティ保険", "활동 보험")
private let gear = L("All gear (wetsuit, life jacket, mask)", "全套裝備（防寒衣、救生衣、面鏡）", "装備一式（ウェットスーツ・ライフジャケット・マスク）", "장비 일체(웻슈트·구명조끼·마스크)")
private let photos = L("Underwater photos", "水下照片", "水中写真", "수중 사진")
private let swimwear = L("Swimwear under your clothes", "先穿好泳衣", "水着（服の下に着用）", "옷 안에 수영복 착용")
private let towel = L("Towel & change of clothes", "毛巾與替換衣物", "タオルと着替え", "수건과 갈아입을 옷")
private let sunscreen = L("Reef-safe sunscreen", "對珊瑚友善的防曬乳", "サンゴにやさしい日焼け止め", "산호에 무해한 선크림")
private let passport = L("Passport (for insurance)", "護照（保險用）", "パスポート（保険用）", "여권(보험용)")

public enum SampleExperiences {
    public static let all: [Experience] = [
        xiaoliuqiu, kenting, guishan, xiuguluan, qingshui, sunMoonLake,
        longdong, wulai, jiaoxi, guanziling, waiao, bitan
    ]

    // MARK: Sea

    static let xiaoliuqiu = Experience(
        id: "xiaoliuqiu-turtles",
        title: L("Swim with wild sea turtles", "和野生海龜一起游泳", "野生のウミガメと泳ぐ", "야생 바다거북과 수영하기"),
        tagline: L("A small coral island where turtles graze right off the beach.", "一座小小的珊瑚島，海龜就在岸邊覓食。", "ビーチのすぐそばでウミガメが草をはむ、小さなサンゴの島。", "해변 바로 앞에서 거북이가 먹이를 먹는 작은 산호섬."),
        summary: L("Take a short ferry to a coral island, snorkel with a guide in calm, clear water and float next to green sea turtles. Lunch and a scooter-free island tour are part of the day.", "搭短程渡輪到珊瑚島，在平靜清澈的海裡跟著教練浮潛，和綠蠵龜一起漂浮。行程包含午餐和環島導覽。", "フェリーで小さなサンゴの島へ。穏やかで透明な海をガイドと一緒にシュノーケリングし、アオウミガメのすぐ隣を泳ぎます。昼食と島めぐりも含まれます。", "짧은 페리를 타고 산호섬으로 가서, 잔잔하고 맑은 바다에서 가이드와 함께 스노클링하며 푸른바다거북 옆을 떠다녀요. 점심과 섬 투어도 포함돼요."),
        heroImage: images("xiaoliuqiu").hero,
        galleryImages: images("xiaoliuqiu").gallery,
        vibe: .chill, length: .fullDay, waterType: .sea, swimLevel: .basic,
        travelMinutes: [.kaohsiung: 100, .taichung: 220, .taipei: 330],
        bestMonths: Set(4...10), durationHours: 8, priceFrom: 1600, minAge: 6,
        startTimes: ["08:00"],
        itinerary: [
            step("08:00", "Meet at Donggang ferry pier", "東港碼頭集合", "東港フェリー乗り場に集合", "둥강 페리 선착장 집결"),
            step("09:00", "Arrive on the island, gear up", "抵達小島，換上裝備", "島に到着、装備を着用", "섬 도착, 장비 착용"),
            step("09:30", "Guided snorkel with sea turtles", "跟著教練浮潛看海龜", "ガイドとウミガメシュノーケリング", "가이드와 거북이 스노클링"),
            step("12:30", "Seafood lunch", "海鮮午餐", "シーフードランチ", "해산물 점심"),
            step("14:00", "Sea caves and sunset viewpoint", "海蝕洞與夕陽景點", "海食洞と夕日スポット", "해식동굴과 노을 명소")
        ],
        included: [guide, gear, L("Return ferry ticket", "來回船票", "往復フェリー代", "왕복 페리 티켓"), photos],
        bring: [swimwear, towel, sunscreen, passport],
        goodFor: [L("First-time snorkelers", "第一次浮潛的人", "シュノーケリング初心者", "스노클링 초보자"), L("Families with kids 6+", "有 6 歲以上孩子的家庭", "6歳以上のお子様連れ", "6세 이상 자녀 동반 가족")],
        place: L("Xiaoliuqiu (Lambai Island)", "小琉球", "小琉球（ラマイ島）", "샤오류추(람바이섬)"),
        regionHint: L("A coral island 30 minutes by ferry off Taiwan's southwest coast", "台灣西南外海，搭船 30 分鐘的珊瑚島", "台湾南西沖、フェリーで30分のサンゴ礁の島", "대만 남서쪽 앞바다, 페리로 30분 거리의 산호섬"),
        meetingPoint: L("Donggang Ferry Terminal, Pingtung", "屏東東港碼頭", "屏東・東港フェリーターミナル", "핑둥 둥강 페리 터미널"),
        operatorInfo: SampleOperators.byExperienceID["xiaoliuqiu-turtles"], refundPolicy: SamplePolicies.refundByExperienceID["xiaoliuqiu-turtles"], weatherPolicy: SamplePolicies.weatherByExperienceID["xiaoliuqiu-turtles"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["xiaoliuqiu-turtles"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["xiaoliuqiu-turtles"], reviews: SampleReviews.byExperienceID["xiaoliuqiu-turtles"] ?? [], offers: SampleOffers.byExperienceID["xiaoliuqiu-turtles"] ?? []
    )

    static let kenting = Experience(
        id: "kenting-reef",
        title: L("Snorkel coral reefs at Taiwan's tropical tip", "在台灣最南端的熱帶珊瑚礁浮潛", "台湾最南端のサンゴ礁でシュノーケリング", "대만 최남단 열대 산호초 스노클링"),
        tagline: L("Warm turquoise water, clownfish and soft white sand.", "溫暖的碧綠海水、小丑魚和白色沙灘。", "温かいエメラルドの海、クマノミ、白い砂浜。", "따뜻한 에메랄드빛 바다, 흰동가리, 하얀 모래사장."),
        summary: L("A relaxed morning in a protected bay inside a national park. Your guide picks the calmest spot of the day and shows you how to float and breathe through the snorkel.", "在國家公園內受保護的海灣度過悠閒的早晨。教練會挑當天最平靜的海域，教你漂浮和用呼吸管換氣。", "国立公園内の守られた湾で過ごす、のんびりした朝。ガイドがその日いちばん穏やかなポイントを選び、浮き方やシュノーケルの呼吸を教えてくれます。", "국립공원 안의 보호된 만에서 보내는 여유로운 아침. 가이드가 그날 가장 잔잔한 곳을 골라 뜨는 법과 스노클 호흡법을 알려줘요."),
        heroImage: images("kenting").hero,
        galleryImages: images("kenting").gallery,
        vibe: .chill, length: .halfDay, waterType: .sea, swimLevel: .basic,
        travelMinutes: [.kaohsiung: 130, .taichung: 260],
        bestMonths: Set(3...11), durationHours: 3, priceFrom: 1200, minAge: 6,
        startTimes: ["08:30", "13:30"],
        itinerary: [
            step("08:30", "Meet at the dive shop", "潛水店集合", "ダイビングショップに集合", "다이빙숍 집결"),
            step("08:45", "Safety briefing and gear fitting", "安全說明與試穿裝備", "安全説明と装備合わせ", "안전 교육과 장비 착용"),
            step("09:15", "Snorkel the reef with your guide", "跟著教練探索珊瑚礁", "ガイドとサンゴ礁を探検", "가이드와 산호초 탐험"),
            step("11:00", "Rinse off, see your photos", "沖洗並看水下照片", "シャワーと写真チェック", "샤워 후 사진 확인")
        ],
        included: [guide, gear, insurance, photos],
        bring: [swimwear, towel, sunscreen],
        goodFor: [L("Beach lovers", "喜歡海灘的人", "ビーチ好き", "해변을 좋아하는 분"), L("A slow morning before a lazy afternoon", "想悠閒度過早上的人", "ゆっくりした午前を過ごしたい方", "느긋한 오전을 원하는 분")],
        place: L("Kenting National Park", "墾丁國家公園", "墾丁国家公園", "컨딩 국가공원"),
        regionHint: L("Taiwan's southern tip, about 2 hours from Kaohsiung", "台灣最南端，距高雄約 2 小時", "台湾の最南端、高雄から約2時間", "대만 최남단, 가오슝에서 약 2시간"),
        meetingPoint: L("Partner dive shop, Wanlitong, Kenting", "墾丁萬里桐合作潛水店", "墾丁・万里桐の提携ダイビングショップ", "컨딩 완리퉁 제휴 다이빙숍"),
        operatorInfo: SampleOperators.byExperienceID["kenting-reef"], refundPolicy: SamplePolicies.refundByExperienceID["kenting-reef"], weatherPolicy: SamplePolicies.weatherByExperienceID["kenting-reef"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["kenting-reef"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["kenting-reef"], reviews: SampleReviews.byExperienceID["kenting-reef"] ?? [], offers: SampleOffers.byExperienceID["kenting-reef"] ?? []
    )

    static let guishan = Experience(
        id: "guishan-whales",
        title: L("Spot whales and dolphins around a smoking volcanic island", "繞行冒煙的火山島，尋找鯨魚和海豚", "噴気を上げる火山島でクジラとイルカに出会う", "연기 나는 화산섬을 돌며 고래와 돌고래 찾기"),
        tagline: L("Turtle-shaped island, milky-blue hot water and wild dolphins.", "烏龜形狀的小島、牛奶藍的海水，還有野生海豚。", "カメの形の島、ミルキーブルーの海、野生のイルカ。", "거북이 모양 섬, 우윳빛 푸른 바다, 야생 돌고래."),
        summary: L("Board a boat from a fishing harbour and circle Turtle Island, where volcanic vents turn the sea milky blue. Dolphins are seen on most summer trips. No swimming, just bring a jacket for the wind.", "從漁港搭船繞行龜山島，火山噴氣讓海水變成牛奶藍。夏季大部分航次都看得到海豚。不用下水，帶件防風外套就好。", "漁港から船で亀山島を一周。火山の噴気で海がミルキーブルーに染まります。夏はほとんどの便でイルカに会えます。泳ぐ必要はなく、風よけの上着だけあればOK。", "어항에서 배를 타고 거북섬을 한 바퀴 돌아요. 화산 분기공 때문에 바다가 우윳빛 파란색이에요. 여름에는 대부분 돌고래를 볼 수 있어요. 수영은 필요 없고 바람막이만 챙기세요."),
        heroImage: images("guishan").hero,
        galleryImages: images("guishan").gallery,
        vibe: .chill, length: .halfDay, waterType: .sea, swimLevel: .none,
        travelMinutes: [.taipei: 90, .hualien: 150],
        bestMonths: warmMonths, durationHours: 3, priceFrom: 1400, minAge: 3,
        startTimes: ["09:00", "14:00"],
        itinerary: [
            step("09:00", "Check in at Wushi Harbor", "烏石港報到", "烏石港で受付", "우스항 체크인"),
            step("09:30", "Cruise out, look for dolphins", "出航尋找海豚", "出航してイルカを探す", "출항해 돌고래 찾기"),
            step("10:30", "Circle the island and its blue vents", "繞島看藍色噴氣海域", "島と青い噴気海域を一周", "섬과 푸른 분기 해역 일주"),
            step("12:00", "Back at the harbour", "回到港口", "港に帰着", "항구 도착")
        ],
        included: [L("Boat ticket", "船票", "乗船券", "승선권"), insurance, L("English-speaking narration", "英語解說", "英語ガイド", "영어 해설")],
        bring: [L("Wind jacket", "防風外套", "ウインドブレーカー", "바람막이"), L("Motion-sickness pill", "暈船藥", "酔い止め", "멀미약"), passport],
        goodFor: [L("Non-swimmers", "不會游泳的人", "泳げない方", "수영을 못하는 분"), L("Families and grandparents", "全家大小", "三世代の家族旅行", "온 가족")],
        place: L("Guishan Island (Turtle Island), Yilan", "宜蘭龜山島", "宜蘭・亀山島", "이란 구이산섬(거북섬)"),
        regionHint: L("Off the northeast coast, 1.5 hours from Taipei", "東北部外海，距台北約 1.5 小時", "北東部の沖合、台北から約1.5時間", "북동부 앞바다, 타이베이에서 약 1시간 30분"),
        meetingPoint: L("Wushi Harbor visitor centre, Toucheng", "頭城烏石港遊客中心", "頭城・烏石港ビジターセンター", "터우청 우스항 방문자 센터"),
        operatorInfo: SampleOperators.byExperienceID["guishan-whales"], refundPolicy: SamplePolicies.refundByExperienceID["guishan-whales"], weatherPolicy: SamplePolicies.weatherByExperienceID["guishan-whales"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["guishan-whales"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["guishan-whales"], reviews: SampleReviews.byExperienceID["guishan-whales"] ?? [], offers: SampleOffers.byExperienceID["guishan-whales"] ?? []
    )

    static let qingshui = Experience(
        id: "qingshui-kayak",
        title: L("Kayak beneath 1,000-metre sea cliffs", "在千米斷崖下划獨木舟", "標高1000mの断崖の下をカヤックで", "1,000m 해안 절벽 아래 카약"),
        tagline: L("Deep blue water at the foot of marble mountains.", "大理石山脈腳下的深藍海水。", "大理石の山々のふもとに広がる深い青の海。", "대리석 산 아래 펼쳐진 짙푸른 바다."),
        summary: L("Paddle a sit-on-top kayak along one of the world's tallest sea cliffs. Calm mornings only; your guide will move the date if the sea is rough.", "坐式獨木舟沿著世界級的高聳海崖前進。只在風平浪靜的早上出發，海況不好時教練會協助改期。", "世界有数の高さを誇る海食崖に沿ってシットオントップカヤックで進みます。穏やかな朝だけ出航し、海が荒れたらガイドが日程を変更します。", "세계적으로 높은 해안 절벽을 따라 싯온탑 카약을 저어요. 잔잔한 아침에만 출발하고, 파도가 높으면 가이드가 날짜를 바꿔 드려요."),
        heroImage: images("qingshui").hero,
        galleryImages: images("qingshui").gallery,
        vibe: .thrill, length: .halfDay, waterType: .sea, swimLevel: .basic,
        travelMinutes: [.hualien: 40, .taipei: 180],
        bestMonths: summer, durationHours: 3.5, priceFrom: 1800, minAge: 10,
        startTimes: ["06:30", "09:00"],
        itinerary: [
            step("06:30", "Meet at the beach, safety talk", "海灘集合，安全說明", "ビーチに集合、安全説明", "해변 집결, 안전 교육"),
            step("07:00", "Paddle out along the cliffs", "沿著斷崖划出去", "断崖に沿って漕ぎ出す", "절벽을 따라 노 젓기"),
            step("08:30", "Float and swim in a quiet cove", "在安靜的小灣漂浮游泳", "静かな入り江で泳ぐ", "조용한 만에서 수영"),
            step("10:00", "Back on shore", "回到岸上", "岸に戻る", "해변으로 복귀")
        ],
        included: [guide, L("Kayak, paddle and life jacket", "獨木舟、槳和救生衣", "カヤック・パドル・ライフジャケット", "카약·패들·구명조끼"), insurance, photos],
        bring: [swimwear, towel, L("Water shoes", "溯溪鞋或防滑鞋", "マリンシューズ", "아쿠아슈즈")],
        goodFor: [L("Active travellers", "喜歡動態活動的人", "アクティブな旅行者", "활동적인 여행자"), L("Photographers", "愛拍照的人", "写真好き", "사진 애호가")],
        place: L("Qingshui Cliff, Hualien", "花蓮清水斷崖", "花蓮・清水断崖", "화롄 칭수이 절벽"),
        regionHint: L("East coast, 40 minutes north of Hualien city", "東海岸，花蓮市區往北 40 分鐘", "東海岸、花蓮市内から北へ40分", "동해안, 화롄 시내에서 북쪽으로 40분"),
        meetingPoint: L("Chongde Beach parking area", "崇德海灘停車場", "崇徳ビーチ駐車場", "충더 해변 주차장"),
        operatorInfo: SampleOperators.byExperienceID["qingshui-kayak"], refundPolicy: SamplePolicies.refundByExperienceID["qingshui-kayak"], weatherPolicy: SamplePolicies.weatherByExperienceID["qingshui-kayak"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["qingshui-kayak"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["qingshui-kayak"], reviews: SampleReviews.byExperienceID["qingshui-kayak"] ?? [], offers: SampleOffers.byExperienceID["qingshui-kayak"] ?? []
    )

    static let longdong = Experience(
        id: "longdong-snorkel",
        title: L("Snorkel a volcanic-rock bay an hour from Taipei", "在台北一小時外的火山岩海灣浮潛", "台北から約1時間、火山岩の湾でシュノーケリング", "타이베이에서 한 시간, 화산암 만에서 스노클링"),
        tagline: L("Rocky cliffs, clear water and schools of tropical fish.", "岩壁、清澈海水和成群的熱帶魚。", "岩の崖、透明な海、熱帯魚の群れ。", "바위 절벽, 맑은 물, 열대어 떼."),
        summary: L("The easiest way to see Taiwan's underwater world from the capital. A guide takes you along sheltered rock pools and coral patches in a marine reserve.", "從台北出發最容易看到海底世界的方式。教練會帶你沿著受保護的岩池和珊瑚區浮潛。", "台北から最も手軽に海の中の世界を見られるツアー。ガイドが海洋保護区の穏やかな岩場とサンゴのエリアを案内します。", "타이베이에서 가장 쉽게 바닷속을 볼 수 있는 방법이에요. 가이드가 해양보호구역의 잔잔한 바위 웅덩이와 산호 지대를 안내해요."),
        heroImage: images("longdong").hero,
        galleryImages: images("longdong").gallery,
        vibe: .chill, length: .halfDay, waterType: .sea, swimLevel: .basic,
        travelMinutes: [.taipei: 90],
        bestMonths: summer, durationHours: 3, priceFrom: 1300, minAge: 8,
        startTimes: ["09:00", "13:30"],
        itinerary: [
            step("09:00", "Meet at Longdong Bay Park", "龍洞灣公園集合", "龍洞湾公園に集合", "룽둥만 공원 집결"),
            step("09:20", "Gear up and practise in shallow water", "換裝並在淺水區練習", "装備を着けて浅瀬で練習", "장비 착용 후 얕은 곳에서 연습"),
            step("09:50", "Snorkel the reserve with your guide", "跟著教練在保護區浮潛", "ガイドと保護区をシュノーケリング", "가이드와 보호구역 스노클링"),
            step("11:30", "Hot shower and photos", "熱水沖澡與照片", "温水シャワーと写真", "온수 샤워와 사진")
        ],
        included: [guide, gear, insurance, photos],
        bring: [swimwear, towel, sunscreen],
        goodFor: [L("Short trips from Taipei", "從台北出發的短程旅行", "台北からの短い旅", "타이베이에서 짧은 여행"), L("Fish spotters", "喜歡看魚的人", "魚を見るのが好きな方", "물고기 관찰을 좋아하는 분")],
        place: L("Longdong Bay, Northeast Coast", "東北角龍洞灣", "東北角・龍洞湾", "북동 해안 룽둥만"),
        regionHint: L("The rocky northeast coast, 1.5 hours from Taipei", "岩岸地形的東北角，距台北約 1.5 小時", "岩場の多い北東海岸、台北から約1.5時間", "바위가 많은 북동 해안, 타이베이에서 약 1시간 30분"),
        meetingPoint: L("Longdong Bay Park entrance", "龍洞灣公園入口", "龍洞湾公園入口", "룽둥만 공원 입구"),
        operatorInfo: SampleOperators.byExperienceID["longdong-snorkel"], refundPolicy: SamplePolicies.refundByExperienceID["longdong-snorkel"], weatherPolicy: SamplePolicies.weatherByExperienceID["longdong-snorkel"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["longdong-snorkel"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["longdong-snorkel"], reviews: SampleReviews.byExperienceID["longdong-snorkel"] ?? [], offers: SampleOffers.byExperienceID["longdong-snorkel"] ?? []
    )

    static let waiao = Experience(
        id: "waiao-surf",
        title: L("Catch your first wave on a black-sand beach", "在黑沙灘站上人生第一道浪", "黒砂のビーチで初めての波に乗る", "검은 모래 해변에서 첫 파도 타기"),
        tagline: L("Gentle beach breaks with Turtle Island on the horizon.", "平緩的海浪，遠方就是龜山島。", "穏やかな波の向こうに亀山島。", "잔잔한 파도 너머로 보이는 거북섬."),
        summary: L("A two-hour beginner lesson with a coach in the water next to you. Most people stand up on the first day. Board and rash guard included.", "兩小時新手課程，教練會在水裡陪著你。大部分人第一天就能站起來。附衝浪板和防寒衣。", "コーチが水中でそばにつく2時間の初心者レッスン。ほとんどの人が初日に立てます。ボードとラッシュガード付き。", "코치가 물속에서 함께하는 2시간 초보자 강습. 대부분 첫날 일어서요. 보드와 래시가드 포함."),
        heroImage: images("waiao").hero,
        galleryImages: images("waiao").gallery,
        vibe: .thrill, length: .halfDay, waterType: .sea, swimLevel: .confident,
        travelMinutes: [.taipei: 80, .hualien: 140],
        bestMonths: warmMonths, durationHours: 2.5, priceFrom: 1500, minAge: 10,
        startTimes: ["08:00", "10:30", "14:30"],
        itinerary: [
            step("08:00", "Meet at the surf shop", "衝浪店集合", "サーフショップに集合", "서핑숍 집결"),
            step("08:15", "Beach practice: paddle and pop-up", "沙灘練習划水與起乘", "砂浜でパドルとテイクオフ練習", "해변에서 패들링·테이크오프 연습"),
            step("08:45", "In the water with your coach", "跟著教練下水", "コーチと一緒に海へ", "코치와 함께 입수"),
            step("10:30", "Rinse and rest", "沖洗休息", "シャワーと休憩", "샤워 후 휴식")
        ],
        included: [L("Surf coach", "衝浪教練", "サーフコーチ", "서핑 코치"), L("Soft-top board and rash guard", "軟板與防曬衣", "ソフトボードとラッシュガード", "소프트보드와 래시가드"), insurance],
        bring: [swimwear, towel, sunscreen],
        goodFor: [L("Adrenaline seekers", "追求刺激的人", "スリルを求める方", "스릴을 원하는 분"), L("Friends travelling together", "結伴同行的朋友", "友人同士の旅", "친구끼리 여행")],
        place: L("Wai'ao Beach, Yilan", "宜蘭外澳沙灘", "宜蘭・外澳ビーチ", "이란 와이아오 해변"),
        regionHint: L("Northeast coast, about 1 hour 20 minutes from Taipei", "東北部海岸，距台北約 1 小時 20 分", "北東海岸、台北から約1時間20分", "북동 해안, 타이베이에서 약 1시간 20분"),
        meetingPoint: L("Partner surf shop next to Wai'ao train station", "外澳火車站旁合作衝浪店", "外澳駅そばの提携サーフショップ", "와이아오역 옆 제휴 서핑숍"),
        operatorInfo: SampleOperators.byExperienceID["waiao-surf"], refundPolicy: SamplePolicies.refundByExperienceID["waiao-surf"], weatherPolicy: SamplePolicies.weatherByExperienceID["waiao-surf"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["waiao-surf"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["waiao-surf"], reviews: SampleReviews.byExperienceID["waiao-surf"] ?? [], offers: SampleOffers.byExperienceID["waiao-surf"] ?? []
    )

    // MARK: River

    static let xiuguluan = Experience(
        id: "xiuguluan-rafting",
        title: L("Raft 22 km of rapids through a marble canyon", "泛舟 22 公里，穿越大理石峽谷急流", "大理石の渓谷を22km、ラフティングで下る", "대리석 협곡 22km 래프팅"),
        tagline: L("Splash fights, rapids and a river that cuts through the mountains.", "打水仗、衝急流，還有切穿山脈的大河。", "水かけ合戦、急流、そして山を貫く大河。", "물싸움, 급류, 그리고 산을 가르는 강."),
        summary: L("Taiwan's classic river adventure. Eight people per raft, a guide at the back, and three hours of rapids between green cliffs. No swimming skills needed: you wear a life jacket and helmet the whole time.", "台灣最經典的溪流冒險。一艘船八個人、教練在船尾，在綠色峽谷間衝三小時急流。不需要會游泳，全程穿救生衣和戴頭盔。", "台湾を代表する川のアドベンチャー。1艇8人、後ろにガイド。緑の断崖の間を3時間かけて急流を下ります。ライフジャケットとヘルメットを着用するので泳げなくても大丈夫。", "대만의 대표 강 모험. 보트 한 척에 8명, 뒤에는 가이드. 초록 절벽 사이로 3시간 동안 급류를 타요. 구명조끼와 헬멧을 착용하니 수영을 못해도 괜찮아요."),
        heroImage: images("xiuguluan").hero,
        galleryImages: images("xiuguluan").gallery,
        vibe: .thrill, length: .fullDay, waterType: .river, swimLevel: .none,
        travelMinutes: [.hualien: 90, .taipei: 240],
        bestMonths: warmMonths, durationHours: 6, priceFrom: 1500, minAge: 8,
        startTimes: ["08:00"],
        itinerary: [
            step("08:00", "Meet at Ruisui rafting centre", "瑞穗泛舟中心集合", "瑞穂ラフティングセンターに集合", "루이쑤이 래프팅 센터 집결"),
            step("08:30", "Safety briefing, helmets on", "安全說明，戴上頭盔", "安全説明、ヘルメット着用", "안전 교육, 헬멧 착용"),
            step("09:00", "Raft the canyon (about 3 hours)", "泛舟穿越峽谷（約 3 小時）", "渓谷をラフティング（約3時間）", "협곡 래프팅(약 3시간)"),
            step("12:30", "Lunch by the river mouth", "在出海口吃午餐", "河口でランチ", "강 하구에서 점심"),
            step("14:00", "Shuttle back to Ruisui", "接駁車回瑞穗", "送迎車で瑞穂へ", "셔틀로 루이쑤이 복귀")
        ],
        included: [guide, L("Raft, helmet and life jacket", "橡皮艇、頭盔和救生衣", "ボート・ヘルメット・ライフジャケット", "보트·헬멧·구명조끼"), L("Lunch box", "便當午餐", "お弁当", "도시락"), insurance],
        bring: [L("Clothes that can get soaked", "可以弄濕的衣服", "濡れてもいい服", "젖어도 되는 옷"), towel, L("Sandals with straps", "有綁帶的涼鞋", "ストラップ付きサンダル", "끈 달린 샌들")],
        goodFor: [L("Groups of friends", "一群朋友", "グループ旅行", "친구 그룹"), L("Non-swimmers who want action", "不會游泳但想要刺激的人", "泳げないけど刺激が欲しい方", "수영은 못해도 짜릿함을 원하는 분")],
        place: L("Xiuguluan River, Hualien", "花蓮秀姑巒溪", "花蓮・秀姑巒渓", "화롄 슈구롼강"),
        regionHint: L("Between the mountains and the east coast, 1.5 hours south of Hualien", "位於山脈與東海岸之間，花蓮往南 1.5 小時", "山と東海岸の間、花蓮から南へ1.5時間", "산과 동해안 사이, 화롄에서 남쪽으로 1시간 30분"),
        meetingPoint: L("Ruisui rafting service centre", "瑞穗泛舟服務中心", "瑞穂ラフティングサービスセンター", "루이쑤이 래프팅 서비스 센터"),
        operatorInfo: SampleOperators.byExperienceID["xiuguluan-rafting"], refundPolicy: SamplePolicies.refundByExperienceID["xiuguluan-rafting"], weatherPolicy: SamplePolicies.weatherByExperienceID["xiuguluan-rafting"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["xiuguluan-rafting"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["xiuguluan-rafting"], reviews: SampleReviews.byExperienceID["xiuguluan-rafting"] ?? [], offers: SampleOffers.byExperienceID["xiuguluan-rafting"] ?? []
    )

    static let wulai = Experience(
        id: "wulai-canyoning",
        title: L("Climb up a jungle river, then jump into its pools", "沿著叢林溪谷往上爬，再跳進深潭", "ジャングルの渓谷を遡って、滝つぼへダイブ", "정글 계곡을 거슬러 올라 폭포 웅덩이로 점프"),
        tagline: L("Waterfalls, natural slides and jade-green pools an hour from Taipei.", "台北一小時外的瀑布、天然滑水道和翠綠深潭。", "台北から1時間、滝と天然スライダーと翡翠色の滝つぼ。", "타이베이에서 한 시간, 폭포·천연 슬라이드·비취색 웅덩이."),
        summary: L("River tracing is Taiwan's favourite summer sport: you walk, scramble and swim up a river instead of hiking beside it. Helmets, wetsuits and grippy shoes are provided; jumps are always optional.", "溯溪是台灣夏天最受歡迎的運動：不是沿著河邊走，而是在河裡往上走、攀爬和游泳。提供頭盔、防寒衣和防滑鞋，跳水一律自由參加。", "「溯渓（そけい）」は台湾の夏の定番スポーツ。川沿いを歩くのではなく、川の中を歩き、よじ登り、泳いで遡ります。ヘルメット・ウェットスーツ・滑りにくい靴を用意。飛び込みは自由参加です。", "계곡 트레킹(쑤시)은 대만 여름 인기 스포츠예요. 강가를 걷는 대신 강 속을 걷고, 오르고, 헤엄쳐 올라가요. 헬멧·웻슈트·미끄럼 방지 신발 제공, 다이빙은 선택이에요."),
        heroImage: images("wulai").hero,
        galleryImages: images("wulai").gallery,
        vibe: .thrill, length: .halfDay, waterType: .river, swimLevel: .basic,
        travelMinutes: [.taipei: 60],
        bestMonths: summer, durationHours: 4, priceFrom: 1700, minAge: 12,
        startTimes: ["08:30", "13:00"],
        itinerary: [
            step("08:30", "Meet at Xindian MRT station", "新店捷運站集合", "MRT新店駅に集合", "MRT 신뎬역 집결"),
            step("09:30", "Gear up at the trailhead", "在溪口換裝", "入渓地点で装備を着用", "입구에서 장비 착용"),
            step("10:00", "Trace the river: wade, climb, slide", "溯溪：涉水、攀爬、滑水", "溯渓：渡渉・クライミング・スライダー", "계곡 트레킹: 걷기·오르기·슬라이드"),
            step("12:30", "Back to the MRT", "回到捷運站", "MRT駅へ戻る", "MRT역으로 복귀")
        ],
        included: [guide, L("Helmet, wetsuit, river shoes", "頭盔、防寒衣、溯溪鞋", "ヘルメット・ウェットスーツ・沢靴", "헬멧·웻슈트·계곡 신발"), L("Transfer from the MRT", "捷運站接駁", "MRT駅からの送迎", "MRT역 픽업"), insurance],
        bring: [swimwear, towel, L("Snacks and water", "點心和飲用水", "おやつと飲み水", "간식과 물")],
        goodFor: [L("Outdoor lovers", "熱愛戶外的人", "アウトドア好き", "아웃도어 애호가"), L("Something you can't do back home", "想體驗在家鄉做不到的事", "地元ではできない体験をしたい方", "고향에서 못 해 본 걸 하고 싶은 분")],
        place: L("Wulai mountain streams, New Taipei", "新北烏來山區溪谷", "新北・烏来の渓谷", "신베이 우라이 계곡"),
        regionHint: L("Forested mountains just south of Taipei", "台北南邊的森林山區", "台北のすぐ南の森の山あい", "타이베이 바로 남쪽의 숲속 산간"),
        meetingPoint: L("Xindian MRT station, Exit 1", "捷運新店站 1 號出口", "MRT新店駅1番出口", "MRT 신뎬역 1번 출구"),
        operatorInfo: SampleOperators.byExperienceID["wulai-canyoning"], refundPolicy: SamplePolicies.refundByExperienceID["wulai-canyoning"], weatherPolicy: SamplePolicies.weatherByExperienceID["wulai-canyoning"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["wulai-canyoning"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["wulai-canyoning"], reviews: SampleReviews.byExperienceID["wulai-canyoning"] ?? [], offers: SampleOffers.byExperienceID["wulai-canyoning"] ?? []
    )

    static let bitan = Experience(
        id: "bitan-sup",
        title: L("Paddleboard under a suspension bridge, 30 minutes from Taipei", "在吊橋下划 SUP，離台北只要 30 分鐘", "台北から30分、吊り橋の下でSUP", "타이베이에서 30분, 현수교 아래 SUP"),
        tagline: L("Flat green water, cliffs and a city escape by metro.", "平靜的綠色河面、岩壁，搭捷運就能逃離城市。", "穏やかな緑の水面と岩壁。MRTで行ける都会からの小旅行。", "잔잔한 초록 물결과 절벽, 지하철로 떠나는 도시 탈출."),
        summary: L("Learn stand-up paddleboarding on calm river water at the end of a metro line. Perfect for a first try or a relaxed sunset session.", "在捷運終點站旁的平靜河面學站立划槳。適合第一次嘗試，或來場悠閒的夕陽 SUP。", "MRTの終点にある穏やかな川でスタンドアップパドルを体験。初めての方にも、夕日のんびりSUPにもぴったり。", "지하철 종점 근처의 잔잔한 강에서 SUP를 배워요. 첫 도전이나 여유로운 노을 패들링에 딱이에요."),
        heroImage: images("bitan").hero,
        galleryImages: images("bitan").gallery,
        vibe: .chill, length: .halfDay, waterType: .river, swimLevel: .basic,
        travelMinutes: [.taipei: 30],
        bestMonths: Set(3...11), durationHours: 2, priceFrom: 1000, minAge: 8,
        startTimes: ["09:00", "15:30"],
        itinerary: [
            step("15:30", "Meet by the suspension bridge", "吊橋旁集合", "吊り橋のたもとに集合", "현수교 옆 집결"),
            step("15:45", "Balance lesson on land", "岸上平衡教學", "陸上でバランス練習", "육지에서 균형 연습"),
            step("16:15", "Paddle the river and cliffs", "沿河划到岩壁下", "川と岩壁沿いをパドリング", "강과 절벽을 따라 패들링"),
            step("17:30", "Sunset float, back to shore", "看夕陽漂浮，回到岸上", "夕日を眺めて岸へ戻る", "노을 보며 복귀")
        ],
        included: [L("SUP coach", "SUP 教練", "SUPコーチ", "SUP 코치"), L("Board, paddle and life jacket", "板子、槳和救生衣", "ボード・パドル・ライフジャケット", "보드·패들·구명조끼"), insurance],
        bring: [swimwear, towel, L("Phone pouch", "手機防水袋", "スマホ防水ケース", "휴대폰 방수팩")],
        goodFor: [L("A first taste of water sports", "第一次嘗試水上活動", "初めての水上アクティビティ", "첫 수상 스포츠"), L("A free afternoon in Taipei", "在台北有空的下午", "台北での空いた午後", "타이베이에서 한가한 오후")],
        place: L("Bitan, Xindian", "新店碧潭", "新店・碧潭", "신뎬 비탄"),
        regionHint: L("At the end of the green MRT line, south Taipei", "台北南邊，捷運綠線終點", "台北南部、MRT緑線の終点", "타이베이 남쪽, MRT 그린라인 종점"),
        meetingPoint: L("West bank of Bitan Suspension Bridge", "碧潭吊橋西岸", "碧潭吊橋の西岸", "비탄 현수교 서쪽 강변"),
        operatorInfo: SampleOperators.byExperienceID["bitan-sup"], refundPolicy: SamplePolicies.refundByExperienceID["bitan-sup"], weatherPolicy: SamplePolicies.weatherByExperienceID["bitan-sup"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["bitan-sup"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["bitan-sup"], reviews: SampleReviews.byExperienceID["bitan-sup"] ?? [], offers: SampleOffers.byExperienceID["bitan-sup"] ?? []
    )

    // MARK: Lake

    static let sunMoonLake = Experience(
        id: "sunmoonlake-sup",
        title: L("Paddleboard a mountain lake at sunrise", "日出時在高山湖泊上划 SUP", "朝日の山上湖でSUP", "해 뜰 무렵 산정 호수에서 SUP"),
        tagline: L("Mist on the water, mountains all around, nobody else awake.", "湖面起霧、群山環繞，整個湖還在沉睡。", "湖面に霧、四方に山、まだ誰も起きていない。", "물 위의 안개, 사방의 산, 아무도 깨지 않은 시간."),
        summary: L("Taiwan's most famous lake is at its most magical before the tour boats start. Glide across glassy water as the sun comes up over the hills, then have breakfast by the shore.", "台灣最有名的湖泊，在遊船出動前最迷人。看著太陽從山後升起，在如鏡的湖面上滑行，最後在湖邊吃早餐。", "台湾でいちばん有名な湖は、遊覧船が出る前がいちばん幻想的。山から昇る朝日を眺めながら鏡のような湖面をすべり、湖畔で朝食を。", "대만에서 가장 유명한 호수는 유람선이 뜨기 전이 가장 신비로워요. 산 위로 해가 뜨는 걸 보며 거울 같은 수면을 미끄러지고, 호숫가에서 아침을 먹어요."),
        heroImage: images("sunmoonlake").hero,
        galleryImages: images("sunmoonlake").gallery,
        vibe: .chill, length: .halfDay, waterType: .lake, swimLevel: .basic,
        travelMinutes: [.taichung: 90, .kaohsiung: 180, .taipei: 210],
        bestMonths: Set(3...11), durationHours: 3, priceFrom: 1500, minAge: 8,
        startTimes: ["05:30"],
        itinerary: [
            step("05:30", "Meet at the lakeside pier", "湖畔碼頭集合", "湖畔の桟橋に集合", "호숫가 선착장 집결"),
            step("05:45", "Quick balance lesson", "簡單平衡教學", "簡単なバランス練習", "간단한 균형 연습"),
            step("06:00", "Sunrise paddle across the lake", "划向湖心看日出", "朝日を見ながら湖をパドリング", "일출 보며 호수 패들링"),
            step("07:45", "Breakfast by the water", "湖邊早餐", "湖畔で朝食", "호숫가 아침 식사")
        ],
        included: [L("SUP coach", "SUP 教練", "SUPコーチ", "SUP 코치"), L("Board, paddle and life jacket", "板子、槳和救生衣", "ボード・パドル・ライフジャケット", "보드·패들·구명조끼"), L("Breakfast", "早餐", "朝食", "아침 식사"), photos],
        bring: [swimwear, L("A warm layer for the early morning", "清晨保暖的外套", "早朝用の羽織りもの", "새벽용 겉옷"), towel],
        goodFor: [L("Couples", "情侶", "カップル", "커플"), L("Early risers and photographers", "早起的人和攝影愛好者", "早起きさんと写真好き", "아침형 인간과 사진가")],
        place: L("Sun Moon Lake", "日月潭", "日月潭", "르웨탄(일월담)"),
        regionHint: L("A mountain lake in central Taiwan, 1.5 hours from Taichung", "台灣中部的高山湖泊，距台中約 1.5 小時", "台湾中部の山上湖、台中から約1.5時間", "대만 중부의 산정 호수, 타이중에서 약 1시간 30분"),
        meetingPoint: L("Shuishe Pier, Sun Moon Lake", "日月潭水社碼頭", "日月潭・水社埠頭", "르웨탄 수이서 선착장"),
        operatorInfo: SampleOperators.byExperienceID["sunmoonlake-sup"], refundPolicy: SamplePolicies.refundByExperienceID["sunmoonlake-sup"], weatherPolicy: SamplePolicies.weatherByExperienceID["sunmoonlake-sup"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["sunmoonlake-sup"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["sunmoonlake-sup"], reviews: SampleReviews.byExperienceID["sunmoonlake-sup"] ?? [], offers: SampleOffers.byExperienceID["sunmoonlake-sup"] ?? []
    )

    // MARK: Hot spring

    static let jiaoxi = Experience(
        id: "jiaoxi-hotspring",
        title: L("Soak in clear hot springs after a day in the city", "離開城市，泡一場清澈的溫泉", "都会を離れて、透明な温泉でひと休み", "도시를 벗어나 맑은 온천에 몸 담그기"),
        tagline: L("Free foot baths, private tubs and hot-spring ramen.", "免費泡腳池、私人湯屋和溫泉拉麵。", "無料の足湯、貸切風呂、温泉ラーメン。", "무료 족욕, 프라이빗 탕, 온천 라멘."),
        summary: L("A hot-spring town one hour from Taipei by bus. Start with the public foot baths, soak in a private tub, then try vegetables grown in hot-spring water. Comfortable all year, best on cool days.", "搭巴士離台北一小時的溫泉小鎮。先泡公共泡腳池，再到私人湯屋，最後吃用溫泉水種的蔬菜。一年四季都舒服，涼爽的日子最棒。", "台北からバスで1時間の温泉街。公共の足湯から始めて、貸切風呂でゆっくり、温泉水で育てた野菜も味わいます。一年中楽しめて、涼しい日が特におすすめ。", "타이베이에서 버스로 한 시간 거리의 온천 마을. 무료 족욕으로 시작해 프라이빗 탕에서 쉬고, 온천수로 키운 채소도 맛봐요. 사계절 좋지만 선선한 날이 최고예요."),
        heroImage: images("jiaoxi").hero,
        galleryImages: images("jiaoxi").gallery,
        vibe: .chill, length: .halfDay, waterType: .hotSpring, swimLevel: .none,
        travelMinutes: [.taipei: 60, .hualien: 120],
        bestMonths: allYear, durationHours: 3, priceFrom: 900, minAge: 0,
        startTimes: ["10:00", "14:00", "18:00"],
        itinerary: [
            step("14:00", "Meet at Jiaoxi bus station", "礁溪轉運站集合", "礁渓バスターミナルに集合", "자오시 버스터미널 집결"),
            step("14:15", "Foot bath in the hot-spring park", "溫泉公園泡腳", "温泉公園で足湯", "온천 공원에서 족욕"),
            step("15:00", "60-minute private tub", "60 分鐘私人湯屋", "60分の貸切風呂", "60분 프라이빗 탕"),
            step("16:30", "Hot-spring vegetable snack", "溫泉蔬菜小吃", "温泉野菜の軽食", "온천 채소 간식")
        ],
        included: [L("Private tub for 60 minutes", "60 分鐘私人湯屋", "貸切風呂60分", "프라이빗 탕 60분"), L("Towel set", "毛巾組", "タオルセット", "수건 세트"), L("Local host", "在地導覽", "現地ホスト", "현지 호스트")],
        bring: [L("Hair tie", "髮圈", "ヘアゴム", "머리끈"), L("Water to drink", "飲用水", "飲み水", "마실 물")],
        goodFor: [L("Rainy or cold days", "下雨或天冷的日子", "雨の日や寒い日", "비 오거나 추운 날"), L("Tired legs after sightseeing", "觀光後腿很酸的人", "観光で疲れた足に", "관광 후 지친 다리")],
        place: L("Jiaoxi, Yilan", "宜蘭礁溪", "宜蘭・礁渓", "이란 자오시"),
        regionHint: L("A hot-spring town 1 hour from Taipei by highway bus", "搭國道客運離台北一小時的溫泉小鎮", "高速バスで台北から1時間の温泉街", "고속버스로 타이베이에서 1시간 거리의 온천 마을"),
        meetingPoint: L("Jiaoxi Bus Station", "礁溪轉運站", "礁渓バスターミナル", "자오시 버스터미널"),
        operatorInfo: SampleOperators.byExperienceID["jiaoxi-hotspring"], refundPolicy: SamplePolicies.refundByExperienceID["jiaoxi-hotspring"], weatherPolicy: SamplePolicies.weatherByExperienceID["jiaoxi-hotspring"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["jiaoxi-hotspring"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["jiaoxi-hotspring"], reviews: SampleReviews.byExperienceID["jiaoxi-hotspring"] ?? [], offers: SampleOffers.byExperienceID["jiaoxi-hotspring"] ?? []
    )

    static let guanziling = Experience(
        id: "guanziling-mud",
        title: L("Bathe in rare grey mud hot springs", "泡一場罕見的灰色泥漿溫泉", "珍しい灰色の泥湯につかる", "희귀한 회색 진흙 온천욕"),
        tagline: L("Silky mud water, a fire that burns out of a spring, mountain views.", "絲滑的泥漿泉水、從泉水中冒出的火焰、山景。", "なめらかな泥の湯、湧き水から燃える火、山の景色。", "부드러운 진흙 온천, 샘에서 타오르는 불, 산 풍경."),
        summary: L("One of only a few mud hot springs in the world. Spend a slow day in the hills: soak in the mineral mud water, see the 'water and fire' spring where gas burns over water, and eat local chicken.", "全世界少數的泥漿溫泉之一。在山裡度過悠閒的一天：泡礦物泥漿溫泉、看水上冒火的「水火同源」，再吃一頓在地甕仔雞。", "世界でも数少ない泥湯のひとつ。山あいでのんびり過ごす一日：ミネラルたっぷりの泥湯につかり、水の上で炎が燃える「水火同源」を見て、名物の鶏料理を味わいます。", "세계에 몇 안 되는 진흙 온천 중 하나. 산속에서 느긋한 하루: 미네랄 진흙 온천에 몸을 담그고, 물 위에서 불이 타는 '수화동원'을 보고, 현지 닭 요리를 먹어요."),
        heroImage: images("guanziling").hero,
        galleryImages: images("guanziling").gallery,
        vibe: .chill, length: .fullDay, waterType: .hotSpring, swimLevel: .none,
        travelMinutes: [.kaohsiung: 75, .taichung: 120],
        bestMonths: allYear, durationHours: 7, priceFrom: 1100, minAge: 0,
        startTimes: ["09:30"],
        itinerary: [
            step("09:30", "Pick-up at Xinying train station", "新營火車站接駁", "新営駅でピックアップ", "신잉역 픽업"),
            step("10:30", "Water-and-fire spring and hill walk", "水火同源與山間散步", "水火同源と山歩き", "수화동원과 산책"),
            step("12:00", "Lunch: famous jar-roasted chicken", "午餐：甕仔雞", "ランチ：名物の甕焼きチキン", "점심: 항아리 통닭"),
            step("13:30", "Mud hot-spring soak", "泡泥漿溫泉", "泥湯で入浴", "진흙 온천욕"),
            step("16:00", "Back to the station", "回到車站", "駅へ戻る", "역으로 복귀")
        ],
        included: [L("Hot-spring entry", "溫泉門票", "温泉入浴料", "온천 입장료"), L("Lunch", "午餐", "昼食", "점심"), L("Transfers from the train station", "火車站來回接駁", "駅からの往復送迎", "역 왕복 픽업")],
        bring: [swimwear, towel, L("Old swimwear (mud can stain)", "舊泳衣（泥漿可能染色）", "古い水着（泥で色がつくことも）", "오래된 수영복(진흙 얼룩 주의)")],
        goodFor: [L("Something truly unusual", "想體驗特別事物的人", "ほかにない体験をしたい方", "특별한 경험을 원하는 분"), L("Slow travellers", "喜歡慢旅行的人", "スローな旅が好きな方", "느린 여행을 좋아하는 분")],
        place: L("Guanziling, Tainan", "台南關子嶺", "台南・関子嶺", "타이난 관쯔링"),
        regionHint: L("Hills of southern Taiwan, about 1 hour 15 minutes from Kaohsiung", "台灣南部山區，距高雄約 1 小時 15 分", "台湾南部の丘陵地、高雄から約1時間15分", "대만 남부 산간, 가오슝에서 약 1시간 15분"),
        meetingPoint: L("Xinying train station, front exit", "新營火車站前站", "新営駅正面口", "신잉역 정문"),
        operatorInfo: SampleOperators.byExperienceID["guanziling-mud"], refundPolicy: SamplePolicies.refundByExperienceID["guanziling-mud"], weatherPolicy: SamplePolicies.weatherByExperienceID["guanziling-mud"], minGuestsToRun: SamplePolicies.minimumGuestsByExperienceID["guanziling-mud"] ?? 1,
        stayTip: SampleStayTips.byExperienceID["guanziling-mud"], reviews: SampleReviews.byExperienceID["guanziling-mud"] ?? [], offers: SampleOffers.byExperienceID["guanziling-mud"] ?? []
    )
}
