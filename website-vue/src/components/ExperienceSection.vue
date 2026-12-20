<script setup>
import { experiences } from '../data/content.js'
</script>

<template>
  <section class="alt" id="experiences">
    <div class="wrap">
      <span class="eyebrow">目前收錄</span>
      <h2>12 個精選水上體驗</h2>
      <p class="lead">只做水上活動、只放 12 個：寧可每個都講清楚，也不要一長串名單。</p>
      <div class="chips" style="margin-top:20px">
        <span v-for="e in experiences" :key="e" class="chip">{{ e }}</span>
      </div>
      <p style="margin-top:20px;color:var(--muted);font-size:.92rem">目前價格、場次、名額與業者均為示範資料，App 畫面會顯示「Sample data」標示。</p>
    </div>
  </section>
</template>
