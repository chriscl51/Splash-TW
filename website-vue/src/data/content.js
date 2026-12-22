// 網站上會重複出現的內容都放在這裡：改這個檔案就能更新網頁，不用動版面。

export const navProduct = [
  { href: '#problem', label: '問題' },
  { href: '#features', label: '功能' },
  { href: '#demo', label: '截圖' },
  { href: '#presskit', label: 'Press Kit' },
]
export const navReport = [
  { href: '#journey', label: '01 構想' },
  { href: '#architecture', label: '02 架構' },
  { href: '#ui', label: '03 UI' },
  { href: '#agent', label: '04 Agent' },
  { href: '#reflection', label: '05 反思' },
]

export const values = [
  { icon: '📸', title: '照片先說話', text: '每個體驗都用一張全螢幕照片和「動詞＋畫面」的標題呈現，例如「和野生海龜一起游泳」。地名只是補充資訊，放在最後。' },
  { icon: '✨', title: '3 張照片，配對你的心情', text: '不知道要選什麼？回答 3 題照片選擇題（想要哪種水、什麼感覺、多少時間），立刻得到 3 個推薦。' },
  { icon: '🎟️', title: '一頁完成預訂', text: '日期 → 時段 → 人數 → 付款，全部在同一頁。完成後直接拿到 QR 票券，出發前還會收到提醒。' },
]

export const features = [
  { icon: '🌊', title: '探索：全螢幕照片牆', paras: ['往上滑看下一個體驗，點進去看細節。可以用感覺來篩選：水域類型、時段、人數、預算、交通時間、日期。每張卡片會顯示最近一個還有名額的場次。', '<b>找不到結果時</b>，App 會建議放寬哪一個條件能找回最多結果，不會只丟給你一個空白頁。'] },
  { icon: '✨', title: '配對：照片心理測驗', paras: ['三題照片選擇：哪一種水在召喚你？（大海、溪谷、湖泊、溫泉）你想要什麼樣的感覺？你有多少時間？依照片代表的特質排序，推薦最適合的 3 個體驗。'] },
  { icon: '📖', title: '體驗詳情：先說你會做什麼', paras: ['第一件事就回答「我會做什麼？」，接著是當天行程、包含項目、要帶什麼、退款與天候政策和評價。地名和集合地點放在最後，看完前面的內容，它才有意義。'] },
  { icon: '🎟️', title: '一頁預訂與 QR 票券', paras: ['在探索頁選過的日期、人數會自動帶入預訂頁。完成付款（目前為示範流程，不會真的扣款）後，自動跳到「我的行程」顯示票券。'] },
  { icon: '🗓️', title: '我的行程：改期、取消、提醒', paras: ['看即將出發與已結束的行程，出示 QR 票券、更改日期或取消。預訂時會自動排好出發前的本機通知，改期或取消時一併更新。'] },
  { icon: '🌏', title: '四種語言，隨時切換', paras: ['English、中文、日本語、한국어。在個人頁切換後所有畫面立即更新；中文還會換成中文版的主視覺照片。也可以設定出發城市，交通時間會跟著改變。'] },
  { icon: '🗣️', title: 'Siri 與 Spotlight', paras: ['對 Siri 說「找水上體驗」，可依心情、時間、水域、出發城市與會不會游泳來找；也能問「我的下一趟行程」。體驗也會出現在 Spotlight 搜尋裡，點一下直接打開。'] },
  { icon: '⛄', title: '節慶主題', paras: ['12 月 1 日到 1 月 6 日，整個 App 換上聖誕造型：午夜藍與冬青紅配色、霜白背景上飄著細雪、標題旁多一片雪花。季節結束後自動換回平常的樣子。', 'App 圖示也會自動換成雪人版；不想換的話，可以在個人頁關掉。這個網站的首頁動畫也一樣，節慶期間會換成雪人版。'] },
]

// 截圖：src 為 null 代表還沒拍，畫面上會留一個待補的位置
export const coreShots = [
  { src: 'images/web/01-discover.jpg', title: '1 探索', alt: '探索頁', caption: '往上滑，用感覺篩選' },
  { src: 'images/web/02-match.jpg', title: '2 配對', alt: '配對頁：哪一種水在召喚你', caption: '3 張照片配對心情' },
  { src: 'images/web/03-detail.jpg', title: '3 詳情', alt: '體驗詳情頁', caption: '先說你會做什麼' },
  { src: 'images/web/04-booking.jpg', title: '4 預訂', alt: '一頁預訂：日期、時段、人數', caption: '一頁完成' },
  { src: 'images/web/05-ticket.jpg', title: '5 票券', alt: '預訂完成與 QR 票券', caption: '改期、取消、提醒' },
]
export const moreShots = [
  { src: 'images/web/06-empty.jpg', title: '找不到結果', alt: '找不到結果時建議移除 Thrill 條件', caption: '找不到結果：建議放寬哪個條件' },
  { video: 'videos/siri.mp4', poster: 'videos/siri-poster.jpg', title: 'Siri', alt: 'iPhone 上對 Siri 說「找水上體驗」、選溫泉，再用 Siri 開啟 Splash', caption: 'Siri：找體驗、選溫泉、開啟 App' },
  { src: 'images/web/09-japanese.jpg', title: '多語言', alt: '日文介面的體驗詳情頁', caption: '日本語介面' },
]

export const experiences = [
  '🐢 和野生海龜一起游泳・小琉球', '🐠 熱帶珊瑚礁浮潛・墾丁', '🐋 火山島賞鯨豚・龜山島', '🛶 千米斷崖下划獨木舟・清水斷崖',
  '🤿 火山岩海灣浮潛・龍洞', '🏄 黑沙灘第一道浪・外澳', '🚣 大理石峽谷泛舟 22 公里・秀姑巒溪', '🧗 叢林溪谷溯溪跳潭・烏來',
  '🌉 吊橋下划 SUP・碧潭', '🌅 日出高山湖泊 SUP・日月潭', '♨️ 清澈溫泉・礁溪', '🟤 灰色泥漿溫泉・關子嶺',
]

export const appIcons = [
  { src: 'images/splash-icon.png', alt: 'Splash 圖示：青綠色水滴與 Splash 字樣', label: '一般圖示', note: '1024×1024 PNG' },
  { src: 'images/splash-icon-holiday.png', alt: 'Splash 節慶圖示：雪人造型的水滴', label: '節慶圖示', note: '（12/1–1/6 自動切換）1024×1024 PNG' },
]

export const blurbs = [
  { label: '一句話', text: 'Splash：看照片挑選台灣的水上體驗，一頁完成預訂。' },
  { label: '短版（約 60 字）', text: 'Splash 是給外國自由行旅客的 iOS App。用全螢幕照片和三題照片配對，找到適合自己的水上體驗，從選日期到拿到 QR 票券都在同一頁完成，支援英、中、日、韓四種語言。' },
  { label: '長版', text: '台灣有許多精彩的水上活動，但對外國旅客而言，陌生的地名很難讓人聯想到那裡能做什麼。Splash 反過來從「體驗」出發：每個活動以一張照片和一句「動詞＋畫面」的標題呈現，例如和野生海龜一起游泳、在千米斷崖下划獨木舟。不知道怎麼選時，三題照片選擇題就能推薦 3 個最適合的體驗。選定後，日期、時段、人數與付款都在同一頁完成，票券與出發提醒會自動出現在「我的行程」。App 支援英文、中文、日文、韓文，也可以用 Siri 尋找體驗。' },
]

export const facts = [
  ['App 名稱', 'Splash'],
  ['平台', 'iPhone，iOS 17 以上'],
  ['語言', 'English、中文、日本語、한국어'],
  ['類別', '旅遊'],
  ['目前狀態', '課程期末專題，示範版（示範資料、示範付款）'],
  ['開發者', '張廖婉菁（學號 D1499138）'],
  ['原始碼', '<a href="https://github.com/chriscl51/Splash-TW" target="_blank" rel="noopener">github.com/chriscl51/Splash-TW</a>'],
]

// 原尺寸 PNG 放在 public/images/press/，給 Press Kit 下載
export const pressShots = [
  { file: '01-discover', label: '探索' },
  { file: '02-match', label: '配對' },
  { file: '03-detail', label: '詳情' },
  { file: '04-booking', label: '預訂' },
  { file: '05-ticket', label: '票券' },
]

export const brandColors = [
  { name: 'Deep', hex: '#062B4A', use: '背景、主要文字' },
  { name: 'Ocean', hex: '#0B5FA5', use: '主品牌藍' },
  { name: 'Teal', hex: '#12A89D', use: '按鈕、選取狀態' },
  { name: 'Sand', hex: '#F6F1E7', use: '頁面背景' },
  { name: 'Coral', hex: '#F0604D', use: '警示、額滿、取消' },
  { name: 'Sun', hex: '#FFC94A', use: '重點、徽章' },
]
export const holidayColors = [
  { name: 'Midnight', hex: '#0B1F4D', use: '取代 Deep' },
  { name: 'Teal', hex: '#0E9A92', use: '按鈕、選取狀態' },
  { name: 'Snow', hex: '#F1F5FB', use: '取代 Sand' },
  { name: 'Holly', hex: '#C8102E', use: '主要按鈕、雪花' },
  { name: 'Pine', hex: '#1E6B4A', use: '節慶點綴' },
  { name: 'Gold Star', hex: '#F4C542', use: '重點、徽章' },
]

// ---------------- 學期工作報告 ----------------

export const reportStats = [
  { n: '2', label: '個版本（期中→期末）' },
  { n: '12', label: '個 Swift Package 模組' },
  { n: '122', label: '個測試函式' },
  { n: '4', label: '種介面語言' },
]

export const reportToc = [
  { href: '#journey', num: '1', label: '從構想到實作', subs: [['#midterm', '期中版本'], ['#feedback', '老師回饋與轉向'], ['#naming', '名稱的演進'], ['#scope', '新範圍：做／不做'], ['#process', '線框圖、原型、回饋'], ['#timeline', '工作時間軸']] },
  { href: '#architecture', num: '2', label: '架構與技術', subs: [['#modules', '模組分層'], ['#dataflow', '資料流'], ['#tech', '技術選擇']] },
  { href: '#ui', num: '3', label: 'UI 結構', subs: [] },
  { href: '#agent', num: '4', label: 'Agent 協作與驗證', subs: [['#agent-method', '工作方法'], ['#agent-evidence', '證據'], ['#tests', '測試']] },
  { href: '#reflection', num: '5', label: '成果與反思', subs: [['#decisions', '重要取捨'], ['#limits', '限制與下一步']] },
]

export const feedbackRows = [
  ['行程太多樣，不如專注在某種特定的行程', '從 7 大類、所有台灣好行路線，縮小到<b>只做水上活動</b>，精選 12 個體驗', '<code>SampleExperiences</code> 的 12 個體驗'],
  ['沒有辦法讓使用者快速訂購，對提高利用率效果不好', '新增<b>一頁預訂</b>：日期 → 時段 → 人數 → 付款 → QR 票券；探索時選的條件自動帶入', '<code>FeatureBooking</code>、<code>BookingPrefill</code>'],
  ['不執著於推動台灣好行，思考做一個專門推某種活動的 App', 'App 的單位從「巴士路線」改成「體驗」；標題寫「你會做什麼」，地名放最後', '<code>Experience</code> 模型、詳情頁的段落順序'],
]

export const names = [
  { name: 'Explore Taiwan', when: '期中・台灣好行巴士', why: '名稱描述的是「遊台灣」，範圍很大' },
  { name: 'SeaTaiwan', when: '11 月・轉向水上體驗', why: '點出「水」，但仍綁著地名' },
  { name: 'Splash', when: '12 月・目前', why: '聽起來有趣、容易親近', current: true },
]

export const scopeDo = ['照片為主的探索與情境篩選', '3 題照片配對推薦', '一頁預訂與 QR 票券', '改期、取消、出發提醒', '英中日韓四語', 'Siri／Spotlight 找體驗']
export const scopeDont = [
  ['真實金流與後端', '超出一學期的範圍；服務都寫成 protocol，之後可以直接替換'],
  ['大量活動目錄', '12 個講清楚，比 100 個講不清楚更能讓人下訂'],
  ['水上以外的活動', '依老師建議聚焦'],
  ['現場導航、訂房', '只提供集合地點與住宿建議（純資訊），沒有地圖導航，也不能在 App 內訂房'],
]

export const timeline = [
  { date: '9 月中', text: '研究台灣好行路線與官網，整理分類文件；用 AI 把手繪線框轉成示意圖' },
  { date: '9 月 – 10 月', text: 'Explore Taiwan 實作：主題分類、路線詳情、班次、儲存＋提醒、四語' },
  { date: '10 月 26 日', text: '重構為 App＋核心套件、大字級修正、Git 初次 commit；期中報告' },
  { date: '期中後', text: '老師回饋：聚焦一種活動、要能快速訂購 → <b>決定轉向水上體驗</b>', pivot: true },
  { date: '11 月 10 日', text: '水上體驗 App 第一版（當時叫 SeaTaiwan）：12 個模組、照片牆、配對、一頁預訂' },
  { date: '11 月 – 12 月 7 日', text: '篩選與放寬建議、場次與名額、退款／天候政策、評價、Siri／Spotlight、節慶圖示（每週更新一次，但當時沒有用 Git，所以沒有逐項的完成日期）' },
  { date: '12 月 19 日', text: 'App 從 SeaTaiwan 改名為 Splash、換上新圖示；加入聖誕節慶主題；建立 Git 版本紀錄；專題網站改寫成 Vue' },
  { date: '12 月 22 日', text: '期末報告' },
]

export const layers = [
  { cls: 'l-app', title: 'APP TARGET', mods: [['NextLevelEX', '@main、Assets、Siri／Spotlight（App Intents）']], arrow: '↓ 只連結 AppFeature' },
  { cls: 'l-app', title: '組合根（COMPOSITION ROOT）', mods: [['AppFeature', '分頁、導覽、把各功能接在一起']], arrow: '↓' },
  { cls: 'l-feat', title: '功能模組：彼此不互相 import', mods: [['FeatureDiscover', '照片牆、篩選'], ['FeatureVibeMatch', '照片配對'], ['FeatureExperience', '體驗詳情'], ['FeatureBooking', '一頁預訂、票券'], ['FeatureTrips', '行程、改期、取消'], ['FeatureProfile', '語言、出發城市']], arrow: '↓ 每個功能只依賴 AppEnvironment、DesignSystem、AppStrings、CoreModels' },
  { cls: 'l-shared', title: '共用層', mods: [['AppEnvironment', 'AppServices、各個 Store、AppRouter'], ['DesignSystem', '顏色（含節慶配色）、字體、照片、按鈕、QR Code、飄雪'], ['AppStrings', '四語文字']], arrow: '↓' },
  { cls: 'l-core', title: '基礎層（不含 SwiftUI）', mods: [['DataServices', '服務 protocol＋示範實作＋12 個範例體驗'], ['CoreModels', 'Experience、Booking、Slot、篩選、配對、預訂規則']] },
]

export const dataFlow = [
  ['AppServices', '5 個 protocol：體驗、名額、付款、預訂儲存、提醒'],
  ['Store（@MainActor）', 'BookingStore・FilterStore・AvailabilityStore・AppRouter'],
  ['Environment', 'AppRootView 注入到每個分頁與 sheet'],
  ['View', '讀取狀態、呼叫 Store 的方法'],
]
export const bookingFlow = [
  ['探索', '篩選條件存在 FilterStore（UserDefaults JSON）'],
  ['詳情', '條件轉成 BookingPrefill，原封不動往下傳'],
  ['預訂', 'PaymentService.pay（示範）'],
  ['BookingStore.add', '用 SwiftData 存在裝置上＋排定本機通知'],
  ['我的行程', '自動切換分頁、顯示 QR 票券'],
]

export const techChoices = [
  ['SwiftUI＋Observation（<code>@Observable</code>）', '狀態改變時只重繪用到它的畫面；搭配 Environment 傳遞，不必一層層傳參數'],
  ['Swift Package 多模組', '用編譯器強制分層；每個模組小，修改範圍清楚，交給 AI 時也容易限制它能碰的檔案'],
  ['Swift 6 嚴格並行檢查', '資料競爭在編譯時就抓出來；Store 都標成 <code>@MainActor</code>，服務都是 <code>Sendable</code>'],
  ['服務 protocol＋示範實作', '沒有真實後端也能完整展示；<code>.live</code> 和 <code>.preview</code> 兩組設定，測試與預覽不寫入磁碟、不發通知'],
  ['預訂用 SwiftData、篩選存在 UserDefaults', '期中就用 SwiftData；期末重寫時預訂被改成存 JSON 檔，我一開始沒注意到，12 月 20 日改回 SwiftData。第一次啟動會把舊的 JSON 預訂自動搬進來，原檔留作備份'],
  ['App Intents', 'Siri、捷徑、Spotlight 共用同一套 Intent 與 Entity'],
  ['固定使用 Asia/Taipei 時區', '「明天」「場次時間」以台灣時間計算，旅客手機設定在其他時區也不會算錯'],
  ['專題網站：Vue 3＋Vite', '頁面拆成元件、重複內容集中在一個資料檔；首頁動畫是獨立的 JS 模組，用素材圖在 Canvas 上組合'],
]

export const uiStates = [
  ['名額資料還在載入', '卡片先顯示照片，場次列在資料到了之後才出現；換篩選條件會取消前一次的載入'],
  ['篩選後沒有結果', '顯示空狀態，並建議移除哪一個條件可以找回最多結果（<code>FilterRelaxation</code>）'],
  ['溫泉當天預訂', '溫泉可以選今天；1 小時內就要出發（或已經出發）的場次不顯示，探索卡片也會跳到下一個場次'],
  ['場次額滿', '顯示「已額滿」、變淡且無法點選；預訂頁會自動選第一個還有名額的場次'],
  ['切換語言', '所有文字立即更新，中文另外換成中文版主視覺照片'],
  ['切換出發城市', '交通時間與相關篩選跟著改變'],
  ['預訂狀態（即將出發／已結束／已取消）', '「我的行程」分成兩區排序；取消的票券不再發提醒'],
  ['示範資料', '畫面顯示「Sample data」標示'],
  ['節慶期間（12/1–1/6）', '配色換成午夜藍與冬青紅、背景飄雪、標題旁加雪花，App 圖示自動換成雪人版；開啟「減少動態效果」時雪停住。季節過後第一次開啟 App 就換回平常的樣子'],
  ['過了午夜回到 App', '探索頁重新計算「明天」與季節，避免顯示過期的日期選項'],
]
export const uiShots = [
  { src: 'images/web/06-empty.jpg', title: '空狀態', alt: '空狀態：建議移除 Thrill 條件', caption: '空狀態：放寬條件建議' },
  { src: 'images/web/07-soldout.jpg', title: '額滿場次', alt: '預訂頁：12 月 23 日 14:00 場次顯示 Sold out，變淡且無法點選', caption: '額滿場次：標示 Sold out、變淡、不能選' },
  { src: 'images/web/10-sameday.jpg', title: '溫泉當天預訂', alt: '預訂頁：12 月 20 日（今天）只剩 14:00 和 18:00，10:00 已過不顯示', caption: '溫泉可訂當天：10:00 已過，只剩 14:00、18:00' },
  { src: 'images/web/08-cancelled.jpg', title: '已取消', alt: '已取消的行程，QR 票券已移除', caption: '已取消：標示 Cancelled，票券移除' },
]

export const agentMethod = [
  { icon: '💡', title: '和 AI 腦力激盪', text: '先和 AI 一起發想點子與方向，再自己決定要做哪些。' },
  { icon: '⚖️', title: '多個 AI 做同一件事', text: '把同一個任務交給不同的 AI，比較它們的產出，挑出最符合我要的那一個。' },
  { icon: '✨', title: '用 AI 打磨作品', text: '請 AI 幫我潤飾、修整已經做出來的東西。' },
]
export const backupFolders = ['backup_modular', 'backup_navigation', 'backup_onboarding', 'backup_dynamictype2', 'backup_categorytile', 'backup_officialurl', 'backup_daypassbanner', 'backup_warnings', 'backup_appicon']

export const tests = [
  ['<code>CoreModelsTests</code>', '篩選條件與套用、排序、篩選選項、放寬建議、預訂預填、退款與政策摘要、場次摘要、節慶圖示日期', '93'],
  ['<code>AppEnvironmentTests</code>', 'FilterStore 存取與還原、AvailabilityStore 載入（含跳過快出發的場次）', '14'],
  ['<code>DataServicesTests</code>', '示範資料完整性、示範服務、SwiftData 存取與舊資料搬移、溫泉當天場次', '12'],
  ['<code>AppStringsTests</code>', '四語文字齊全', '3'],
]

export const results = [
  { title: '產品', text: '可在 iPhone 上完整操作：探索 → 配對 → 詳情 → 一頁預訂 → 票券 → 改期／取消／提醒，四種語言，Siri 與 Spotlight。' },
  { title: '工程', text: '12 個模組的分層架構、Swift 6 嚴格並行、所有外部依賴可替換、122 個測試全部通過。' },
  { title: '回應回饋', text: '老師的三點建議都直接反映在範圍、預訂流程與產品定位上。' },
]

export const decisions = [
  ['從巴士路線轉為水上體驗', '依老師回饋聚焦一種活動，才能把每個體驗講清楚、做出預訂', '期中的路線資料、班次邏輯幾乎都要放棄'],
  ['照片優先、地名最後', '延續期中發現的痛點：旅客看不懂地名', '非常依賴照片品質；目前部分照片是 AI 概念圖'],
  ['一頁完成預訂', '回應「無法快速訂購」；少一個頁面就少一個流失點', 'BookingView 是最大的畫面檔案（338 行），資訊密度高'],
  ['12 個模組、功能互不 import', '邊界由編譯器保證；修改範圍小，AI 不容易改到不相關的地方', '樣板程式較多；跨功能導覽都要經過 AppFeature'],
  ['服務 protocol＋示範資料', '一學期內做不了真實後端，但流程要能完整展示', '價格、名額、業者、評價都是假的，無法驗證真實市場'],
  ['不能當天預訂（溫泉例外）、最多 90 天內', '當天才訂太趕；水上活動有名額上限，需要事先安排。溫泉是例外，可以訂當天，但場次要在 1 小時後才出發。程式規則都在 <code>BookingRules</code>：其他體驗最早訂明天，日期最多選到 90 天後', '想臨時出發玩水的旅客訂不到；日期篩選還不能選「今天」'],
  ['節慶圖示：從「先詢問」改成「自動切換、可在個人頁關閉」', '聖誕節每年的日期都固定，自動切換比每次跳視窗詢問更合理；改版後預設開啟，少一個打斷使用者的步驟', 'iOS 換圖示時仍會跳出系統通知，使用者沒被問過就會看到；不想要的人得自己去個人頁關掉'],
  ['節慶主題自動套用，日期與圖示共用', '畫面配色不會觸發系統提示，可以直接換；主題直接沿用 <code>SeasonalIcon</code> 的日期，圖示與畫面不會一個換了一個沒換', '季節只在開 App 時判斷一次，跨過 1/6 要重開才換回；DesignSystem 因此多依賴 CoreModels'],
]

export const limits = [
  '價格、場次、名額、業者、評價都是示範資料',
  '付款為示範流程，沒有串接金流',
  '部分情境照片是 AI 生成，不是實地照片；網站首頁動畫的素材也是 AI 生成',
  '期末版還沒有做真實使用者試用',
  '問題假設（旅客看不懂地名、比較很麻煩）沒有經過訪談驗證：找不到可以訪談的旅客',
  '預訂流程沒有 UI 自動化測試',
  'Siri：12 月 22 日在 iPhone 實機上可用（找水上體驗、選溫泉、開啟 App）；但 App 還沒註冊 App Shortcuts 片語，模擬器的「捷徑」App 裡也找不到 Splash 的動作',
  '每週都有更新，但 Git 到 12 月 19 日才建立（目前 2 個 commit），之前的開發過程沒有 commit 紀錄',
]
export const nextSteps = [
  '找外國旅客實際試用，記錄回饋',
  '換成實地拍攝或業者授權的照片',
  '洽談 1–2 家真實業者，替換示範資料',
  '實作真實的 <code>PaymentService</code>、<code>AvailabilityService</code>',
  '為預訂流程加上 UI 測試',
  '之後每次修改都用 commit 記錄',
]
