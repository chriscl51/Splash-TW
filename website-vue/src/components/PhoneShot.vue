<script setup>
// 一張手機截圖或短影片（video）；都沒有時顯示待補的虛線框
defineProps({
  src: { type: String, default: null },
  video: { type: String, default: null },
  poster: { type: String, default: null },
  alt: { type: String, default: '' },
  title: { type: String, default: '' },
  hint: { type: String, default: '' },
  caption: { type: String, default: '' },
  download: { type: String, default: '' },
})
</script>

<template>
  <figure>
    <video v-if="video" class="shot" :src="video" :poster="poster" :aria-label="alt" autoplay muted loop playsinline preload="metadata"></video>
    <a v-else-if="src && download" :href="download" download><img class="shot" :src="src" :alt="alt" loading="lazy"></a>
    <img v-else-if="src" class="shot" :src="src" :alt="alt" loading="lazy">
    <div v-else class="slot phone"><b>{{ title }}</b>{{ hint }}</div>
    <figcaption v-if="caption || $slots.default"><slot>{{ caption }}</slot></figcaption>
  </figure>
</template>
