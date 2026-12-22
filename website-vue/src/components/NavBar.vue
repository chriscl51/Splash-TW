<script setup>
import { onMounted, onBeforeUnmount, ref } from 'vue'
import { navProduct, navReport } from '../data/content.js'

// 捲動時標出目前所在的區塊，報告時可以直接用導覽列跳段落
const active = ref('')
let io
onMounted(() => {
  io = new IntersectionObserver((entries) => {
    entries.forEach((e) => { if (e.isIntersecting) active.value = '#' + e.target.id })
  }, { rootMargin: '-45% 0px -50% 0px' })
  ;[...navProduct, ...navReport].forEach(({ href }) => {
    const el = document.querySelector(href)
    if (el) io.observe(el)
  })
})
onBeforeUnmount(() => io?.disconnect())
</script>

<template>
  <nav class="nav">
    <div class="nav-inner">
      <a class="brand" href="#top">Splash<span>.</span></a>
      <a v-for="l in navProduct" :key="l.href" class="link" :class="{ active: active === l.href }" :href="l.href">{{ l.label }}</a>
      <span class="nav-sep"></span>
      <span class="nav-label">報告</span>
      <a v-for="l in navReport" :key="l.href" class="link" :class="{ active: active === l.href }" :href="l.href">{{ l.label }}</a>
      <a class="link gh" href="https://github.com/chriscl51/Splash-TW" target="_blank" rel="noopener">GitHub ↗</a>
    </div>
  </nav>
</template>
