// 首頁主視覺動畫引擎（不依賴 Vue，HeroSplash.vue 負責掛載）
//
// 雪人版（12/1–1/6）：雪球在冰崖上越滾越大 → 變成雪人 → 跌進海裡 → 水花濺起
// 跳水版（其他時間）：有人從岩石上跳水 → 水花濺起
// 兩版的結尾相同：水滴聚成去背的水滴 logo → S、p、l、a、s、h 一個個飛到水滴下面 → logo 浮在海上隨浪起伏
//
// 畫面只由「經過的時間 t（秒）」決定，所以重播、測試都會得到同樣的畫面。

const ASSET = (name) => `${import.meta.env.BASE_URL}images/anim/${name}.webp`

// 去背的水滴 logo 和 6 個字母。位置以字樣寬度為 1 的比例表示（從 logo 原圖量出來的）
const LETTERS = [
  { name: 'letter-S', x: -0.006, y: -0.006, w: 0.243, h: 0.278 },
  { name: 'letter-p', x: 0.235, y: 0.072, w: 0.182, h: 0.246 },
  { name: 'letter-l', x: 0.409, y: 0.009, w: 0.089, h: 0.250 },
  { name: 'letter-a', x: 0.495, y: -0.002, w: 0.210, h: 0.261 },
  { name: 'letter-s2', x: 0.659, y: 0.073, w: 0.151, h: 0.188 },
  { name: 'letter-h', x: 0.812, y: 0.003, w: 0.191, h: 0.260 },
]
const LOGO_IMAGES = ['logo-drop', 'logo-drop-holiday', ...LETTERS.map((l) => l.name)]
// Holiday season (snow scene) ends on the snowman drop from the holiday app icon.
const DROP = {
  snow: { name: 'logo-drop-holiday', aspect: 567 / 906 },
  dive: { name: 'logo-drop', aspect: 399 / 591 },
}

const SCENES = {
  snow: {
    bg: 'bg-night-sea',
    images: ['bg-night-sea', 'ice-cliff', 'snowball', 'snowman-stand', 'snowman-fall', 'wave-front', 'splash-crown', 'drop-1', 'drop-2', 'drop-3', 'drop-4', 'drop-5', 'drop-6', 'drop-8', ...LOGO_IMAGES],
    snowfall: true,
  },
  dive: {
    bg: 'bg-day-sea',
    images: ['bg-day-sea', 'dive-rock', 'diver-air', 'wave-front', 'splash-crown', 'drop-1', 'drop-2', 'drop-3', 'drop-4', 'drop-5', 'drop-6', 'drop-8', ...LOGO_IMAGES],
    snowfall: false,
  },
}

// 12/1–1/6（台北時間）用雪人版，和 App 的節慶主題同一段日期
// 直接取台北時間的月、日（不把日期字串再解析回來，Safari 也不會出錯）
export function currentSeasonScene(now = new Date()) {
  const parts = new Intl.DateTimeFormat('en-US', { timeZone: 'Asia/Taipei', month: 'numeric', day: 'numeric' }).formatToParts(now)
  const m = Number(parts.find((p) => p.type === 'month').value)
  const d = Number(parts.find((p) => p.type === 'day').value)
  return m === 12 || (m === 1 && d <= 6) ? 'snow' : 'dive'
}


// ---- 小工具 ----
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v))
const lerp = (a, b, k) => a + (b - a) * k
const easeOut = (k) => 1 - Math.pow(1 - k, 3)
const easeInOut = (k) => (k < 0.5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2)
const backOut = (k) => { const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(k - 1, 3) + c1 * Math.pow(k - 1, 2) }
function rng(seed) {
  return () => {
    seed |= 0; seed = (seed + 0x6D2B79F5) | 0
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}
function loadImage(src) {
  return new Promise((resolve) => {
    const img = new Image()
    img.onload = () => resolve(img)
    img.onerror = () => resolve(null)       // 缺圖時就不畫那一層，不讓整段動畫壞掉
    img.src = src
  })
}

export function createSplashScene({ stage, canvas, replay, scene = currentSeasonScene(), onSettled }) {
  const cfg = SCENES[scene]
  const ctx = canvas.getContext('2d')
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  const img = {}
  let ready = false
  let W = 0, H = 0, dpr = 1
  let tEntry = 2, entryX = 0
  let drops = []
  let raf = null, startTime = null, visible = true, manual = false, destroyed = false

  // ---- 版面（全部以舞台寬度 W 的比例表示）----
  const G = {}
  function layout() {
    const r = stage.getBoundingClientRect()
    W = r.width; H = r.height
    dpr = Math.min(window.devicePixelRatio || 1, 2)
    canvas.width = Math.round(W * dpr); canvas.height = Math.round(H * dpr)

    G.waveTop = H * 0.79                        // 前景浪花圖的上緣
    G.waveH = W * 1.3 * (191 / 1600)            // 浪花圖的高度（寬度 1.3W，可左右重複）
    G.entryY = G.waveTop + G.waveH * 0.42       // 東西碰到水面的高度
    // logo 最後浮在海面上：字樣的下緣稍微沒入浪花
    G.wordW = W * 0.62
    G.wordH = G.wordW * (201 / 643)
    G.wordX = (W - G.wordW) / 2
    G.wordBottom = G.waveTop + G.waveH * 0.22
    G.wordTop = G.wordBottom - G.wordH
    G.dropH = H * 0.33
    G.dropW = G.dropH * (DROP[scene] || DROP.dive).aspect
    G.dropCx = W * 0.5
    G.dropCy = G.wordTop - H * 0.025 - G.dropH / 2
    G.iconCx = G.dropCx; G.iconCy = G.dropCy; G.iconSize = G.dropH

    if (scene === 'snow') {
      G.cliff = { x: -W * 0.12, y: H * 0.44, w: W * 0.6 }
      G.cliff.h = G.cliff.w * (678 / 800)
      // 雪球在冰崖頂面上滾動的路線（冰崖圖片內的比例座標）
      G.rollFrom = cliffPoint(0.14, 0.17)
      G.rollTo = cliffPoint(0.80, 0.21)
      G.ballMax = W * 0.075
    } else {
      G.rock = { x: -W * 0.1, y: H * 0.5, w: W * 0.55 }
      G.rock.h = G.rock.w * (523 / 700)
      G.diverW = W * 0.36
      G.launch = { x: G.rock.x + G.rock.w * 0.86, y: G.rock.y + G.rock.h * 0.08 }
    }
    findEntry()
    buildDrops()
  }
  function cliffPoint(px, py) {
    return { x: G.cliff.x + G.cliff.w * px, y: G.cliff.y + G.cliff.h * py }
  }

  // ---- 結尾：水滴 logo 出現 → 字母一個個飛到水滴下面 → 浮在海上 ----
  const LOGO = { drop: 1.0, letters: 1.35, gap: 0.11, fly: 0.45 }
  const logoStart = () => tEntry + LOGO.drop
  const settleTime = () => tEntry + LOGO.letters + LOGO.gap * (LETTERS.length - 1) + LOGO.fly
  function bob(t) {
    const since = Math.max(0, t - logoStart())
    const k = clamp(since / 0.8)                       // 出現後慢慢開始隨浪起伏
    return { dy: Math.sin(since * 1.7) * H * 0.009 * k, rot: Math.sin(since * 1.15 + 0.6) * 0.022 * k }
  }
  function drawLogo(t) {
    const since = t - logoStart()
    if (since < 0) return
    const b = bob(t)
    ctx.save()
    // 以字樣底部中央為支點搖晃，像浮在水上
    ctx.translate(W / 2, G.wordBottom + b.dy)
    ctx.rotate(b.rot)
    ctx.translate(-W / 2, -G.wordBottom)
    // 水滴：彈出來
    const k = clamp(since / 0.45)
    const sc = lerp(0.25, 1, backOut(k))
    drawImageAt((DROP[scene] || DROP.dive).name, G.dropCx, G.dropCy, G.dropW * sc, G.dropH * sc, 0, clamp(since / 0.12))
    // 字母：從水滴底下飛出來，落到自己的位置
    LETTERS.forEach((L, i) => {
      const lk = clamp((t - (tEntry + LOGO.letters + i * LOGO.gap)) / LOGO.fly)
      if (lk <= 0) return
      const tx = G.wordX + (L.x + L.w / 2) * G.wordW
      const ty = G.wordTop + (L.y + L.h / 2) * G.wordW
      const sx = G.dropCx, sy = G.dropCy + G.dropH * 0.35
      const e = easeOut(lk)
      const x = lerp(sx, tx, e)
      const y = lerp(sy, ty, e) - Math.sin(lk * Math.PI) * H * 0.08
      const s2 = lerp(0.2, 1, backOut(lk))
      const rot = (i - 2.5) * 0.35 * (1 - e)
      drawImageAt(L.name, x, y, L.w * G.wordW * s2, L.h * G.wordW * s2, rot, clamp(lk * 4))
    })
    ctx.restore()
    // 水面上的倒影漣漪
    const rk = clamp((t - settleTime() + 0.3) / 0.6)
    if (rk > 0) {
      for (let j = 0; j < 2; j++) {
        const ph = ((t * 0.5 + j * 0.5) % 1)
        ctx.beginPath()
        ctx.ellipse(W / 2, G.wordBottom + H * 0.004, G.wordW * (0.45 + ph * 0.25), H * (0.012 + ph * 0.01), 0, 0, Math.PI * 2)
        ctx.strokeStyle = `rgba(255,255,255,${0.35 * (1 - ph) * rk})`
        ctx.lineWidth = W * 0.003
        ctx.stroke()
      }
    }
  }
  // 冰崖／岩石在 logo 出現後沉到看不見，讓 logo 單獨浮在海上
  const propAlpha = (t) => 1 - clamp((t - logoStart() + 0.1) / 0.9)

  // ---- 雪人版 ----
  const SNOW = { roll: 1.5, grow: 1.55, fall: 2.3 }
  function ballAt(t) {
    const k = easeInOut(clamp(t / SNOW.roll))
    const x = lerp(G.rollFrom.x, G.rollTo.x, k)
    const y = lerp(G.rollFrom.y, G.rollTo.y, k)        // 接觸點
    const r = lerp(W * 0.018, G.ballMax, easeOut(clamp(t / SNOW.roll)))
    const travelled = Math.hypot(x - G.rollFrom.x, y - G.rollFrom.y)
    return { x, y, r, spin: travelled / Math.max(r, 1) }
  }
  function snowmanSize() {
    const w = (G.ballMax * 2) / 0.53                   // 讓雪人最下面那顆球和雪球一樣大
    return { w, h: w * (748 / 640) }
  }
  function fallAt(t) {
    const b = ballAt(SNOW.roll)
    const s = snowmanSize()
    const dt = Math.max(0, t - SNOW.fall)
    const g = W * 2.6
    const cx = b.x + W * 0.36 * dt
    const cy = b.y - s.h * 0.5 - W * 0.42 * dt + 0.5 * g * dt * dt
    return { cx, cy, angle: 0.15 + 1.9 * dt, s }
  }

  // ---- 跳水版 ----
  const DIVE = { start: 0.35 }
  function diverAt(t) {
    const dt = Math.max(0, t - DIVE.start)
    const vx = W * 0.34, vy = -H * 0.78, g = H * 2.0
    const x = G.launch.x + vx * dt
    const y = G.launch.y + vy * dt + 0.5 * g * dt * dt
    const angle = Math.atan2(vy + g * dt, vx)
    const head = { x: x + Math.cos(angle) * G.diverW * 0.42, y: y + Math.sin(angle) * G.diverW * 0.42 }
    return { x, y, angle, head }
  }

  function findEntry() {
    tEntry = 3
    for (let t = 0; t < 4; t += 0.005) {
      if (scene === 'snow') {
        if (t < SNOW.fall) continue
        const f = fallAt(t)
        if (f.cy >= G.entryY - f.s.h * 0.1) { tEntry = t; entryX = f.cx; return }
      } else {
        const d = diverAt(t)
        if (t > DIVE.start && d.head.y >= G.entryY) { tEntry = t; entryX = d.head.x; return }
      }
    }
  }

  // 濺起的水滴：先往上噴，再飛向水滴 logo 的位置縮小消失
  function buildDrops() {
    const r = rng(20261222)
    const names = cfg.images.filter((n) => n.startsWith('drop-'))
    drops = Array.from({ length: 22 }, (_, i) => ({
      name: names[i % names.length],
      vx: (r() - 0.5) * W * 1.6,
      vy: -(H * 0.9 + r() * H * 0.9),
      size: W * (0.028 + r() * 0.04),
      spin: (r() - 0.5) * 8,
      delay: 0.42 + r() * 0.3,
    }))
  }

  // ---- 繪製 ----
  function drawCover(im) {
    if (!im) { ctx.fillStyle = scene === 'snow' ? '#0B1F4D' : '#0B5FA5'; ctx.fillRect(0, 0, W, H); return }
    ctx.drawImage(im, 0, 0, W, H)
  }
  function drawWave(t) {
    const im = img['wave-front']
    // 浪花圖下面接一塊同色的海水，一路填到底
    ctx.fillStyle = '#012144'
    ctx.fillRect(0, G.waveTop + G.waveH * 0.85, W, H)
    if (!im) return
    const tw = W * 1.3
    const off = -((t * W * 0.05) % tw)
    for (let x = off; x < W; x += tw - 1) ctx.drawImage(im, x, G.waveTop, tw, G.waveH)
  }
  function drawImageAt(name, cx, cy, w, h, angle = 0, alpha = 1) {
    const im = img[name]
    if (!im || alpha <= 0) return
    ctx.save()
    ctx.globalAlpha = alpha
    ctx.translate(cx, cy)
    ctx.rotate(angle)
    ctx.drawImage(im, -w / 2, -h / 2, w, h)
    ctx.restore()
  }

  function drawSnowScene(t) {
    const c = G.cliff
    if (img['ice-cliff']) {
      ctx.save(); ctx.globalAlpha = propAlpha(t)
      ctx.drawImage(img['ice-cliff'], c.x, c.y + (1 - propAlpha(t)) * H * 0.12, c.w, c.h)
      ctx.restore()
    }
    if (t < SNOW.fall) {
      const b = ballAt(Math.min(t, SNOW.roll))
      const grow = clamp((t - SNOW.grow) / 0.3)
      // 雪球
      drawImageAt('snowball', b.x, b.y - b.r, b.r * 2, b.r * 2, b.spin, 1 - clamp(grow * 2))
      // 雪人從雪球長出來（彈一下）
      if (grow > 0) {
        const s = snowmanSize()
        const k = backOut(grow)
        const w = s.w * lerp(0.6, 1, k), h = s.h * lerp(0.45, 1, k)
        const wobble = Math.sin((t - SNOW.grow) * 9) * 0.04 * (1 - clamp((t - SNOW.grow) / 0.7))
        drawImageAt('snowman-stand', b.x, b.y - h / 2, w, h, wobble, clamp(grow * 3))
      }
    } else {
      const f = fallAt(t)
      drawImageAt('snowman-fall', f.cx, f.cy, f.s.w * 0.95, f.s.w * 0.95 * (635 / 640), f.angle)
    }
  }

  function drawDiveScene(t) {
    const r = G.rock
    if (img['dive-rock']) {
      ctx.save(); ctx.globalAlpha = propAlpha(t)
      ctx.drawImage(img['dive-rock'], r.x, r.y + (1 - propAlpha(t)) * H * 0.12, r.w, r.h)
      ctx.restore()
    }
    if (t > tEntry + 0.3) return
    const d = diverAt(t)
    const appear = clamp((t - DIVE.start + 0.2) / 0.2)
    drawImageAt('diver-air', d.x, d.y, G.diverW, G.diverW * (186 / 700), d.angle, appear)
  }

  function drawSplash(t) {
    const since = t - tEntry
    if (since < 0) return
    // 皇冠形水花：從水面冒出來，然後往下沉、淡掉
    const rise = clamp(since / 0.24)
    const fade = 1 - clamp((since - 0.5) / 0.45)
    if (fade > 0) {
      const w = W * 0.5 * lerp(0.55, 1, easeOut(rise))
      const h = W * 0.5 * (731 / 800) * lerp(0.15, 1, backOut(rise)) * lerp(1, 0.6, clamp((since - 0.5) / 0.45))
      const im = img['splash-crown']
      if (im) {
        ctx.save()
        ctx.globalAlpha = fade
        ctx.drawImage(im, entryX - w / 2, G.entryY + G.waveH * 0.25 - h, w, h)
        ctx.restore()
      }
    }
    // 水滴
    const g = H * 2.4
    for (const p of drops) {
      const bx = entryX + p.vx * since
      const by = G.entryY + p.vy * since + 0.5 * g * since * since
      const k = easeInOut(clamp((since - p.delay) / 0.55))
      const x = lerp(bx, G.iconCx, k)
      const y = lerp(by, G.iconCy, k)
      const size = p.size * lerp(1, 0.15, k)
      const alpha = 1 - clamp((k - 0.75) / 0.25)
      if (k === 0 && by > G.entryY + G.waveH * 0.3) continue   // 落回水裡
      const im = img[p.name]
      if (!im) continue
      const ratio = im.height / im.width
      drawImageAt(p.name, x, y, size, size * ratio, p.spin * since, alpha)
    }
  }

  // 水滴聚好時，logo 後面亮一圈柔光
  function drawGlow(t) {
    const q = (t - logoStart() + 0.05) / 1.0
    if (q <= 0) return
    const a = q < 1 ? Math.sin(q * Math.PI) : 0
    const settle = clamp(q * 2) * 0.28
    const b = bob(t)
    const cy = G.dropCy + b.dy
    const r = G.dropH * 0.85
    const grad = ctx.createRadialGradient(G.dropCx, cy, r * 0.1, G.dropCx, cy, r)
    grad.addColorStop(0, `rgba(127,224,214,${0.5 * a + settle})`)
    grad.addColorStop(1, 'rgba(127,224,214,0)')
    ctx.fillStyle = grad
    ctx.fillRect(G.dropCx - r, cy - r, r * 2, r * 2)
  }

  const flakes = Array.from({ length: 40 }, (_, i) => { const r = rng(900 + i); return { x: r(), y: r(), sp: 0.035 + r() * 0.05, sz: 0.0015 + r() * 0.003, ph: r() * 6 } })
  function drawSnowfall(t) {
    ctx.fillStyle = 'rgba(255,255,255,0.8)'
    for (const f of flakes) {
      const y = ((f.y + t * f.sp) % 1) * H
      const x = f.x * W + Math.sin(t * 1.1 + f.ph) * W * 0.012
      ctx.beginPath(); ctx.arc(x, y, f.sz * W, 0, Math.PI * 2); ctx.fill()
    }
  }

  function render(t) {
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
    ctx.clearRect(0, 0, W, H)
    drawCover(img[cfg.bg])
    if (!ready) return
    if (scene === 'snow') drawSnowScene(t); else drawDiveScene(t)
    drawGlow(t)
    drawLogo(t)
    drawWave(t)
    drawSplash(t)
    if (cfg.snowfall) drawSnowfall(t)
    const settled = t >= settleTime()
    if (replay) replay.classList.toggle('show', settled && !reduceMotion)
    if (settled && onSettled) onSettled()
  }

  // ---- 播放控制 ----
  function frame(now) {
    if (destroyed) return
    if (startTime === null) startTime = now
    render((now - startTime) / 1000)
    raf = visible && !manual ? requestAnimationFrame(frame) : null
  }
  function play() {
    if (manual || destroyed) return
    if (reduceMotion) { render(settleTime() + 0.01); return }
    startTime = null
    if (raf) cancelAnimationFrame(raf)
    raf = requestAnimationFrame(frame)
  }

  let resizeTimer
  const onResize = () => {
    clearTimeout(resizeTimer)
    resizeTimer = setTimeout(() => { layout(); if (reduceMotion || manual) render(settleTime() + 0.01) }, 120)
  }
  const io = new IntersectionObserver(([e]) => {
    visible = e.isIntersecting
    if (visible && !raf && !reduceMotion && !manual && ready) raf = requestAnimationFrame(frame)
  })

  layout()
  render(0)
  Promise.all(cfg.images.map(async (n) => { img[n] = await loadImage(ASSET(n)) })).then(() => {
    if (destroyed) return
    ready = true
    play()
  })
  if (replay) replay.addEventListener('click', play)
  window.addEventListener('resize', onResize)
  io.observe(stage)

  return {
    play,
    get entry() { return tEntry },
    get settle() { return settleTime() },
    get ready() { return ready },
    renderAt(t) { manual = true; if (raf) cancelAnimationFrame(raf); raf = null; render(t) },
    destroy() {
      destroyed = true
      if (raf) cancelAnimationFrame(raf)
      if (replay) replay.removeEventListener('click', play)
      window.removeEventListener('resize', onResize)
      io.disconnect()
    },
  }
}
