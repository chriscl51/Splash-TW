<script setup>
import NavBar from './components/NavBar.vue'
import HeroSplash from './components/HeroSplash.vue'
import ProblemSection from './components/ProblemSection.vue'
import FeatureSection from './components/FeatureSection.vue'
import DemoSection from './components/DemoSection.vue'
import ExperienceSection from './components/ExperienceSection.vue'
import PressKit from './components/PressKit.vue'
import ReportIntro from './components/ReportIntro.vue'
import ReportToc from './components/ReportToc.vue'
import ReportJourney from './components/ReportJourney.vue'
import ReportArchitecture from './components/ReportArchitecture.vue'
import ReportUI from './components/ReportUI.vue'
import ReportAgent from './components/ReportAgent.vue'
import ReportReflection from './components/ReportReflection.vue'
import SiteFooter from './components/SiteFooter.vue'
</script>

<template>
  <NavBar />
  <!-- 上半部：對外的產品介紹 -->
  <HeroSplash />
  <ProblemSection />
  <FeatureSection />
  <DemoSection />
  <ExperienceSection />
  <PressKit />
  <!-- 下半部：對內的學期工作報告 -->
  <ReportIntro />
  <div class="report-layout">
    <ReportToc />
    <main class="report-main">
      <ReportJourney />
      <ReportArchitecture />
      <ReportUI />
      <ReportAgent />
      <ReportReflection />
    </main>
  </div>
  <SiteFooter />
</template>
