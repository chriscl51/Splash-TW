import Foundation
import CoreModels

// Ref: tone and common complaints from public KKday/Klook reviews; every reviewer and text is made up.
// Photos are NOT included: each `review_*` name is an empty slot to fill in the Assets catalog.
enum SampleReviews {
    private struct Entry {
        let name: String
        let country: String
        let rating: Int
        let language: AppLanguage
        let month: Int
        let day: Int
        let hasPhoto: Bool
        let text: String
    }

    private static func e(
        _ name: String, _ country: String, _ rating: Int, _ language: AppLanguage,
        _ month: Int, _ day: Int, photo: Bool = false, _ text: String
    ) -> Entry {
        Entry(name: name, country: country, rating: rating, language: language,
              month: month, day: day, hasPhoto: photo, text: text)
    }

    /// Numbers reviews 1...n; trip dates are Taipei days in 2026.
    private static func reviews(_ experienceID: String, _ entries: [Entry]) -> [Review] {
        entries.enumerated().map { index, entry in
            let number = index + 1
            return Review(
                id: "\(experienceID)-\(number)",
                experienceID: experienceID,
                displayName: entry.name,
                countryCode: entry.country,
                rating: entry.rating,
                text: entry.text,
                language: entry.language,
                tripDate: TaipeiTime.calendar.date(from: DateComponents(year: 2026, month: entry.month, day: entry.day))!,
                photoNames: entry.hasPhoto ? ["review_\(experienceID)_\(number)"] : [],
                isVerifiedBooking: true,
                isSampleData: true
            )
        }
    }

    static let byExperienceID: [String: [Review]] = [
        // Season: April–October.
        "xiaoliuqiu-turtles": reviews("xiaoliuqiu-turtles", [
            e("Mia K.", "US", 5, .en, 7, 12, photo: true, "Saw five turtles in the first twenty minutes. The guide kept our group small and made sure nobody touched them. Best day of our Taiwan trip."),
            e("Yi-Chun C.", "TW", 5, .zh, 6, 21, photo: true, "教練很有耐心，第一次浮潛也不怕。海龜就在身邊游過去，水超清楚！"),
            e("Haruka S.", "JP", 5, .ja, 8, 3, "ガイドさんが日本語を少し話せて安心でした。ウミガメを何匹も見られて感動しました。"),
            e("Ji-woo K.", "KR", 4, .ko, 5, 17, "거북이를 정말 가까이서 봤어요. 점심도 맛있었지만 일정이 조금 빡빡했어요."),
            e("Tom H.", "GB", 3, .en, 8, 15, "Turtles were amazing, but the ferry from Donggang was packed on a Saturday and we queued almost 40 minutes to get back. Go on a weekday if you can."),
            e("Wei-Ting H.", "TW", 4, .zh, 9, 6, "海龜很多，照片拍得很漂亮。回程渡輪人很多，要排一下隊。"),
            e("Sophie L.", "AU", 5, .en, 10, 4, photo: true, "Calm water, clear visibility and a guide who clearly loves the turtles. The underwater photos were a lovely bonus."),
            e("Kenta M.", "JP", 4, .ja, 7, 26, "海はとてもきれいでした。夏休みでフェリーが混んでいたので、平日がおすすめです。"),
            e("Seo-yeon L.", "KR", 5, .ko, 6, 7, photo: true, "수영을 잘 못하는데도 구명조끼 덕분에 편하게 즐겼어요. 거북이 최고!"),
            e("Daniel R.", "SG", 5, .en, 4, 25, "Went in late April before the summer crowds. Quiet island, turtles everywhere, very well organised.")
        ]),
        // Season: March–November.
        "kenting-reef": reviews("kenting-reef", [
            e("Emma W.", "CA", 5, .en, 5, 9, photo: true, "Clownfish, parrotfish and a reef that starts right from the shore. Small group, great briefing."),
            e("Hsin-Yi W.", "TW", 4, .zh, 7, 4, "珊瑚很漂亮，教練解說仔細。夏天太陽很大，記得多擦防曬。"),
            e("Ayaka N.", "JP", 5, .ja, 9, 12, photo: true, "透明度が高くて魚がたくさん。器材もきれいでした。"),
            e("Hyun-woo C.", "KR", 4, .ko, 6, 14, "물이 맑고 물고기가 많아요. 다만 오후 회차는 파도가 조금 있었어요."),
            e("Lucas M.", "DE", 3, .en, 10, 18, "Nice reef, but the 08:30 start meant leaving Kaohsiung before 6. Stay in Hengchun the night before - I wish we had."),
            e("Pei-Shan L.", "TW", 5, .zh, 8, 22, "帶小孩去也很安全，教練全程拉著浮板。"),
            e("Olivia B.", "US", 4, .en, 4, 11, "Water was still a bit cool in April but the wetsuit helped. Lots of fish."),
            e("Riku Y.", "JP", 5, .ja, 11, 1, "11月でも水温がちょうどよく、混雑もなくて最高でした。")
        ]),
        // Season: April–October.
        "guishan-whales": reviews("guishan-whales", [
            e("Chloe D.", "FR", 5, .en, 7, 19, photo: true, "We saw a pod of spinner dolphins jumping next to the boat, then circled the island. Unforgettable."),
            e("Chun-Hao L.", "TW", 4, .zh, 8, 9, "看到一大群飛旋海豚！船上有點晃，容易暈船的人記得先吃藥。"),
            e("Mai K.", "JP", 4, .ja, 6, 28, "イルカに会えました。波が少しあって船酔いしかけました。"),
            e("Da-eun J.", "KR", 5, .ko, 9, 20, photo: true, "돌고래를 세 번이나 봤어요. 가이드 설명도 재미있었어요."),
            e("James P.", "AU", 3, .en, 10, 11, "Only saw dolphins briefly - the sea was choppy and the wind got cold on deck in October. The crew was honest that sightings aren't guaranteed."),
            e("Ya-Ting C.", "TW", 5, .zh, 5, 23, "龜山島近看好壯觀，還看到海豚，值回票價。"),
            e("Noah S.", "US", 4, .en, 7, 5, "Great crew and lots of dolphins. Check-in is 30 minutes early, so we stayed in Jiaoxi the night before.")
        ]),
        // Season: May–October.
        "qingshui-kayak": reviews("qingshui-kayak", [
            e("Ella F.", "GB", 5, .en, 6, 13, photo: true, "Paddling under the cliffs at sunrise is something else. Turquoise water, huge mountains, tiny us."),
            e("Shu-Fen H.", "TW", 3, .zh, 8, 29, "風景很美，但 06:30 集合要很早起床，從花蓮市區開過去要 40 分鐘。建議住新城。"),
            e("Sota I.", "JP", 5, .ja, 7, 18, "断崖の景色は圧巻。初心者でもガイドが丁寧に教えてくれました。"),
            e("Ye-jin H.", "KR", 4, .ko, 9, 5, "풍경은 최고예요. 생각보다 팔이 많이 아팠어요."),
            e("Ben C.", "NZ", 5, .en, 10, 3, "Calm morning, glassy water, and the guide picked a perfect line along the cliffs."),
            e("Kai-Wen T.", "TW", 4, .zh, 5, 30, photo: true, "海水顏色超美，拍照很好看。中午太陽大，選早場比較舒服。")
        ]),
        // Season: March–November.
        "sunmoonlake-sup": reviews("sunmoonlake-sup", [
            e("Grace L.", "US", 5, .en, 4, 18, photo: true, "Mist on the lake, the sun coming up over the mountains, total silence. Worth the alarm."),
            e("Ming-Hsuan K.", "TW", 3, .zh, 11, 14, "日出很美，但 05:30 集合真的很早，11 月清晨湖面風很冷，記得帶外套。"),
            e("Nanami O.", "JP", 5, .ja, 5, 2, "朝霧の湖が幻想的でした。水社に泊まったので集合も楽でした。"),
            e("Soo-ah Y.", "KR", 5, .ko, 6, 20, photo: true, "일출 보면서 패들보드라니, 인생 사진 건졌어요."),
            e("Jack T.", "GB", 4, .en, 9, 27, "Beautiful morning. The 05:30 start is brutal if you're not staying at Shuishe - we were, and it was fine."),
            e("Hui-Min T.", "TW", 5, .zh, 7, 11, "教練很細心，第一次站上板子也沒落水。"),
            e("Takumi H.", "JP", 4, .ja, 10, 10, "景色は最高。少し風があって戻るのが大変でした。"),
            e("Isabelle M.", "CA", 5, .en, 8, 8, "Glassy water and a guide who took great photos of us. Highlight of central Taiwan."),
            e("Joon-ho L.", "KR", 4, .ko, 3, 28, "3월 새벽은 꽤 추웠지만 풍경이 그걸 다 잊게 해줬어요.")
        ]),
        // Season: April–October.
        "xiuguluan-rafting": reviews("xiuguluan-rafting", [
            e("Ryan O.", "US", 5, .en, 7, 25, photo: true, "Twenty-plus rapids, water fights with the other boats, and lunch by the river. So much fun."),
            e("Ching-Yi W.", "TW", 5, .zh, 8, 16, "全程笑不停！教練很會帶氣氛，安全說明也很清楚。"),
            e("Yuto K.", "JP", 4, .ja, 6, 6, "楽しかったけど一日がかりでかなり疲れました。瑞穂に泊まって正解。"),
            e("Min-seo K.", "KR", 4, .ko, 9, 13, "재밌었어요. 다만 계속 물에 젖어서 마지막엔 좀 추웠어요."),
            e("Hannah G.", "DE", 3, .en, 10, 24, "Fun rapids, but it's a long day and the late-October water was colder than expected. Bring a dry layer for the ride back."),
            e("Chien-Hung L.", "TW", 5, .zh, 5, 9, photo: true, "泛舟加上瑞穗溫泉，完美的一天。"),
            e("Liam K.", "AU", 5, .en, 7, 4, "Proper rapids, safe guides, and the river canyon scenery is spectacular.")
        ]),
        // Season: May–October.
        "wulai-canyoning": reviews("wulai-canyoning", [
            e("Zoe A.", "SG", 5, .en, 7, 14, photo: true, "Jumping into green pools and sliding down rocks just an hour from Taipei. The guides were super safety-focused."),
            e("Yu-Han C.", "TW", 4, .zh, 8, 2, "溪水很涼很舒服，跳水很刺激。山路有點長要走。"),
            e("Rina F.", "JP", 5, .ja, 6, 27, "滝つぼへのジャンプが最高でした。ガイドさんがとても頼もしかったです。"),
            e("Tae-yang P.", "KR", 4, .ko, 9, 19, "재밌었는데 생각보다 체력이 많이 필요해요."),
            e("Matt J.", "US", 5, .en, 10, 5, "Small group, great guides, and the canyon was quiet on a weekday."),
            e("Ting-Yu H.", "TW", 3, .zh, 5, 24, "5 月溪水還有點冰，跳完一直發抖。行程本身很好玩。")
        ]),
        // Season: all year.
        "jiaoxi-hotspring": reviews("jiaoxi-hotspring", [
            e("Anna P.", "GB", 5, .en, 1, 17, photo: true, "Perfect after a cold, rainy morning in Taipei. Clear, odourless water and the foot-bath street afterwards."),
            e("Chia-Hui L.", "TW", 5, .zh, 2, 14, "泡完全身暖呼呼，泉水無味很舒服。"),
            e("Misaki T.", "JP", 5, .ja, 3, 8, "台北から近くて気軽に行けます。お湯がやわらかくて最高。"),
            e("Ji-hoon S.", "KR", 4, .ko, 11, 22, "온천 물이 좋아요. 주말이라 조금 붐볐어요."),
            e("Michael N.", "US", 3, .en, 12, 1, "The water was great, but the walk from the bus station in the December wind and rain was cold. Bring an umbrella."),
            e("Hsiao-Ting C.", "TW", 4, .zh, 10, 25, "交通很方便，下了客運走路就到。週末人比較多。"),
            e("Yui A.", "JP", 4, .ja, 4, 12, "気持ちよかったです。もう少し長く入っていたかった。"),
            e("Sarah V.", "NL", 5, .en, 6, 7, "Even in summer the evening soak was lovely. An easy half day from Taipei.")
        ]),
        // Fewer than 5 reviews below, so cards hide the rating.
        // Season: May–October.
        "longdong-snorkel": reviews("longdong-snorkel", [
            e("Kevin L.", "HK", 5, .zh, 7, 20, "東北角的海水好清，看到好多熱帶魚。"),
            e("Hina W.", "JP", 4, .ja, 8, 23, "岩場の海でお魚がたくさん。足元が滑るので注意。"),
            e("Chris M.", "US", 4, .en, 9, 6, "Clear water and lots of fish. Rocky entry, so the reef shoes they lend you are a must.")
        ]),
        // Season: April–October.
        "waiao-surf": reviews("waiao-surf", [
            e("Jessica H.", "AU", 5, .en, 6, 21, photo: true, "Stood up on my third wave! Patient instructors and a sandy beach with a view of Turtle Island."),
            e("Po-Yu C.", "TW", 4, .zh, 8, 8, "教練很會教，第一次就站起來了。隔天全身痠痛。"),
            e("Eun-bi K.", "KR", 5, .ko, 7, 12, "처음인데도 일어섰어요! 강사님 최고."),
            e("Shun N.", "JP", 3, .ja, 10, 17, "10月は北東の風で波が荒く、ほとんど立てませんでした。夏がおすすめ。")
        ]),
        // Season: March–November.
        "bitan-sup": reviews("bitan-sup", [
            e("Laura S.", "CA", 4, .en, 4, 4, "An easy escape from the city right off the MRT. Calm water, but the weekend crowd on the bank was noisy."),
            e("Yi-Ling W.", "TW", 5, .zh, 9, 26, photo: true, "傍晚場看夕陽很漂亮，捷運就到超方便。"),
            e("Do-hyun K.", "KR", 4, .ko, 5, 16, "도심에서 가까워서 좋아요. 초보자도 쉽게 탈 수 있어요.")
        ]),
        // Season: all year.
        "guanziling-mud": reviews("guanziling-mud", [
            e("Mei-Ling H.", "TW", 5, .zh, 1, 10, "泥漿溫泉泡完皮膚滑滑的，冬天去剛好。"),
            e("Oliver W.", "GB", 4, .en, 11, 29, "An unusual grey mud spring and a nice slow day. It's a long full day with the transfer from Xinying.")
        ])
    ]
}
