import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// base: './' 讓網站放在任何路徑都能用（GitHub Pages 的 /Splash-TW/ 也可以）
export default defineConfig({
  plugins: [vue()],
  base: './',
})
