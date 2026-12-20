<script setup>
import PhoneShot from './PhoneShot.vue'
import { agentMethod, backupFolders, tests } from '../data/content.js'
</script>

<template>
  <section id="agent">
    <span class="eyebrow">04 · Agent 協作與驗證</span>
    <h2>AI 負責寫，我負責定規格、控範圍、驗收</h2>

    <h3 id="agent-method" style="margin-top:28px">工作方法</h3>
    <div class="grid g3">
      <div v-for="m in agentMethod" :key="m.title" class="card"><span class="icon">{{ m.icon }}</span><h3>{{ m.title }}</h3><p>{{ m.text }}</p></div>
    </div>
    
    <h3 id="agent-evidence" style="margin-top:36px">證據</h3>
    <div class="grid g2">
      <div class="card">
        <h3>期中：每次 AI 修改前先備份</h3>
        <p>10 月 26 日讓 AI 做的每一項修改，都先把要改的檔案備份到獨立資料夾，出問題可以只還原那一項：</p>
        <div class="chips"><span v-for="b in backupFolders" :key="b" class="chip">{{ b }}</span></div>
        <img class="evidence" :src="'images/midterm/backups.jpg'" alt="Finder 中的 Claude outputs 資料夾：10 月 26 日的 backup_ 開頭備份資料夾" loading="lazy">
      </div>
      <div class="card">
        <h3>期中：審查 AI 產出的畫面</h3>
        <p>AI 寫的畫面在預設字級看起來沒問題，但我在實機開大字級後發現中英文截斷、版面超出螢幕，要求逐一修正並重新驗證。</p>
        <div class="pair">
          <PhoneShot src="images/midterm/en-before.jpg" alt="英文大字級：分類文字被截成 M..." caption="修改前：英文被截成「M...」" />
          <PhoneShot src="images/midterm/en-after.jpg" alt="英文大字級修正後：分類文字完整顯示" caption="修改後：完整顯示" />
        </div>
      </div>
    </div>

    <h4 style="margin-top:28px">期末：實際交辦的案例</h4>
    <div class="table-wrap">
      <table>
        <tr><th>交給 AI 的任務（規格）</th><th>AI 的產出</th><th>我發現的問題</th><th>怎麼修正／驗證</th></tr>
        <tr><td>修好 2 個失敗的測試；只能改測試檔和 <code>ExperienceFilter</code> 的解碼，不能動其他程式</td><td>測試補上 1 行；<code>ExperienceFilter</code> 加上自訂解碼，舊存檔缺新欄位時用預設 <code>false</code></td><td>第一版在讀取時就把人數限制在 1–10，改到了原本的行為，<code>normalizedClampsDecodedPartySize</code> 因此失敗</td><td>改成每個欄位照原值讀入；在 Xcode 重跑，117 個測試全部通過</td></tr>
        <tr><td>預訂改回 SwiftData（期末重寫時被換成 JSON 檔）；溫泉開放當天預訂。只能動資料層與預訂規則，畫面和 <code>Booking</code> 不改</td><td>新增 <code>SwiftDataBookingPersistence</code>，第一次啟動自動搬入舊 JSON 預訂；<code>BookingRules</code> 加上溫泉例外與 1 小時緩衝；5 個新測試</td><td>測試全過，但按 Run 只建置、App 沒更新：scheme 停在 <code>AppFeature</code>（函式庫，不能執行）</td><td>改選 NextLevelEX scheme 再執行；在模擬器確認：舊的 2 筆行程搬過來了、溫泉出現今天 14:00／18:00、新訂的當天行程在重開 App 後還在</td></tr>
        <tr><td>專題網站首頁動畫：有人跳水（節慶期間改成雪球滾成雪人掉進海裡），濺起水花後變成 App 圖示</td><td>第一版用程式畫的簡約剪影</td><td>效果太粗糙，不是我要的感覺</td><td>改用我用 AI 生成的素材圖，由 Agent 在 Canvas 上組合；再要求水滴 logo 去背、字母 S‑p‑l‑a‑s‑h 飛入排在下方、最後漂在海面；逐格截圖檢查兩個版本</td></tr>
        <tr><td>專題網站要用 Vue 做</td><td>第一版是純 HTML／CSS／JS</td><td>不符合我指定的技術</td><td>改寫成 Vue 3＋Vite 元件；<code>npm run build</code> 成功，瀏覽器沒有錯誤訊息、圖片與連結都正常</td></tr>
      </table>
    </div>
    <div class="grid g2" style="margin-top:16px">
      <div class="slot"><b>截圖</b>交給 Agent 的規格／對話</div>
      <div class="slot"><b>截圖</b>GitHub commit 或 PR 紀錄</div>
    </div>

    <h3 id="tests" style="margin-top:36px">測試</h3>
    <p>期中有 20 個單元測試；期末擴充到 <b>122 個測試函式</b>，分布在 4 個測試 target，集中在最容易出錯的規則與狀態邏輯：</p>
    <div class="table-wrap">
      <table>
        <tr><th style="width:30%">測試 target</th><th>測什麼</th><th style="width:12%">數量</th></tr>
        <tr v-for="[t, what, n] in tests" :key="t"><td v-html="t"></td><td>{{ what }}</td><td>{{ n }}</td></tr>
      </table>
    </div>
    <h4 style="margin-top:24px">實際執行結果（12 月 20 日，iPhone 18 Pro 模擬器）</h4>
    <p>第一次執行：<b>117 個測試中 115 個通過、2 個失敗。</b>兩個失敗都來自後來新增的「只看確定出發」篩選（<code>confirmedDeparturesOnly</code>），新增功能時測試沒有跟著更新。修好後重跑，<b>117 個全部通過</b>。之後改回 SwiftData、加上溫泉當天預訂，再新增 5 個測試，<b>共 122 個全部通過</b>。</p>
    <div class="test-result">
      <div class="shots">
        <figure><img :src="'images/tests-navigator.jpg'" alt="修正前：NextLevelKit 117 Tests, 2 Failing" loading="lazy"><figcaption>修正前：2 個失敗</figcaption></figure>
        <figure><img :src="'images/tests-issues.jpg'" alt="修正前：兩個失敗的測試與錯誤訊息" loading="lazy"><figcaption>修正前：錯誤訊息</figcaption></figure>
        <figure><img :src="'images/tests-passed-122.jpg'" alt="最新：NextLevelKit 122 Tests 全部通過" loading="lazy"><figcaption>最新：122 個全部通過</figcaption></figure>
      </div>
      <div class="table-wrap">
        <table>
          <tr><th style="width:30%">失敗的測試</th><th>原因</th><th style="width:30%">怎麼修</th></tr>
          <tr>
            <td><code>ExperienceFilterTests</code><br>activeCountCountsEveryCriterionButNotSort</td>
            <td>測試裡「所有條件都開」的篩選少設了新加的確定出發，數量差 1。<b>是測試過時了。</b></td>
            <td>在測試裡補上 <code>confirmedDeparturesOnly: true</code>（改 1 行）</td>
          </tr>
          <tr>
            <td><code>FilterStoreTests</code><br>decodedPartySizeIsClamped</td>
            <td>測試用的是舊格式的存檔，沒有新欄位；因為新欄位是必填，整份解碼失敗，App 退回預設篩選，人數變成未設定，而不是把 99 限制成 10。<b>這是真的問題：舊版存下來的篩選會被悄悄清掉。</b></td>
            <td>在 <code>ExperienceFilter</code> 自訂解碼：新欄位沒有值就用預設 <code>false</code></td>
          </tr>
        </table>
      </div>
      <p style="margin-top:14px"><b>修的過程中，測試又抓到一次錯。</b>第一版的解碼寫法在讀取時就把人數限制在 1–10，結果 <code>normalizedClampsDecodedPartySize</code> 失敗：這個測試規定「讀取時保留原值，之後由 <code>normalized()</code> 統一限制」。AI 的第一版修法改到了原本的行為，是測試擋下來的；改成每個欄位照原值讀入後，117 個全部通過。</p>
    </div>
    <h4 style="margin-top:24px">預訂流程：手動測試清單</h4>
    <p>預訂流程還沒有 UI 自動化測試，先用手動清單驗證。以下是 12 月 19 日在 iPhone 模擬器錄 demo 影片時實際操作過的步驟：</p>
    <div class="table-wrap">
      <table>
        <tr><th style="width:40%">步驟</th><th>預期結果</th></tr>
        <tr><td>在探索頁設定篩選，再清除</td><td>清單跟著更新；清除後回到全部體驗</td></tr>
        <tr><td>打開一個體驗，選日期、場次、人數，送出預訂</td><td>一頁完成，產生票券與 QR code</td></tr>
        <tr><td>允許通知</td><td>出發前會收到提醒</td></tr>
        <tr><td>到「行程」頁</td><td>剛訂的行程顯示在即將出發</td></tr>
        <tr><td>取消一個行程</td><td>狀態變成已取消</td></tr>
      </table>
    </div>
  </section>
</template>

<style scoped>
.test-result { margin-top: 12px; }
.test-result .shots { display: flex; gap: 12px; align-items: flex-start; margin-bottom: 16px; flex-wrap: wrap; }
.test-result .shots figure { margin: 0; width: 220px; max-width: 100%; }
.test-result .shots figcaption { font-size: 13px; color: var(--muted, #667); margin-top: 6px; text-align: center; }
.test-result .shots img { width: 100%; border-radius: 10px; border: 1px solid var(--line); }
.test-result td:first-child { word-break: break-all; }
.evidence { width: 100%; margin-top: 14px; border-radius: 12px; border: 1px solid var(--line); }
</style>
