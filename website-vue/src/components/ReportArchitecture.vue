<script setup>
import { layers, dataFlow, bookingFlow, techChoices } from '../data/content.js'
</script>

<template>
  <section id="architecture">
    <span class="eyebrow">02 · App 架構與所用技術</span>
    <h2>12 個模組，由編譯器守住邊界</h2>
    <p>期中版是「App＋一個核心套件」。期末版把程式拆成 12 個 Swift Package 模組，規則只有一條：<b>功能模組彼此不能 import</b>。它們完成工作後透過 closure 把控制權交回去，由 <code>AppFeature</code> 決定下一步去哪。這條規則寫在 <code>Package.swift</code> 的相依設定裡，違反就編譯不過。</p>

    <h3 id="modules" style="margin-top:32px">模組分層</h3>
    <div class="arch">
      <template v-for="l in layers" :key="l.title">
        <div class="layer" :class="l.cls">
          <div class="layer-title">{{ l.title }}</div>
          <div class="mods">
            <div v-for="[name, desc] in l.mods" :key="name" class="mod"><b>{{ name }}</b><span>{{ desc }}</span></div>
          </div>
        </div>
        <div v-if="l.arrow" class="arrow">{{ l.arrow }}</div>
      </template>
    </div>

    <h3 id="dataflow" style="margin-top:40px">資料怎麼流動</h3>
    <p>所有外部依賴（體驗資料、名額、付款、儲存、通知）都是 protocol，集中在 <code>AppServices</code>。畫面不直接碰服務，而是讀取 <code>@Observable</code> 的 Store，Store 由 <code>AppRootView</code> 建立並放進 SwiftUI Environment。</p>
    <div class="flow" style="margin-top:16px">
      <template v-for="([t, d], i) in dataFlow" :key="t">
        <div v-if="i" class="to">→</div>
        <div class="step"><b>{{ t }}</b>{{ d }}</div>
      </template>
    </div>
    <h4 style="margin-top:28px">例子：一筆預訂從頭到尾</h4>
    <div class="flow">
      <template v-for="([t, d], i) in bookingFlow" :key="t">
        <div v-if="i" class="to">→</div>
        <div class="step"><b>{{ t }}</b>{{ d }}</div>
      </template>
    </div>
    <p style="margin-top:16px;font-size:.95rem"><b>Siri／Spotlight 怎麼開啟畫面？</b>App 外部的程式把要開的體驗放進 <code>AppRouter.pendingExperience</code>，<code>AppRootView</code> 觀察到變化後切到探索分頁並推入詳情頁，連 App 還沒啟動時送出的請求也能處理。</p>

    <h3 id="tech" style="margin-top:40px">技術選擇與原因</h3>
    <div class="table-wrap">
      <table>
        <tr><th style="width:26%">技術</th><th>為什麼這樣選</th></tr>
        <tr v-for="[t, why] in techChoices" :key="t"><td v-html="t"></td><td v-html="why"></td></tr>
      </table>
    </div>
  </section>
</template>
