<script setup>
import { ref } from 'vue'
import PhoneShot from './PhoneShot.vue'
import { appIcons, blurbs, facts, pressShots, brandColors, holidayColors } from '../data/content.js'

const copied = ref('')
async function copy(b) {
  await navigator.clipboard.writeText(b.text)
  copied.value = b.label
  setTimeout(() => (copied.value = ''), 1500)
}
</script>

<template>
  <section id="presskit">
    <div class="wrap">
      <span class="eyebrow">Press Kit</span>
      <h2>宣傳素材</h2>
      <p class="lead">想介紹 Splash？以下素材可以自由使用。</p>

      <h3 style="margin-top:32px">App 圖示</h3>
      <div class="grid icon-grid">
        <figure v-for="i in appIcons" :key="i.src" class="kit-item">
          <img :src="i.src" :alt="i.alt">
          <figcaption><b>{{ i.label }}</b>{{ i.note }}<br><a :href="i.src" download>下載</a></figcaption>
        </figure>
      </div>

      <h3 style="margin-top:40px">產品簡介</h3>
      <div class="grid" style="gap:14px">
        <div v-for="b in blurbs" :key="b.label" class="copybox">
          <button type="button" @click="copy(b)">{{ copied === b.label ? '已複製' : '複製' }}</button>
          <b>{{ b.label }}</b>
          <p>{{ b.text }}</p>
        </div>
      </div>

      <h3 style="margin-top:40px">基本資訊</h3>
      <div class="table-wrap">
        <table>
          <tr><th style="width:30%">項目</th><th>內容</th></tr>
          <tr v-for="[k, v] in facts" :key="k"><td>{{ k }}</td><td v-html="v"></td></tr>
        </table>
      </div>

      <h3 style="margin-top:40px">截圖下載</h3>
      <div class="phones">
        <PhoneShot v-for="s in pressShots" :key="s.file" :src="`images/web/${s.file}.jpg`" :alt="`Splash 截圖：${s.label}`" :download="`images/press/${s.file}.png`">
          {{ s.label }}・1206×2622 PNG<br><a :href="`images/press/${s.file}.png`" download>下載</a>
        </PhoneShot>
      </div>

      <h3 style="margin-top:40px">品牌色</h3>
      <div class="grid g6">
        <div v-for="c in brandColors" :key="c.name" class="swatch"><div :style="{ background: c.hex }"></div><p><b>{{ c.name }}</b> {{ c.hex }}<br>{{ c.use }}</p></div>
      </div>
      <h3 style="margin-top:28px">節慶配色（12/1–1/6）</h3>
      <div class="grid g6">
        <div v-for="c in holidayColors" :key="c.name" class="swatch"><div :style="{ background: c.hex }"></div><p><b>{{ c.name }}</b> {{ c.hex }}<br>{{ c.use }}</p></div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.icon-grid { max-width: 560px; grid-template-columns: 1fr 1fr; }
</style>
