<script setup>
import { results, decisions, limits, nextSteps } from '../data/content.js'
</script>

<template>
  <section id="reflection">
    <span class="eyebrow">05 · 成果與反思</span>
    <h2>做到了什麼，放棄了什麼</h2>

    <h3 style="margin-top:24px">完成的成果</h3>
    <div class="grid g3">
      <div v-for="r in results" :key="r.title" class="card"><h3>{{ r.title }}</h3><p>{{ r.text }}</p></div>
    </div>

    <h3 style="margin-top:36px">遇到的問題</h3>
    <div class="grid g2">
      <div class="card"><h3>點子被自己的經驗限制</h3><p>要為「預訂行程」想出有創意的做法或解法很難，我的點子常常被自己的旅遊經驗框住。</p></div>
      <div class="card"><h3>想兼顧創意與實用</h3><p>我想做得既有創意又實用，但訂行程的 App 已經是很成熟的市場，不再是沒人探索過的領域。</p></div>
    </div>

    <h3 id="decisions" style="margin-top:36px">重要取捨</h3>
    <div class="table-wrap">
      <table>
        <tr><th style="width:22%">決定</th><th>原因</th><th style="width:30%">代價</th></tr>
        <tr v-for="[d, why, cost] in decisions" :key="d"><td>{{ d }}</td><td v-html="why"></td><td>{{ cost }}</td></tr>
      </table>
    </div>

    <h3 id="limits" style="margin-top:36px">已知限制與下一步</h3>
    <div class="grid g2">
      <div class="card">
        <h3 style="color:var(--coral)">已知限制</h3>
        <p><template v-for="l in limits" :key="l">• <span v-html="l"></span><br></template></p>
      </div>
      <div class="card">
        <h3 style="color:var(--teal)">下一步</h3>
        <p><template v-for="n in nextSteps" :key="n">• <span v-html="n"></span><br></template></p>
      </div>
    </div>
  </section>
</template>
