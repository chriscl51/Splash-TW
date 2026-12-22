<script setup>
import { onMounted, onBeforeUnmount, ref } from 'vue'
import { createSplashScene, currentSeasonScene } from '../lib/splashScene.js'

const stage = ref(null)
const canvas = ref(null)
const replay = ref(null)
let scene = null

onMounted(() => {
  // 測試用：網址加 ?scene=snow 或 ?scene=dive 可以強制切換
  const forced = new URLSearchParams(location.search).get('scene')
  scene = createSplashScene({
    stage: stage.value,
    canvas: canvas.value,
    replay: replay.value,
    scene: forced === 'snow' || forced === 'dive' ? forced : currentSeasonScene(),
  })
  window.SplashAnim = scene
})
onBeforeUnmount(() => scene?.destroy())
</script>

<template>
  <header class="hero" id="top">
    <div class="wrap hero-grid">
      <div class="hero-copy">
        <span class="eyebrow light">iOS App · 期末專題</span>
        <h1>看照片，就知道<br>想去哪一片水。</h1>
        <p class="lead">Splash 幫來台灣自由行的外國旅客，用照片找到適合自己的水上體驗：和海龜游泳、千米斷崖下划獨木舟、日出 SUP……從心動到拿到票，都在同一個 App 裡完成。</p>
        <div class="btns">
          <a class="btn primary" href="#features">看看怎麼用</a>
          <a class="btn ghost" href="#report">學期工作報告</a>
          <a class="btn ghost" href="https://github.com/chriscl51/Splash-TW" target="_blank" rel="noopener">GitHub 原始碼 ↗</a>
        </div>
      </div>
      <div ref="stage" class="splash-stage" role="img" aria-label="Splash 的 logo 浮在海上的動畫">
        <canvas ref="canvas" aria-hidden="true"></canvas>
        <button ref="replay" type="button" class="splash-replay" aria-label="重播動畫">↻ 再看一次</button>
      </div>
    </div>
  </header>
</template>

<style scoped>
.hero { background: linear-gradient(160deg, var(--deep) 0%, var(--ocean) 70%, var(--teal) 130%); color: #fff; padding: 88px 20px 80px; overflow: hidden; }
.hero .lead { color: #D6E8F5; }
.eyebrow.light { color: #7FE0D6; }
.hero-grid { display: grid; grid-template-columns: 1.1fr .9fr; gap: 40px; align-items: center; }
.hero-copy { animation: rise .8s ease-out both; }
@keyframes rise { from { opacity: 0; transform: translateY(16px); } to { opacity: 1; transform: none; } }
.splash-stage {
  position: relative; width: 100%; max-width: 480px; aspect-ratio: 1; justify-self: center;
  border-radius: 32px; overflow: hidden; background: var(--deep);
  box-shadow: 0 30px 80px rgba(0,0,0,.35), 0 0 0 1px rgba(255,255,255,.12);
}
.splash-stage canvas { position: absolute; inset: 0; width: 100%; height: 100%; }
.splash-replay {
  position: absolute; right: 14px; top: 14px; border: 1px solid rgba(255,255,255,.45);
  background: rgba(6,43,74,.45); color: #fff; border-radius: 999px; padding: 6px 14px;
  font: inherit; font-size: .85rem; cursor: pointer; opacity: 0; transition: opacity .4s; backdrop-filter: blur(6px);
}
.splash-replay.show { opacity: .95; }
.splash-replay:hover { background: rgba(6,43,74,.7); }
@media (max-width: 800px) {
  .hero-grid { grid-template-columns: 1fr; }
  .splash-stage { max-width: 380px; order: -1; }
}
</style>
