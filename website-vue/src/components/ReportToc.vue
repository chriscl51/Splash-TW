<script setup>
import { reportToc } from '../data/content.js'
</script>

<template>
  <aside class="toc">
    <template v-for="s in reportToc" :key="s.href">
      <a :href="s.href"><span class="num">{{ s.num }}</span>{{ s.label }}</a>
      <a v-for="[href, label] in s.subs" :key="href" class="sub" :href="href">{{ label }}</a>
    </template>
  </aside>
</template>
