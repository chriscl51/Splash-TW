<script setup>
import PhoneShot from './PhoneShot.vue'
import { coreShots, moreShots } from '../data/content.js'
</script>

<template>
  <section id="demo">
    <div class="wrap">
      <span class="eyebrow">截圖與示範</span>
      <h2>核心流程：滑 → 看 → 訂 → 出發</h2>
      <p class="lead">以下是實際 App 畫面（非設計稿），在 iPhone 18 Pro 模擬器上拍攝。12 月拍攝，所以看得到聖誕節慶主題。</p>
      <div class="phones" style="margin-top:28px">
        <PhoneShot v-for="s in coreShots" :key="s.title" v-bind="s" />
      </div>
      <div class="grid g2" style="margin-top:40px">
        <div>
          <h3>示範影片</h3>
          <figure class="demo-video">
            <video controls muted playsinline preload="metadata" :poster="'videos/demo-poster.jpg'">
              <source :src="'videos/demo.mp4'" type="video/mp4">
            </video>
            <figcaption>約 1 分鐘：探索 → 詳情 → 一頁預訂 → 票券 → 我的行程（已剪掉操作時的等待空檔）</figcaption>
          </figure>
        </div>
        <div>
          <h3>更多畫面</h3>
          <div class="phones">
            <PhoneShot v-for="s in moreShots" :key="s.title" v-bind="s" />
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.demo-video { margin: 0; }
.demo-video video { display: block; width: 100%; max-width: 300px; margin: 0 auto; border-radius: 28px; background: var(--deep); box-shadow: 0 10px 30px rgba(6,43,74,.18); }
.demo-video figcaption { text-align: center; color: var(--muted); font-size: .88rem; margin-top: 10px; }
</style>
