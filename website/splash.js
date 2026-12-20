// 主視覺動畫：有人跳水 → 水花濺起 → 水滴聚成 Splash 的水滴 → 停在 App 圖示上
// 整個畫面只由「經過的時間 t（秒）」決定，所以重播、測試都會得到一樣的結果。
(() => {
  const stage = document.getElementById('splashStage');
  const canvas = document.getElementById('splashCanvas');
  const icon = document.getElementById('splashIcon');
  const replay = document.getElementById('splashReplay');
  if (!stage || !canvas || !icon) return;
  const ctx = canvas.getContext('2d');

  // 12/1–1/6 和 App 一樣換成雪人節慶圖示（日期以台北時間計算）
  const taipei = new Date(new Date().toLocaleString('en-US', { timeZone: 'Asia/Taipei' }));
  const month = taipei.getMonth(), day = taipei.getDate();
  const forced = new URLSearchParams(location.search).get('icon');   // 測試用：?icon=main 或 ?icon=holiday
  const holiday = forced ? forced === 'holiday' : (month === 11 || (month === 0 && day <= 6));
  // 水滴在圖示裡的位置（以圖示寬度為 1 的比例）
  const DROP = holiday
    ? { cx: 0.50, top: 0.08, bottom: 0.80, w: 0.52, src: 'images/splash-icon-holiday.png' }
    : { cx: 0.49, top: 0.11, bottom: 0.68, w: 0.41, src: 'images/splash-icon.png' };
  icon.src = DROP.src;
  // 節慶期間播「雪球 → 雪人 → 掉進海裡」，其他時間播「跳水」（測試用：?scene=snow 或 ?scene=dive）
  const SCENE = new URLSearchParams(location.search).get('scene') || (holiday ? 'snow' : 'dive');

  const TEAL = [18, 168, 157];
  const N = 150;
  const FLIGHT = 1.05;          // 跳水在空中的時間
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  let W = 0, H = 0, S = 1, dpr = 1;
  let geo = null;               // 依畫布大小算出的位置
  let particles = [];
  let tEntry = FLIGHT;          // 入水的時間（resize 時重算）

  // 固定種子的亂數，重播時水花一模一樣
  function rng(seed) {
    return () => {
      seed |= 0; seed = (seed + 0x6D2B79F5) | 0;
      let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }
  const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
  const lerp = (a, b, k) => a + (b - a) * k;
  const easeInOut = k => (k < 0.5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2);

  function dropPath(x0, y0, w, h) {
    const r = w / 2, cx = x0 + r, cy = y0 + h - r, tipX = x0 + w * 0.62;
    const p = new Path2D();
    p.moveTo(tipX, y0);
    p.quadraticCurveTo(x0 + w * 0.98, y0 + h * 0.42, x0 + w, cy);
    p.arc(cx, cy, r, 0, Math.PI, false);
    p.quadraticCurveTo(x0 + w * 0.06, y0 + h * 0.40, tipX, y0);
    return p;
  }

  function layout() {
    const rect = stage.getBoundingClientRect();
    W = rect.width; H = rect.height; S = W / 440;
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(W * dpr); canvas.height = Math.round(H * dpr);

    const tile = W * 0.5, tileCx = W * 0.5, tileCy = H * 0.42;
    const tx0 = tileCx - tile / 2, ty0 = tileCy - tile / 2;
    const d = {
      x0: tx0 + (DROP.cx - DROP.w / 2) * tile,
      y0: ty0 + DROP.top * tile,
      w: DROP.w * tile,
      h: (DROP.bottom - DROP.top) * tile,
    };
    geo = {
      waterY: H * 0.86,
      entryX: W * 0.5,
      start: { x: W * 0.06, y: H * 0.12 },
      ctrl: { x: W * 0.30, y: -H * 0.16 },
      end: { x: W * 0.5, y: H * 0.86 + H * 0.12 },
      tile, tileCx, tileCy, drop: d,
      path: dropPath(d.x0, d.y0, d.w, d.h),
    };

    // 雪球版：左邊一塊積雪的冰崖，雪球沿著斜坡滾下去
    geo.ledge = { x0: -W * 0.02, y0: H * 0.33, x1: W * 0.40, y1: H * 0.42 };

    // 入水時間與位置：跳水者的頭、或雪人的底部碰到水面的那一刻
    if (SCENE === 'snow') {
      tEntry = SNOW.fall + 2;
      for (let t = SNOW.fall; t <= SNOW.fall + 2; t += 0.005) {
        const f = snowmanAt(t);
        if (f.y >= geo.waterY) { tEntry = t; geo.entryX = f.x; break; }
      }
    } else {
      tEntry = FLIGHT;
      for (let t = 0; t <= FLIGHT; t += 0.005) {
        if (diverAt(t).y >= geo.waterY) { tEntry = t; break; }
      }
    }

    // 水滴：各自的拋射速度，以及要聚集到水滴形狀裡的位置
    const r = rng(20261222);
    const probe = document.createElement('canvas').getContext('2d');
    particles = [];
    for (let i = 0; i < N; i++) {
      let tx, ty, tries = 0;
      do {
        tx = d.x0 + r() * d.w; ty = d.y0 + r() * d.h; tries++;
      } while (!probe.isPointInPath(geo.path, tx, ty) && tries < 200);
      const strong = i % 2 === 0;
      particles.push({
        vx: (r() - 0.5) * 2 * (strong ? 210 : 330) * S,
        vy: -((strong ? 720 : 480) + r() * 380) * S,
        size: (2.2 + r() * 2.6) * S,
        tx, ty,
        delay: 0.30 + (i / N) * 0.22 + r() * 0.05,
      });
    }
  }

  // 跳水者的位置與方向（二次貝茲曲線，越後面越快，像被重力加速）
  function diverAt(t) {
    const p = Math.pow(clamp(t / FLIGHT), 1.35);
    const { start: a, ctrl: c, end: b } = geo;
    const u = 1 - p;
    const x = u * u * a.x + 2 * u * p * c.x + p * p * b.x;
    const y = u * u * a.y + 2 * u * p * c.y + p * p * b.y;
    const dx = 2 * u * (c.x - a.x) + 2 * p * (b.x - c.x);
    const dy = 2 * u * (c.y - a.y) + 2 * p * (b.y - c.y);
    return { x, y, angle: Math.atan2(dy, dx) };
  }

  // ---- 雪球版 ----
  const SNOW = { roll: 1.45, mid: 1.5, head: 1.72, face: 1.9, fall: 2.15 };
  const ledgeY = (x) => {
    const L = geo.ledge;
    return L.y0 + (L.y1 - L.y0) * ((x - L.x0) / (L.x1 - L.x0));
  };
  const ballR = (t) => lerp(4, 24, easeInOut(clamp(t / SNOW.roll))) * S;
  // 滾動中的雪球：x 是接觸點，y 是斜坡表面
  function rollAt(t) {
    const k = clamp(t / SNOW.roll);
    const p = k * k * (3 - 2 * k);
    const x = lerp(W * 0.03, geo.ledge.x1 - 24 * S * 0.9, p);
    return { x, y: ledgeY(x), r: ballR(t), spin: (x - W * 0.03) / (12 * S) };
  }
  // 掉下去的雪人：底部中心點的位置與傾斜角度
  function snowmanAt(t) {
    const start = rollAt(SNOW.roll);
    const dt = Math.max(0, t - SNOW.fall);
    const g = 1500 * S;
    return {
      x: start.x + 95 * S * dt,
      y: start.y - 40 * S * dt + 0.5 * g * dt * dt,
      angle: 1.4 * dt * dt + 0.6 * dt,
    };
  }
  function drawLedge(t) {
    const L = geo.ledge;
    ctx.save();
    ctx.globalAlpha = 1 - 0.6 * clamp((t - tEntry - 1.3) / 0.7);   // 圖示出現後，冰崖淡到背景
    ctx.beginPath();
    ctx.moveTo(L.x0, L.y0);
    ctx.lineTo(L.x1, L.y1);
    ctx.quadraticCurveTo(L.x1 + 10 * S, L.y1 + 6 * S, L.x1 + 6 * S, L.y1 + 30 * S);
    ctx.lineTo(L.x1 - 6 * S, geo.waterY + 30 * S);
    ctx.lineTo(L.x0, geo.waterY + 30 * S);
    ctx.closePath();
    const g = ctx.createLinearGradient(0, L.y0, 0, geo.waterY);
    g.addColorStop(0, 'rgba(225,238,252,0.95)');
    g.addColorStop(1, 'rgba(160,195,230,0.55)');
    ctx.fillStyle = g;
    ctx.fill();
    // 積雪的表面
    ctx.beginPath();
    ctx.moveTo(L.x0, L.y0 - 2 * S);
    ctx.lineTo(L.x1, L.y1 - 2 * S);
    ctx.quadraticCurveTo(L.x1 + 8 * S, L.y1 + 2 * S, L.x1 + 2 * S, L.y1 + 8 * S);
    ctx.lineTo(L.x0, L.y0 + 8 * S);
    ctx.closePath();
    ctx.fillStyle = '#fff';
    ctx.fill();
    ctx.restore();
  }
  function snowBall(cx, cy, r) {
    const g = ctx.createRadialGradient(cx - r * 0.35, cy - r * 0.4, r * 0.1, cx, cy, r);
    g.addColorStop(0, '#ffffff');
    g.addColorStop(1, '#cfe0f3');
    ctx.beginPath();
    ctx.arc(cx, cy, r, 0, Math.PI * 2);
    ctx.fillStyle = g;
    ctx.fill();
  }
  const pop = (t, at) => {           // 0 → 1，最後稍微彈一下
    const k = clamp((t - at) / 0.24);
    if (k === 0) return 0;
    const c1 = 1.70158, c3 = c1 + 1;
    return 1 + c3 * Math.pow(k - 1, 3) + c1 * Math.pow(k - 1, 2);
  };
  function drawSnowScene(t) {
    drawLedge(t);
    if (t < SNOW.fall) {
      // 滾動的雪球，表面的小凹痕跟著轉
      const b = rollAt(Math.min(t, SNOW.roll));
      const cx = b.x, cy = b.y - b.r;
      snowBall(cx, cy, b.r);
      ctx.fillStyle = 'rgba(140,175,215,0.55)';
      for (let k = 0; k < 3; k++) {
        const a = b.spin + k * 2.1;
        ctx.beginPath();
        ctx.arc(cx + Math.cos(a) * b.r * 0.55, cy + Math.sin(a) * b.r * 0.55, b.r * 0.12, 0, Math.PI * 2);
        ctx.fill();
      }
      drawSnowmanTop(cx, cy, b.r, t, 0);
    } else if (t <= tEntry + 0.25) {
      const f = snowmanAt(t);
      const R = 24 * S;
      ctx.save();
      ctx.beginPath(); ctx.rect(0, 0, W, geo.waterY + 1); ctx.clip();
      ctx.translate(f.x, f.y);
      ctx.rotate(f.angle);
      snowBall(0, -R, R);
      drawSnowmanTop(0, -R, R, t, 1);
      ctx.restore();
    }
  }
  // 中間的雪球、頭、眼睛和紅蘿蔔鼻子，依序冒出來
  function drawSnowmanTop(cx, cy, R, t, done) {
    const m = done ? 1 : pop(t, SNOW.mid), h = done ? 1 : pop(t, SNOW.head);
    const f = done ? 1 : clamp((t - SNOW.face) / 0.2);
    if (m <= 0) return;
    const r2 = R * 0.72 * m, y2 = cy - R - R * 0.72 * 0.85;
    snowBall(cx, y2, r2);
    if (f > 0) {
      ctx.fillStyle = `rgba(20,30,50,${f})`;
      for (let k = -1; k <= 1; k++) {
        ctx.beginPath(); ctx.arc(cx + R * 0.08, y2 + k * r2 * 0.38, R * 0.07, 0, Math.PI * 2); ctx.fill();
      }
    }
    if (h <= 0) return;
    const r3 = R * 0.52 * h, y3 = y2 - R * 0.72 * 0.85 - R * 0.52 * 0.8;
    snowBall(cx, y3, r3);
    if (f > 0) {
      ctx.fillStyle = `rgba(20,30,50,${f})`;
      ctx.beginPath(); ctx.arc(cx - r3 * 0.05, y3 - r3 * 0.2, r3 * 0.12, 0, Math.PI * 2); ctx.fill();
      ctx.beginPath(); ctx.arc(cx + r3 * 0.38, y3 - r3 * 0.2, r3 * 0.12, 0, Math.PI * 2); ctx.fill();
      ctx.beginPath();
      ctx.moveTo(cx + r3 * 0.25, y3 - r3 * 0.02);
      ctx.lineTo(cx + r3 * 0.25 + r3 * 1.0 * f, y3 + r3 * 0.1);
      ctx.lineTo(cx + r3 * 0.25, y3 + r3 * 0.22);
      ctx.closePath();
      ctx.fillStyle = `rgba(244,121,32,${f})`;
      ctx.fill();
    }
  }
  // 背景飄雪
  const flakes = Array.from({ length: 36 }, (_, i) => { const r = rng(900 + i); return { x: r(), y: r(), sp: 0.04 + r() * 0.06, sz: 0.8 + r() * 1.6, ph: r() * 6 }; });
  function drawSnowfall(t) {
    ctx.fillStyle = 'rgba(255,255,255,0.75)';
    for (const f of flakes) {
      const y = ((f.y + t * f.sp) % 1) * geo.waterY;
      const x = f.x * W + Math.sin(t * 1.2 + f.ph) * 6 * S;
      ctx.beginPath(); ctx.arc(x, y, f.sz * S, 0, Math.PI * 2); ctx.fill();
    }
  }

  function waveY(x, t) {
    return geo.waterY + Math.sin(x * 0.02 / S + t * 2.0) * 3 * S + Math.sin(x * 0.045 / S - t * 1.3) * 2 * S;
  }

  function drawWater(t) {
    ctx.beginPath();
    ctx.moveTo(0, H);
    for (let x = 0; x <= W + 4; x += 6) ctx.lineTo(x, waveY(x, t));
    ctx.lineTo(W, H);
    ctx.closePath();
    // 左右兩側淡出，水面不會像一個方框
    const edge = (a) => {
      const g = ctx.createLinearGradient(0, 0, W, 0);
      g.addColorStop(0, 'rgba(255,255,255,0)');
      g.addColorStop(0.18, `rgba(255,255,255,${a})`);
      g.addColorStop(0.82, `rgba(255,255,255,${a})`);
      g.addColorStop(1, 'rgba(255,255,255,0)');
      return g;
    };
    ctx.fillStyle = edge(0.13);
    ctx.fill();
    ctx.beginPath();
    for (let x = 0; x <= W + 4; x += 6) ctx[x ? 'lineTo' : 'moveTo'](x, waveY(x, t));
    ctx.strokeStyle = edge(0.6);
    ctx.lineWidth = 1.6 * S;
    ctx.stroke();
  }

  // 流線型的跳水姿勢：雙手併攏在頭前，身體與雙腿一直線
  function drawDiver(t) {
    if (t > tEntry + 0.25) return;
    const { x, y, angle } = diverAt(t);
    ctx.save();
    ctx.beginPath();
    ctx.rect(0, 0, W, geo.waterY + 1);   // 入水後的部分藏在水面下
    ctx.clip();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.scale(S * 1.45, S * 1.45);
    ctx.fillStyle = 'rgba(255,255,255,0.96)';
    ctx.strokeStyle = 'rgba(255,255,255,0.96)';
    ctx.lineCap = 'round';
    // 雙手
    ctx.lineWidth = 4;
    ctx.beginPath(); ctx.moveTo(4, -2); ctx.lineTo(30, 0); ctx.stroke();
    // 頭
    ctx.beginPath(); ctx.arc(10, 0, 5.4, 0, Math.PI * 2); ctx.fill();
    // 身體
    ctx.beginPath();
    ctx.moveTo(4, -5); ctx.quadraticCurveTo(-6, -7, -18, -4.5);
    ctx.lineTo(-18, 4.5); ctx.quadraticCurveTo(-6, 7, 4, 5);
    ctx.closePath(); ctx.fill();
    // 雙腿與腳尖
    ctx.beginPath();
    ctx.moveTo(-17, -4.2); ctx.lineTo(-42, -1.6); ctx.lineTo(-47, -3.2);
    ctx.lineTo(-47, 1.4); ctx.lineTo(-42, 1.6); ctx.lineTo(-17, 4.2);
    ctx.closePath(); ctx.fill();
    ctx.restore();
  }

  function drawRipples(t) {
    const since = t - tEntry;
    if (since < 0) return;
    for (let k = 0; k < 3; k++) {
      const q = (since - k * 0.16) / 1.7;
      if (q <= 0 || q >= 1) continue;
      const rx = (12 + q * 150) * S;
      ctx.beginPath();
      ctx.ellipse(geo.entryX, geo.waterY + 2 * S, rx, rx * 0.2, 0, 0, Math.PI * 2);
      ctx.strokeStyle = `rgba(255,255,255,${(1 - q) * 0.6})`;
      ctx.lineWidth = 1.6 * S;
      ctx.stroke();
    }
  }

  function drawParticles(t) {
    const since = t - tEntry;
    if (since < 0) return;
    const g = 1500 * S;
    const fade = 1 - clamp((since - 1.45) / 0.35);
    if (fade <= 0) return;
    for (const p of particles) {
      const bx = geo.entryX + p.vx * since;
      const by = geo.waterY + p.vy * since + 0.5 * g * since * since;
      const b = easeInOut(clamp((since - p.delay) / 0.7));
      const x = lerp(bx, p.tx, b);
      const y = lerp(by, p.ty, b);
      if (b < 0.02 && by > geo.waterY + 4 * S) continue;   // 落回水裡就看不到了
      const size = lerp(p.size, 3.3 * S, b);
      const c = [lerp(255, TEAL[0], b), lerp(255, TEAL[1], b), lerp(255, TEAL[2], b)].map(Math.round);
      ctx.beginPath();
      ctx.arc(x, y, size, 0, Math.PI * 2);
      ctx.fillStyle = `rgba(${c[0]},${c[1]},${c[2]},${0.95 * fade})`;
      ctx.fill();
    }
  }

  // 水滴聚好的那一刻，圖示外圍閃一圈光
  function drawGlow(t) {
    const q = (t - tEntry - 1.3) / 0.8;
    if (q <= 0 || q >= 1) return;
    const r = geo.tile * (0.55 + q * 0.3);
    ctx.beginPath();
    ctx.arc(geo.tileCx, geo.tileCy, r, 0, Math.PI * 2);
    ctx.strokeStyle = `rgba(127,224,214,${(1 - q) * 0.7})`;
    ctx.lineWidth = 2.5 * S;
    ctx.stroke();
  }

  function render(t) {
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, W, H);
    if (SCENE === 'snow') {
      drawSnowfall(t);
      drawSnowScene(t);
      drawWater(t);
    } else {
      drawWater(t);
    }
    drawRipples(t);
    if (SCENE !== 'snow') drawDiver(t);
    drawParticles(t);
    drawGlow(t);
    const settled = t >= tEntry + 1.35;
    icon.classList.toggle('show', settled);
    if (replay) replay.classList.toggle('show', t >= tEntry + 2.1 && !reduceMotion);
  }

  // ---- 播放控制 ----
  let startTime = null, raf = null, visible = true, manual = false;
  function frame(now) {
    if (startTime === null) startTime = now;
    render((now - startTime) / 1000);
    raf = visible ? requestAnimationFrame(frame) : null;
  }
  function play() {
    if (manual) return;
    if (reduceMotion) { render(tEntry + 5); return; }
    icon.classList.remove('show');
    startTime = null;
    if (raf) cancelAnimationFrame(raf);
    raf = requestAnimationFrame(frame);
  }

  layout();
  play();

  if (replay) replay.addEventListener('click', play);
  let resizeTimer;
  window.addEventListener('resize', () => {
    clearTimeout(resizeTimer);
    resizeTimer = setTimeout(() => { layout(); if (reduceMotion || manual) render(tEntry + 5); }, 120);
  });
  // 主視覺不在畫面上時暫停，省電
  new IntersectionObserver(([e]) => {
    visible = e.isIntersecting;
    if (visible && !raf && !reduceMotion && !manual) raf = requestAnimationFrame(frame);
  }).observe(stage);

  // 測試用：停在指定的秒數
  window.SplashAnim = {
    renderAt(t) { manual = true; if (raf) cancelAnimationFrame(raf); raf = null; render(t); },
    get entry() { return tEntry; },
    get scene() { return SCENE; },
    dropBox() { return geo.drop; },
  };
})();
