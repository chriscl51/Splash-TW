import { createApp } from 'vue'
import './global.css'
import App from './App.vue'
import { currentSeasonScene } from './lib/splashScene.js'

// Same season as the app (12/1–1/6, Asia/Taipei): the browser tab shows the holiday icon.
if (currentSeasonScene() === 'snow') {
  const icon = document.querySelector('link[rel="icon"]')
  if (icon) icon.href = 'images/splash-icon-holiday.png'
}

createApp(App).mount('#app')
