<script setup>
import { features } from '../data/content.js'
</script>

<template>
  <section class="alt" id="features">
    <div class="wrap">
      <span class="eyebrow">功能介紹</span>
      <h2>從「好想去」到「拿到票」</h2>
      <p class="lead">App 有四個分頁：探索、配對、我的行程、個人設定。以下依照旅客實際使用的順序介紹。</p>
      <div class="grid g2" style="margin-top:32px">
        <div v-for="f in features" :key="f.title" class="card">
          <span class="icon">{{ f.icon }}</span>
          <h3>{{ f.title }}</h3>
          <p v-for="(p, i) in f.paras" :key="i" v-html="p"></p>
        </div>
      </div>
    </div>
  </section>
</template>
