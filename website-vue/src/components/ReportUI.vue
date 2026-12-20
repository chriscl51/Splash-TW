<script setup>
import PhoneShot from './PhoneShot.vue'
import { uiStates, uiShots } from '../data/content.js'
</script>

<template>
  <section id="ui">
    <span class="eyebrow">03 · UI 結構</span>
    <h2>四個分頁，預訂用 sheet 疊在上面</h2>
    <div class="grid g2" style="margin-top:20px">
      <pre class="tree"><span class="c">AppRootView</span>  <span class="t">// 組合根</span>
└─ TabView
   ├─ <span class="c">探索</span>  NavigationStack
   │   └─ DiscoverView → ExperienceDetailView
   ├─ <span class="c">配對</span>  NavigationStack
   │   └─ VibeMatchView → ExperienceDetailView
   ├─ <span class="c">行程</span>  NavigationStack
   │   └─ TripsView → TripDetailView → RescheduleView
   └─ <span class="c">個人</span>  ProfileView
└─ .sheet  <span class="c">BookingView</span>  <span class="t">// 任何詳情頁都能開</span>
     └─ 完成 → 關閉 sheet、切到「行程」</pre>
      <div>
        <p><b>為什麼預訂用 sheet？</b>預訂可以從探索或配對兩條路進來，做成 sheet 就只需要一份；完成後由組合根統一處理：關掉 sheet、清空行程頁的導覽堆疊、切換到「行程」分頁。</p>
        <p><b>View 的組成：</b>大畫面拆成小元件，例如探索頁的篩選表單由 <code>DateSection</code>、<code>PeopleSection</code>、<code>BudgetSection</code>、<code>WaterSection</code> 等組成；共用元件（照片、按鈕、QR Code）都在 <code>DesignSystem</code>。</p>
      </div>
    </div>

    <h3 style="margin-top:36px">狀態如何影響顯示</h3>
    <div class="table-wrap">
      <table>
        <tr><th style="width:30%">狀態</th><th>畫面上的變化</th></tr>
        <tr v-for="[s, d] in uiStates" :key="s"><td>{{ s }}</td><td v-html="d"></td></tr>
      </table>
    </div>
    <div class="phones" style="margin-top:24px">
      <PhoneShot v-for="s in uiShots" :key="s.title" v-bind="s" />
    </div>
  </section>
</template>
