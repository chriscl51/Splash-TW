# Splash 專題網站（Vue 3 + Vite）

一頁式網站：上半部是 App 的產品介紹與 Press Kit，下半部是期末的學期工作報告。

## 在自己電腦上看

需要先裝 Node.js 20 以上（https://nodejs.org）。

```bash
cd website-vue
npm install      # 第一次才需要
npm run dev      # 打開 http://localhost:5173
```

## 改內容

| 想改的東西 | 檔案 |
|---|---|
| 功能卡、12 個體驗、截圖、色票、各種表格 | `src/data/content.js` |
| 各段落的文字與版面 | `src/components/*.vue` |
| 首頁動畫的動作與時間 | `src/lib/splashScene.js` |
| 動畫素材、截圖、圖示 | `public/images/` |
| 共用樣式 | `src/global.css` |

畫面上黃色的「待補」是還需要補上的內容。

## 首頁動畫

- 12/1–1/6（台北時間）播雪人版：雪球滾大 → 變雪人 → 掉進海裡 → 水花濺起
- 其他時間播跳水版：從岩石跳水 → 水花濺起
- 兩版結尾相同：水滴聚成去背的水滴 logo → S、p、l、a、s、h 一個個飛到水滴下面 → logo 浮在海上隨浪起伏
- logo 的水滴和字母是從 App 圖示切出來的（`logo-drop`、`letter-*`），白色字母是為了在深色海面上看得清楚
- 網址加 `?scene=snow` 或 `?scene=dive` 可以強制切換
- 系統開啟「減少動態效果」時不播動畫，直接顯示浮在海上的 logo
- 素材在 `public/images/anim/`（AI 生成，已轉成 WebP）

## 元件

```
App.vue
├─ NavBar              導覽列，捲動時標出目前段落
├─ HeroSplash          主視覺＋動畫（使用 lib/splashScene.js）
├─ ProblemSection      問題與三個價值
├─ FeatureSection      功能介紹
├─ DemoSection         截圖與示範（PhoneShot）
├─ ExperienceSection   12 個體驗
├─ PressKit            圖示、簡介、截圖下載、色票
├─ ReportIntro         報告開頭與數字
├─ ReportToc           報告的側邊目錄
├─ ReportJourney       01 從構想到實作
├─ ReportArchitecture  02 架構與技術
├─ ReportUI            03 UI 結構
├─ ReportAgent         04 Agent 協作與驗證
├─ ReportReflection    05 成果與反思
└─ SiteFooter
```

## 部署到 GitHub Pages

repo 根目錄的 `.github/workflows/deploy-website.yml` 會在 push 到 `main` 時自動建置並部署。
第一次要到 GitHub repo 的 Settings → Pages，把 Source 改成「GitHub Actions」。
網站網址會是 `https://chriscl51.github.io/Splash-TW/`（repo 需要是公開的）。
