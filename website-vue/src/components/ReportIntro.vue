<script setup>
import { reportStats } from '../data/content.js'
</script>

<template>
  <section class="report-hero" id="report">
    <div class="wrap">
      <span class="eyebrow light">學期工作報告 · 對內</span>
      <h1 style="font-size:clamp(2rem,4vw,2.8rem)">從台灣好行巴士，到一頁訂好水上體驗</h1>
      <p class="lead">這學期做了兩個版本。期中的 Explore Taiwan 幫外國旅客搭台灣好行；聽完老師的回饋後，我把範圍縮小到一種活動、把「快速訂購」當成核心，重新做出 Splash。這一頁說明我怎麼做決定、怎麼搭配 AI 開發，以及怎麼驗證成果。</p>
      <div class="grid g4" style="margin-top:28px">
        <div v-for="s in reportStats" :key="s.label" class="card stat dark"><div class="n">{{ s.n }}</div><div class="l">{{ s.label }}</div></div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.eyebrow.light { color: #7FE0D6; }
.stat.dark { background: rgba(255,255,255,.08); border-color: rgba(255,255,255,.15); }
.stat.dark .n { color: #7FE0D6; }
.stat.dark .l { color: #CFE3F2; }
</style>
