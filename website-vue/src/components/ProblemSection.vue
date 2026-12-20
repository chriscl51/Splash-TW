<script setup>
import { values } from '../data/content.js'
</script>

<template>
  <section id="problem">
    <div class="wrap">
      <span class="eyebrow">為誰解決什麼問題</span>
      <h2>外國旅客唸不出地名，也就想像不出那裡好玩在哪。</h2>
      <p class="lead">台灣有很多很棒的水上活動，但資訊多半以地名、縣市為主，而且分散在不同業者的網站上。對不熟台灣的旅客來說，「Xiuguluan」三個字什麼都說明不了，要比較時間、價格、能不能游泳，還得一家一家問。</p>
      <p style="margin-top:12px;color:var(--muted);font-size:.95rem">說明：這是我自己的觀察，還沒有經過旅客訪談驗證（找不到可以訪談的旅客），已列在報告的「已知限制」。</p>
      <div class="grid g3" style="margin-top:32px">
        <div v-for="v in values" :key="v.title" class="card">
          <span class="icon">{{ v.icon }}</span>
          <h3>{{ v.title }}</h3>
          <p>{{ v.text }}</p>
        </div>
      </div>
    </div>
  </section>
</template>
