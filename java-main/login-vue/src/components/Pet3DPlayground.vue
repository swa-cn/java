<template>
  <Teleport to="body">
    <div class="p3d-mask" @click.self="$emit('close')">
      <div class="p3d-card" role="dialog" aria-label="宠物3D互动">
        <header class="p3d-head">
          <div class="p3d-heading">
            <span class="p3d-badge">3D</span>
            <div>
              <h2 class="p3d-title">{{ pet?.name || '宠物' }}</h2>
              <p class="p3d-subtitle">{{ moodText }} · 正在陪你玩</p>
            </div>
          </div>
          <button type="button" class="p3d-close" aria-label="关闭" @click="$emit('close')">×</button>
        </header>

        <div class="p3d-stats">
          <div class="p3d-stat">
            <span class="p3d-stat-label">💗 亲密度</span>
            <span class="p3d-stat-value">{{ intimacy }}</span>
            <i class="p3d-bar"><b class="bar-love" :style="{ width: intimacy + '%' }"></b></i>
          </div>
          <div class="p3d-stat">
            <span class="p3d-stat-label">🍖 饱腹度</span>
            <span class="p3d-stat-value">{{ satiety }}</span>
            <i class="p3d-bar"><b class="bar-food" :style="{ width: satiety + '%' }"></b></i>
          </div>
          <div class="p3d-stat">
            <span class="p3d-stat-label">✨ 心情值</span>
            <span class="p3d-stat-value">{{ mood }}</span>
            <i class="p3d-bar"><b class="bar-mood" :style="{ width: mood + '%' }"></b></i>
          </div>
        </div>

        <div class="p3d-stage-wrap">
          <div ref="mountEl" class="p3d-stage"></div>
          <div v-if="loading" class="p3d-loading">
            <span class="p3d-spin">🐾</span>
            <p>模型加载中{{ loadPercent > 0 ? ' ' + loadPercent + '%' : '…' }}</p>
            <small>高精度手办，首次加载稍等一下</small>
          </div>
          <div v-else-if="errorMsg" class="p3d-loading p3d-error">{{ errorMsg }}</div>
          <span class="p3d-hint">移动鼠标它会看你 · 点它冒爱心 · 拖拽旋转 · 滚轮缩放</span>
          <button type="button" class="p3d-reset" @click="resetView">↺ 复位视角</button>
          <i class="p3d-deco deco-a">✦</i>
          <i class="p3d-deco deco-b">✧</i>
          <i class="p3d-deco deco-c">✦</i>
        </div>

        <div class="p3d-actions">
          <button type="button" class="p3d-btn touch" :disabled="!canTouch" @click="doTouch">
            <span>👋</span>{{ canTouch ? '摸摸' : '今日已满' }}
          </button>
          <button type="button" class="p3d-btn feed" :disabled="!canFeed || feeding" @click="doFeed">
            <span>🍖</span>{{ feeding ? '干饭中…' : (canFeed ? '喂食' : '没食物') }}
          </button>
          <button type="button" class="p3d-btn jump" @click="doAction('jump')"><span>🦘</span>跳一下</button>
        </div>

        <div class="p3d-actions p3d-dock">
          <button type="button" class="p3d-btn" @click="doAction('spin')"><span>🌀</span>转圈</button>
          <button type="button" class="p3d-btn" @click="doAction('nod')"><span>🙂</span>点头</button>
          <button type="button" class="p3d-btn" @click="doAction('shake')"><span>🐾</span>摇头</button>
          <button type="button" class="p3d-btn" @click="doAction('hello')"><span>👋</span>打招呼</button>
          <button type="button" class="p3d-btn" @click="doAction('random')"><span>🎲</span>随机</button>
          <button type="button" class="p3d-btn pet" :class="{ on: petMode }" @click="togglePet">
            <span>💗</span>{{ petMode ? '撒娇中' : '撒娇' }}
          </button>
          <button type="button" class="p3d-btn sound" @click="toggleSound">
            <span>{{ soundOn ? '🔊' : '🔇' }}</span>{{ soundOn ? '音效开' : '音效关' }}
          </button>
        </div>

        <transition name="p3d-toast">
          <p v-if="toast" class="p3d-toast">{{ toast }}</p>
        </transition>
      </div>
    </div>
  </Teleport>
</template>

<script setup>
// =====================================================================
// Pet3DPlayground —— 宠物 3D 互动弹窗（布偶猫 / 三线仓鼠 AI 手办版）
// 模型按宠物类型选择：hamster → three-line-hamster.glb，其余 → ragdoll-cat.glb
// 灯光：亮白通透（无环境贴图、无 Bloom），曝光 1.15
// 动作：6 个基础动作 + 6 个撒娇动作 + 爱心粒子 + Web Audio 音效 + 鼠标跟随
// 父组件接口保持不变：close / interact / feed
// =====================================================================

import { ref, computed, onMounted, onBeforeUnmount } from 'vue'
import * as THREE from 'three'
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js'
import { OrbitControls } from 'three/addons/controls/OrbitControls.js'

const props = defineProps({
  pet: { type: Object, required: true },
  canTouch: { type: Boolean, default: true },
  canFeed: { type: Boolean, default: false }
})
const emit = defineEmits(['close', 'interact', 'feed'])

// 每种宠物加载各自的专属 3D 手办，未匹配时回退到布偶猫
const PET_MODEL_FILES = {
  cat: 'ragdoll-cat.glb',
  dog: 'corgi.glb',
  rabbit: 'rabbit.glb',
  hamster: 'three-line-hamster.glb',
  bird: 'bird.glb',
  fish: 'fish.glb'
}
const modelUrl = computed(() => {
  const file = PET_MODEL_FILES[props.pet?.typeId] || 'ragdoll-cat.glb'
  return `${import.meta.env.BASE_URL}models/${file}`
})
// 金鱼是水里游的，不该站在地面上：悬浮 + 摆尾式轻微摇晃
const isFish = computed(() => props.pet?.typeId === 'fish')

const mountEl = ref(null)
const loading = ref(true)
const loadPercent = ref(0)
const errorMsg = ref('')
const feeding = ref(false)
const toast = ref('')
const petMode = ref(false)
const soundOn = ref(true)
let toastTimer = null
let feedTimer = null

function showToast(msg) {
  toast.value = msg
  clearTimeout(toastTimer)
  toastTimer = setTimeout(() => (toast.value = ''), 1600)
}

function clamp(n, min, max) {
  const v = Number(n)
  return Number.isFinite(v) ? Math.min(max, Math.max(min, v)) : min
}

const intimacy = computed(() => clamp(props.pet?.intimacy, 0, 100))
const satiety = computed(() => clamp(props.pet?.satiety, 0, 100))
const mood = computed(() => clamp(props.pet?.mood, 0, 100))
const moodText = computed(() => {
  const v = mood.value
  if (v >= 85) return '开心到转圈圈'
  if (v >= 65) return '心情不错'
  if (v >= 40) return '有点困啦'
  return '想让你抱抱'
})

/* ---------------- Three.js 场景状态 ---------------- */
let renderer = null
let scene = null
let camera = null
let controls = null
let clock = null
let rafId = 0
let resizeObserver = null
let stageEl = null
let heartTex = null
let pendingMove = null
let pendingDown = null

let model = null
let basePos = null
let baseRot = null
let baseScale = 1
let current = null
let actionStart = 0
let petTimer = 0
let mouseNX = 0
let lookY = 0
let soundEnabled = true
let audioCtx = null

const hearts = []
const disposables = new Set()

/* ---------------- 音效（Web Audio 合成，无需音频文件） ---------------- */
function audio() {
  if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)()
  if (audioCtx.state === 'suspended') audioCtx.resume()
  return audioCtx
}
function playBell() {
  if (!soundEnabled) return
  const c = audio(), t = c.currentTime
  ;[1046.5, 1318.5, 1568, 2093].forEach((f, i) => {
    const o = c.createOscillator(), g = c.createGain()
    o.type = 'sine'
    o.frequency.value = f
    g.gain.setValueAtTime(0, t)
    g.gain.linearRampToValueAtTime(0.07 / (i + 1), t + 0.008)
    g.gain.exponentialRampToValueAtTime(0.0001, t + 1.3)
    o.connect(g).connect(c.destination)
    o.start(t)
    o.stop(t + 1.4)
  })
}
function playMeow() {
  if (!soundEnabled) return
  const c = audio(), t = c.currentTime
  const o = c.createOscillator(), g = c.createGain(), filt = c.createBiquadFilter()
  o.type = 'sawtooth'
  o.frequency.setValueAtTime(420, t)
  o.frequency.exponentialRampToValueAtTime(720, t + 0.14)
  o.frequency.exponentialRampToValueAtTime(380, t + 0.42)
  filt.type = 'lowpass'
  filt.frequency.value = 1800
  filt.Q.value = 3
  g.gain.setValueAtTime(0, t)
  g.gain.linearRampToValueAtTime(0.055, t + 0.05)
  g.gain.exponentialRampToValueAtTime(0.0001, t + 0.5)
  o.connect(filt).connect(g).connect(c.destination)
  o.start(t)
  o.stop(t + 0.55)
}
function toggleSound() {
  soundEnabled = !soundEnabled
  soundOn.value = soundEnabled
}

/* ---------------- 爱心粒子 ---------------- */
function heartTexture() {
  if (heartTex) return heartTex
  const c = document.createElement('canvas')
  c.width = c.height = 64
  const x = c.getContext('2d')
  x.fillStyle = '#ff5fa2'
  x.beginPath()
  x.moveTo(32, 58)
  x.bezierCurveTo(4, 36, 10, 12, 32, 26)
  x.bezierCurveTo(54, 12, 60, 36, 32, 58)
  x.fill()
  heartTex = new THREE.CanvasTexture(c)
  heartTex.colorSpace = THREE.SRGBColorSpace
  return heartTex
}
function burstHearts(origin, n = 22) {
  if (!scene) return
  const g = new THREE.BufferGeometry()
  const pos = new Float32Array(n * 3)
  const vel = []
  for (let i = 0; i < n; i++) {
    pos[i * 3] = origin.x
    pos[i * 3 + 1] = origin.y
    pos[i * 3 + 2] = origin.z
    const a = Math.random() * Math.PI * 2
    const s = 0.5 + Math.random() * 1.4
    vel.push(new THREE.Vector3(Math.cos(a) * s * 0.45, 0.9 + Math.random() * 1.4, Math.sin(a) * s * 0.45))
  }
  g.setAttribute('position', new THREE.BufferAttribute(pos, 3))
  const m = new THREE.PointsMaterial({
    map: heartTexture(), size: 0.18, transparent: true, opacity: 1, depthWrite: false
  })
  const pts = new THREE.Points(g, m)
  scene.add(pts)
  hearts.push({ pts, vel, life: 0 })
}
function updateHearts(dt) {
  for (let i = hearts.length - 1; i >= 0; i--) {
    const h = hearts[i]
    h.life += dt
    const arr = h.pts.geometry.attributes.position.array
    for (let j = 0; j < h.vel.length; j++) {
      h.vel[j].y -= dt * 2.0
      arr[j * 3] += h.vel[j].x * dt
      arr[j * 3 + 1] += h.vel[j].y * dt
      arr[j * 3 + 2] += h.vel[j].z * dt
    }
    h.pts.geometry.attributes.position.needsUpdate = true
    h.pts.material.opacity = Math.max(0, 1 - h.life / 1.6)
    if (h.life > 1.6) {
      scene.remove(h.pts)
      h.pts.geometry.dispose()
      h.pts.material.dispose()
      hearts.splice(i, 1)
    }
  }
}

/* ---------------- 六个基础动作（不变） ---------------- */
const ACTIONS = {
  jump: {
    d: 760, s: 'bell', f: (p) => {
      model.position.y = basePos.y + Math.sin(p * Math.PI) * 0.72
      if (p > 0.8) model.scale.y = baseScale * (1 - Math.sin((p - 0.8) / 0.2 * Math.PI) * 0.13)
    }
  },
  spin: {
    d: 1150, s: 'bell', f: (p) => {
      model.rotation.y = baseRot.y + (1 - Math.pow(1 - p, 3)) * Math.PI * 2
    }
  },
  nod: { d: 820, s: 'meow', f: (p) => { model.rotation.x = Math.sin(p * Math.PI * 4) * 0.24 * (1 - p * 0.3) } },
  shake: { d: 920, s: 'meow', f: (p) => { model.rotation.y = baseRot.y + Math.sin(p * Math.PI * 6) * 0.38 * (1 - p * 0.4) } },
  hello: {
    d: 1050, s: 'bell', f: (p) => {
      model.rotation.z = Math.sin(p * Math.PI * 2) * 0.2
      model.position.y = basePos.y + Math.abs(Math.sin(p * Math.PI * 2)) * 0.2
    }
  }
}

/* ---------------- 撒娇专属动作（连续表演） ---------------- */
const PET_ACTIONS = {
  nuzzle: {
    d: 1400, f: (p) => {
      model.rotation.y = baseRot.y + Math.sin(p * Math.PI * 4) * 0.3 * (1 - p * 0.4)
      model.rotation.x = baseRot.x - Math.sin(p * Math.PI) * 0.14
      model.position.y = basePos.y - Math.sin(p * Math.PI) * 0.06
    }
  },
  beg: {
    d: 1200, f: (p) => {
      model.rotation.x = baseRot.x - Math.sin(p * Math.PI) * 0.26
      model.rotation.z = Math.sin(p * Math.PI * 8) * 0.05
    }
  },
  cuddle: {
    d: 1600, f: (p) => {
      model.rotation.z = Math.sin(p * Math.PI * 3) * 0.1 * (1 - p * 0.3)
      model.position.x = basePos.x + Math.sin(p * Math.PI * 2) * 0.07
      model.position.y = basePos.y + Math.sin(p * Math.PI * 6) * 0.03
    }
  },
  purr: {
    d: 1800, f: (p) => {
      const a = 1 - p
      model.position.y = basePos.y + Math.sin(p * Math.PI * 20) * 0.02 * a
      model.rotation.z = Math.sin(p * Math.PI * 16) * 0.03 * a
    }
  },
  hop: {
    d: 900, f: (p) => {
      model.position.y = basePos.y + Math.sin(p * Math.PI) * 0.3
      model.rotation.z = Math.sin(p * Math.PI * 2) * 0.1
    }
  },
  roll: {
    d: 1300, f: (p) => {
      model.rotation.z = baseRot.z + Math.sin(p * Math.PI) * 0.42
    }
  }
}
const PET_KEYS = Object.keys(PET_ACTIONS)

function resetModel() {
  if (!model) return
  model.position.copy(basePos)
  model.rotation.copy(baseRot)
  model.scale.setScalar(baseScale)
}
function playCurrent() {
  if (!current) return
  if (current.s === 'bell') playBell()
  else if (current.s === 'meow') playMeow()
  else if (petMode.value) playMeow()
}
function doAction(name) {
  if (!model || current) return
  if (name === 'random') {
    const keys = Object.keys(ACTIONS)
    name = keys[Math.floor(Math.random() * keys.length)]
  }
  resetModel()
  current = ACTIONS[name]
  actionStart = performance.now()
  playCurrent()
  const wp = new THREE.Vector3()
  model.getWorldPosition(wp)
  wp.y += 1
  burstHearts(wp)
}
function doPetAction() {
  if (!model || current) return
  resetModel()
  const key = PET_KEYS[Math.floor(Math.random() * PET_KEYS.length)]
  current = PET_ACTIONS[key]
  current.s = 'pet'
  actionStart = performance.now()
  playCurrent()
  const wp = new THREE.Vector3()
  model.getWorldPosition(wp)
  wp.y += 1
  burstHearts(wp, 14)
}
function togglePet() {
  petMode.value = !petMode.value
  petTimer = 0
  if (petMode.value) {
    playMeow()
    doPetAction()
  }
}

/* ---------------- 初始化 ---------------- */
function initThree() {
  const el = mountEl.value
  if (!el) return
  stageEl = el
  const w = Math.max(1, el.clientWidth)
  const h = Math.max(1, el.clientHeight)

  renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true })
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2))
  renderer.setSize(w, h)
  renderer.shadowMap.enabled = true
  renderer.shadowMap.type = THREE.PCFSoftShadowMap
  renderer.toneMapping = THREE.ACESFilmicToneMapping
  renderer.toneMappingExposure = 1.15
  el.appendChild(renderer.domElement)

  scene = new THREE.Scene()

  camera = new THREE.PerspectiveCamera(35, w / h, 0.1, 100)
  camera.position.set(0, 1.2, 5.2)

  controls = new OrbitControls(camera, renderer.domElement)
  controls.enableDamping = true
  controls.dampingFactor = 0.06
  controls.enablePan = false
  controls.target.set(0, 0.9, 0)
  controls.minDistance = 2.5
  controls.maxDistance = 10
  controls.maxPolarAngle = Math.PI * 0.52
  // 金鱼转到正头/正尾方向就只剩一张脸或一团尾鳍，看不出鱼形；
  // 因此只在能同时看清「头 + 身体 + 尾鳍」的小角度范围内展示
  if (isFish.value) {
    controls.minAzimuthAngle = -Math.PI / 7
    controls.maxAzimuthAngle = Math.PI / 7
  }
  controls.autoRotate = !isFish.value
  controls.autoRotateSpeed = 0.55
  controls.addEventListener('start', () => { controls.autoRotate = false })

  // 灯光：亮白通透（无环境贴图、无轮廓光，亮而不灰）
  scene.add(new THREE.AmbientLight(0xffffff, 1.6))
  const key = new THREE.DirectionalLight(0xffffff, 2.2)
  key.position.set(3, 6, 4)
  key.castShadow = true
  key.shadow.mapSize.set(1024, 1024)
  scene.add(key)
  const fill = new THREE.DirectionalLight(0xffd6e8, 0.9)
  fill.position.set(-4, 2, -3)
  scene.add(fill)

  const ground = new THREE.Mesh(
    new THREE.CircleGeometry(2.4, 64),
    new THREE.ShadowMaterial({ opacity: isFish.value ? 0.06 : 0.12 })
  )
  ground.rotation.x = -Math.PI / 2
  ground.receiveShadow = true
  scene.add(ground)

  const loader = new GLTFLoader()
  const url = modelUrl.value
  loader.load(
    url,
    (gltf) => {
      model = gltf.scene
      model.traverse((o) => {
        if (o.isMesh) {
          o.castShadow = true
          o.receiveShadow = true
        }
      })
      const box = new THREE.Box3().setFromObject(model)
      const center = box.getCenter(new THREE.Vector3())
      const size = box.getSize(new THREE.Vector3())
      const longest = Math.max(size.x, size.y, size.z)
      const fitScale = 2.05 / longest
      // 只有「最长轴是前后深度」的鱼正面看才会显小，此时放大一点补齐构图；
      // 当前模型最长轴就是鱼身长度，按原比例即可
      baseScale = fitScale * (isFish.value && longest === size.z ? 1.4 : 1)
      model.scale.setScalar(baseScale)
      model.position.set(-center.x * baseScale, -box.min.y * baseScale, -center.z * baseScale)
      // 鱼不落地：整体抬离地面，留出悬浮空间，地面只留一层很淡的影子
      if (isFish.value) model.position.y += fitScale * 0.1
      basePos = model.position.clone()
      baseRot = model.rotation.clone()
      scene.add(model)
      loading.value = false
    },
    (e) => {
      if (e.total) loadPercent.value = Math.round((e.loaded / e.total) * 100)
    },
    (err) => {
      loading.value = false
      errorMsg.value = '模型加载失败：' + (err?.message || '未知错误')
    }
  )

  pendingMove = (e) => {
    const rect = el.getBoundingClientRect()
    mouseNX = ((e.clientX - rect.left) / rect.width) * 2 - 1
  }
  window.addEventListener('pointermove', pendingMove)

  const raycaster = new THREE.Raycaster()
  const mouse = new THREE.Vector2()
  pendingDown = (e) => {
    if (!model) return
    const rect = el.getBoundingClientRect()
    mouse.x = ((e.clientX - rect.left) / rect.width) * 2 - 1
    mouse.y = -((e.clientY - rect.top) / rect.height) * 2 + 1
    raycaster.setFromCamera(mouse, camera)
    if (raycaster.intersectObject(model, true).length) {
      if (petMode.value) doPetAction()
      else doAction('random')
    }
  }
  el.addEventListener('pointerdown', pendingDown)

  resizeObserver = new ResizeObserver(() => {
    if (!el || !renderer || !camera) return
    const cw = Math.max(1, el.clientWidth)
    const ch = Math.max(1, el.clientHeight)
    camera.aspect = cw / ch
    camera.updateProjectionMatrix()
    renderer.setSize(cw, ch)
  })
  resizeObserver.observe(el)

  clock = new THREE.Clock()
  animate()
}

/* ---------------- 每帧动画 ---------------- */
function animate() {
  rafId = requestAnimationFrame(animate)
  if (!renderer || !scene || !camera || !clock) return
  const dt = Math.min(clock.getDelta(), 0.05)
  const t = clock.elapsedTime
  updateHearts(dt)

  if (petMode.value) {
    petTimer += dt
    if (!current && petTimer > 1.8) {
      petTimer = 0
      doPetAction()
    }
  }

  if (model) {
    if (current) {
      const p = (performance.now() - actionStart) / current.d
      if (p >= 1) {
        resetModel()
        current = null
        petTimer = 0
      } else {
        current.f(p)
      }
    } else {
      const breath = isFish.value ? 0.055 : (petMode.value ? 0.05 : 0.026)
      const swim = isFish.value ? 2.0 : 1.5
      model.position.y = basePos.y + Math.sin(t * (petMode.value ? 2.2 : swim)) * breath
      // 金鱼用摆尾式的左右摇摆 + 轻微侧倾，替代站姿的呼吸晃动
      model.rotation.z = Math.sin(t * (isFish.value ? 1.6 : 0.8)) * (isFish.value ? 0.035 : (petMode.value ? 0.02 : 0.01))
      lookY += (mouseNX * 0.4 - lookY) * Math.min(1, dt * 3)
      model.rotation.y = baseRot.y + lookY + Math.sin(t * (isFish.value ? 1.6 : 0.6)) * (isFish.value ? 0.06 : 0.03)
    }
  }
  controls && controls.update()
  renderer.render(scene, camera)
}

function resetView() {
  if (!camera || !controls) return
  camera.position.set(0, 1.2, 5.2)
  controls.target.set(0, 0.9, 0)
  controls.autoRotate = !isFish.value
  controls.update()
}

/* ---------------- 交互（保留父组件接口） ---------------- */
function doTouch() {
  if (!props.canTouch) {
    showToast('今天摸得够多啦，明天再来吧 🥺')
    return
  }
  doAction('hop')
  emit('interact')
  showToast('摸摸 +1 🧡')
}

function doFeed() {
  if (!props.canFeed || feeding.value || !scene) return
  feeding.value = true
  doAction('nuzzle')
  emit('feed')
  showToast('干饭最积极了 🍖')
  clearTimeout(feedTimer)
  feedTimer = setTimeout(() => { feeding.value = false }, 1200)
}

/* ---------------- 资源清理 ---------------- */
function disposeObject(obj) {
  if (!obj) return
  obj.traverse((o) => {
    if (o.geometry && !disposables.has(o.geometry)) {
      o.geometry.dispose()
      disposables.add(o.geometry)
    }
    const mats = Array.isArray(o.material) ? o.material : (o.material ? [o.material] : [])
    for (const m of mats) {
      if (!disposables.has(m)) {
        m.dispose()
        disposables.add(m)
      }
    }
  })
}

onMounted(initThree)

onBeforeUnmount(() => {
  cancelAnimationFrame(rafId)
  clearTimeout(toastTimer)
  clearTimeout(feedTimer)
  if (pendingMove) window.removeEventListener('pointermove', pendingMove)
  if (pendingDown && stageEl) stageEl.removeEventListener('pointerdown', pendingDown)
  resizeObserver && resizeObserver.disconnect()
  controls && controls.dispose()
  for (const h of hearts) {
    if (scene) scene.remove(h.pts)
    h.pts.geometry.dispose()
    h.pts.material.dispose()
  }
  hearts.length = 0
  if (heartTex) heartTex.dispose()
  disposeObject(model)
  renderer && renderer.dispose()
  if (audioCtx) {
    audioCtx.close()
    audioCtx = null
  }
  renderer = null
  scene = null
  model = null
  heartTex = null
  stageEl = null
})
</script>

<style scoped>
.p3d-mask {
  position: fixed;
  inset: 0;
  z-index: 120;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: rgba(74, 59, 82, 0.46);
  backdrop-filter: blur(5px);
}
.p3d-card {
  position: relative;
  width: 100%;
  max-width: 600px;
  background: linear-gradient(180deg, #fffdfd 0%, #fff7fb 100%);
  border: 3px solid #ffd9e8;
  border-radius: 24px;
  box-shadow: 0 24px 70px rgba(120, 72, 108, 0.28), inset 0 1px 0 #fff;
  overflow: hidden;
}
.p3d-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 18px 10px;
  border-bottom: 1px dashed #f3d6e4;
}
.p3d-heading { display: flex; align-items: center; gap: 11px; }
.p3d-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 38px;
  height: 38px;
  border-radius: 12px;
  background: linear-gradient(135deg, #ff7fb0, #b98bff);
  color: #fff;
  font-size: 12px;
  font-weight: 900;
  letter-spacing: 0.5px;
  box-shadow: 0 6px 14px rgba(255, 127, 176, 0.35);
}
.p3d-title { margin: 0; font-size: 17px; font-weight: 900; color: #4a3548; }
.p3d-subtitle { margin: 2px 0 0; font-size: 12px; color: #b2869e; }
.p3d-close {
  width: 30px;
  height: 30px;
  border: none;
  border-radius: 50%;
  background: #fbeef5;
  color: #a87b95;
  font-size: 19px;
  line-height: 1;
  cursor: pointer;
  transition: background 0.18s ease, transform 0.18s ease;
}
.p3d-close:hover { background: #ffdcec; transform: rotate(90deg); }

.p3d-stats {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 10px;
  padding: 12px 18px 4px;
}
.p3d-stat {
  display: grid;
  grid-template-columns: 1fr auto;
  gap: 4px 6px;
  padding: 9px 10px;
  border: 1px solid #f6dfea;
  border-radius: 12px;
  background: rgba(255, 255, 255, 0.75);
}
.p3d-stat-label { font-size: 11px; color: #a37f94; font-weight: 700; }
.p3d-stat-value { font-size: 12px; font-weight: 900; color: #6b4a61; }
.p3d-bar {
  grid-column: 1 / -1;
  height: 5px;
  border-radius: 99px;
  background: #f6e8ef;
  overflow: hidden;
}
.p3d-bar b {
  display: block;
  height: 100%;
  border-radius: inherit;
  transition: width 0.4s ease;
}
.bar-love { background: linear-gradient(90deg, #ff8fb8, #ff5f9e); }
.bar-food { background: linear-gradient(90deg, #ffc57a, #ff9a4d); }
.bar-mood { background: linear-gradient(90deg, #b8a0ff, #8b6ff0); }

.p3d-stage-wrap { position: relative; margin: 8px 18px 12px; }
.p3d-stage {
  position: relative;
  height: 390px;
  border-radius: 18px;
  overflow: hidden;
  border: 2px solid #f4dbe8;
  background: linear-gradient(160deg, #fff5fa 0%, #f3e8ff 100%);
  box-shadow: inset 0 2px 16px rgba(255, 255, 255, 0.9), 0 8px 22px rgba(196, 140, 180, 0.16);
  touch-action: none;
}
.p3d-stage canvas { position: relative; z-index: 1; display: block; }
.p3d-loading {
  position: absolute;
  inset: 0;
  z-index: 5;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  background: linear-gradient(160deg, #fff, #f4f4f8);
  color: #a04a7a;
}
.p3d-loading p { margin: 0; font-size: 14px; font-weight: 900; }
.p3d-loading small { font-size: 11px; color: #b9a0b0; }
.p3d-error { color: #c0396b; font-size: 13px; font-weight: 700; padding: 0 20px; text-align: center; }
.p3d-spin { display: inline-block; font-size: 34px; animation: p3d-spin 1.2s linear infinite; }
@keyframes p3d-spin { to { transform: rotate(360deg); } }
.p3d-hint {
  position: absolute;
  z-index: 2;
  left: 12px;
  top: 10px;
  padding: 5px 10px;
  border-radius: 99px;
  background: rgba(255, 255, 255, 0.78);
  color: #a87b95;
  font-size: 11px;
  font-weight: 700;
  pointer-events: none;
}
.p3d-reset {
  position: absolute;
  z-index: 2;
  right: 12px;
  top: 10px;
  padding: 5px 11px;
  border: 1px solid #f0cfe0;
  border-radius: 99px;
  background: rgba(255, 255, 255, 0.86);
  color: #a06a8c;
  font-size: 11px;
  font-weight: 800;
  cursor: pointer;
  transition: background 0.18s ease, transform 0.18s ease;
}
.p3d-reset:hover { background: #fff; transform: translateY(-1px); }
.p3d-deco {
  position: absolute;
  z-index: 2;
  color: #ff9ec4;
  font-style: normal;
  pointer-events: none;
  animation: p3d-float 3.2s ease-in-out infinite;
}
.deco-a { left: 9%; top: 26%; font-size: 17px; }
.deco-b { right: 11%; top: 40%; font-size: 14px; animation-delay: 0.8s; }
.deco-c { right: 18%; bottom: 18%; font-size: 12px; animation-delay: 1.6s; }
@keyframes p3d-float {
  0%, 100% { transform: translateY(0) rotate(0deg); opacity: 0.5; }
  50% { transform: translateY(-8px) rotate(25deg); opacity: 1; }
}

.p3d-actions {
  display: flex;
  gap: 10px;
  padding: 0 18px 12px;
}
.p3d-dock {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 8px;
  padding: 0 18px 16px;
}
.p3d-btn {
  flex: 1;
  min-width: 0;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 5px;
  border: 2px solid #ffd9e8;
  background: #fff;
  color: #7b536d;
  font-family: inherit;
  font-size: 12.5px;
  font-weight: 900;
  padding: 10px 4px;
  border-radius: 13px;
  cursor: pointer;
  box-shadow: 0 5px 14px rgba(214, 150, 190, 0.14);
  transition: transform 0.16s ease, box-shadow 0.16s ease, background 0.16s ease;
}
.p3d-btn span { font-size: 15px; }
.p3d-btn:hover:not(:disabled) { transform: translateY(-2px); box-shadow: 0 9px 20px rgba(214, 150, 190, 0.26); }
.p3d-btn:active:not(:disabled) { transform: translateY(1px) scale(0.98); }
.p3d-btn:disabled { opacity: 0.5; cursor: default; box-shadow: none; }
.p3d-btn.touch { border-color: #ffc0da; background: linear-gradient(135deg, #fff2f8, #ffe3f0); }
.p3d-btn.feed { border-color: #ffd7b0; background: linear-gradient(135deg, #fff8ee, #ffeccf); color: #956238; }
.p3d-btn.jump { border-color: #d8ccff; background: linear-gradient(135deg, #f8f5ff, #ece6ff); color: #6f5aa8; }
.p3d-btn.pet { border-color: #ffc0da; background: linear-gradient(135deg, #fff2f8, #ffe3f0); }
.p3d-btn.pet.on { background: linear-gradient(135deg, #ff9ec9, #f0a6cd); color: #fff; border-color: #ff9ec9; }
.p3d-btn.sound { border-color: #d8ccff; background: linear-gradient(135deg, #f8f5ff, #ece6ff); color: #6f5aa8; }

.p3d-toast {
  margin: 0 18px 16px;
  padding: 9px 12px;
  text-align: center;
  font-size: 12.5px;
  font-weight: 800;
  color: #a84479;
  border-radius: 12px;
  background: #fff0f7;
  border: 1px solid #ffd9e8;
}
.p3d-toast-enter-active, .p3d-toast-leave-active { transition: opacity 0.22s ease, transform 0.22s ease; }
.p3d-toast-enter-from, .p3d-toast-leave-to { opacity: 0; transform: translateY(8px); }

@media (max-width: 640px) {
  .p3d-mask { padding: 12px; }
  .p3d-stage { height: 310px; }
  .p3d-stats { gap: 6px; padding: 10px 12px 4px; }
  .p3d-stat { padding: 7px; }
  .p3d-actions { gap: 6px; padding: 0 12px 12px; }
  .p3d-dock { grid-template-columns: repeat(4, 1fr); gap: 6px; padding: 0 12px 12px; }
  .p3d-btn { font-size: 11.5px; }
}
</style>
