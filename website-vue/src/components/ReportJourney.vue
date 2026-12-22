<script setup>
import PhoneShot from './PhoneShot.vue'
import { feedbackRows, names, scopeDo, scopeDont, timeline } from '../data/content.js'
</script>

<template>
  <section id="journey">
    <span class="eyebrow">01 · 從構想到實作</span>
    <h2>同一個問題，兩次解法</h2>
    <p>兩個版本想解決的是同一件事：<b>外國旅客看到一整排唸不出來的地名，無法聯想那裡有什麼好玩的。</b>不同的是切入點和範圍。</p>

    <h3 id="midterm" style="margin-top:36px">期中版本：Explore Taiwan（台灣好行旅遊 App）</h3>
    <div class="grid g2">
      <div class="card">
        <p><b>痛點：</b>台灣好行是好產品，但官網要先選縣市、再選路線，對外國旅客很不友善。</p>
        <p><b>解法：</b>改用景點特色分成 7 類（遊山、玩水、舊城老街、泡溫泉、熱門景點、花東、一日遊），流程是：想玩什麼 → 主題分類 → 選路線 → 選班次 → 儲存＋提醒。</p>
        <p><b>技術：</b>SwiftUI＋SwiftData，App＋一個核心套件（ExploreTaiwanCore），48 個 Swift 檔、約 5,100 行、20 個單元測試。</p>
      </div>
      <div class="card">
        <p><b>期中做過的迭代：</b></p>
        <p>① 試用者說「操作不流暢」，所以把行程規劃改成先儲存、導航移到最後。</p>
        <p>② 在實機開大字級測試，發現中英文截斷、版面超出螢幕，逐一修正。</p>
        <div class="pair" style="margin-top:8px">
          <PhoneShot src="images/midterm/zh-before.jpg" alt="期中版大字級：標題被拆成 Ex-plorewan、分類文字被截斷" caption="修改前：標題被拆開、分類字被截斷" />
          <PhoneShot src="images/midterm/zh-after.jpg" alt="期中版大字級修正後：標題與分類完整顯示" caption="修改後：完整顯示" />
        </div>
      </div>
    </div>

    <figure class="draft">
      <img :src="'images/midterm/early-draft.jpg'" alt="手繪紙本草稿：Explore Taiwan 首頁有 Nature、Culture、Plan my trip；票券頁有高鐵、台鐵通行證與台灣好行路線；台鐵與高鐵路線地圖；台灣好行分類（Old Town、Sea、Hiking）" loading="lazy">
      <figcaption><b>最早的草稿（手繪）：</b>一開始想同時涵蓋高鐵、台鐵通行證和台灣好行，畫了首頁分類、票券選擇、路線地圖與台灣好行主題分類；期中版收斂到只做台灣好行。</figcaption>
    </figure>

    <h3 id="feedback" style="margin-top:40px">老師的回饋，以及我怎麼回應</h3>
    <div class="table-wrap">
      <table>
        <tr><th style="width:34%">老師回饋</th><th>我的改變</th><th style="width:28%">在 App 裡看得到的地方</th></tr>
        <tr v-for="(row, i) in feedbackRows" :key="i"><td v-for="(c, j) in row" :key="j" v-html="c"></td></tr>
      </table>
    </div>
    <div class="vs" style="margin-top:24px">
      <div class="card"><b>期中</b><br>路線為單位・7 類・查班次＋提醒・不做訂票</div>
      <div class="arrow-big">→</div>
      <div class="card"><b>期末</b><br>體驗為單位・只做水上・12 個精選・一頁訂好</div>
    </div>
    <p style="margin-top:16px"><b>為什麼選水上活動？</b>台灣的水上活動被低估了。像綠島的溫泉，放眼全世界都很少見。</p>

    <h3 id="naming" style="margin-top:40px">名稱也在迭代：Explore Taiwan → SeaTaiwan → Splash</h3>
    <div class="flow">
      <template v-for="(n, i) in names" :key="n.name">
        <div v-if="i" class="to">→</div>
        <div class="step" :class="{ current: n.current }" style="padding:16px"><b>{{ n.name }}</b><span style="color:var(--muted)">{{ n.when }}</span><br>{{ n.why }}</div>
      </template>
    </div>
    <p style="margin-top:14px">改名和改功能一樣，是持續進行的工作。12 月 19 日已把 App 的顯示名稱、一般圖示與雪人節慶圖示都換成 Splash（commit <code>2236b20</code>）。較早的截圖與期中簡報裡會看到舊名。</p>
    
    <h3 id="scope" style="margin-top:40px">新範圍：要做什麼、不做什麼</h3>
    <div class="grid g2">
      <div class="card">
        <h3 style="color:var(--teal)">要做</h3>
        <p><template v-for="d in scopeDo" :key="d">✓ {{ d }}<br></template></p>
      </div>
      <div class="card">
        <h3 style="color:var(--coral)">不做（以及原因）</h3>
        <p><template v-for="[what, why] in scopeDont" :key="what">✗ <b>{{ what }}：</b><span v-html="why"></span><br></template></p>
      </div>
    </div>

    <h3 id="process" style="margin-top:40px">線框圖、原型與用戶回饋（期末版）</h3>
    <div class="grid g3">
      <div class="slot"><b>線框圖</b>手繪或數位線框</div>
      <div class="slot"><b>原型</b>第一版可操作畫面</div>
      <div class="slot"><b>用戶回饋</b>期末版尚未進行</div>
    </div>
    <p style="margin-top:14px">期末版還沒有做使用者試用，已列在「已知限制」與「下一步」。</p>

    <h3 id="timeline" style="margin-top:40px">工作時間軸</h3>
    <div class="timeline">
      <div v-for="item in timeline" :key="item.date" class="tl-item" :class="{ pivot: item.pivot }">
        <div class="tl-date">{{ item.date }}</div><span v-html="item.text"></span>
      </div>
    </div>
  </section>
</template>

<style scoped>
.step.current { border-color: var(--teal); border-width: 2px; }
.draft { margin: 24px 0 0; }
.draft img { width: 100%; max-width: 820px; border-radius: 12px; border: 1px solid rgba(0,0,0,.08); display: block; }
.draft figcaption { font-size: .92rem; color: var(--muted, #667); margin-top: 8px; max-width: 820px; }
</style>
