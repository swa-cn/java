// =====================================================================
// avatar.js —— 头像的统一数据源
//
// 头像值（app_user.avatar）只有三种形态：
//   1) "preset:cat"              内置预设头像（emoji + 渐变底色）
//   2) "/uploads/avatars/x.png"  用户自行上传的图片
//   3) 空 / null                 未设置，回退为昵称首字母 + 稳定色
//
// 另外兼容 mock 模式下的 data:image/... base64（不落后端，只存本地）。
//
// avatarCache 用于「看别人的头像」：帖子作者、评论者、好友列表拿不到完整
// user 对象，只有一个 username，这里按批次合并请求 /auth/avatars 并缓存。
// =====================================================================
import { reactive } from 'vue'
import { fetchAvatars, apiConfig } from '../api/auth'

/** 可直接选用的内置头像：粉色卡通风，emoji + 渐变底 */
export const AVATAR_PRESETS = [
  { id: 'cat',   label: '奶猫', emoji: '🐱', bg: 'linear-gradient(135deg,#ffb6d2,#ff7eb3)' },
  { id: 'dog',   label: '修勾', emoji: '🐶', bg: 'linear-gradient(135deg,#ffd8b0,#ff9e7d)' },
  { id: 'bunny', label: '兔兔', emoji: '🐰', bg: 'linear-gradient(135deg,#e3c8ff,#a98bff)' },
  { id: 'bear',  label: '小熊', emoji: '🧸', bg: 'linear-gradient(135deg,#ffe1a8,#ffb45e)' },
  { id: 'panda', label: '熊猫', emoji: '🐼', bg: 'linear-gradient(135deg,#b8f0d8,#6fd3ae)' },
  { id: 'fox',   label: '小狐', emoji: '🦊', bg: 'linear-gradient(135deg,#ffcf9e,#ff8f6b)' },
  { id: 'chick', label: '鸡崽', emoji: '🐥', bg: 'linear-gradient(135deg,#fff0a8,#ffd35e)' },
  { id: 'star',  label: '星崽', emoji: '⭐', bg: 'linear-gradient(135deg,#d7c6ff,#8b7bff)' }
]

const PRESET_MAP = Object.fromEntries(AVATAR_PRESETS.map((p) => [p.id, p]))

/** 未设置头像时的稳定底色：与好友/评论模块原来的配色保持一致 */
const TINTS = [
  'linear-gradient(135deg, #ff9ec4 0%, #ffd6e8 100%)',
  'linear-gradient(135deg, #ffc38a 0%, #ffe3c2 100%)',
  'linear-gradient(135deg, #a5d8ff 0%, #d6ecff 100%)',
  'linear-gradient(135deg, #b8e8c8 0%, #dcf7e5 100%)',
  'linear-gradient(135deg, #c9b6f5 0%, #e5dcfc 100%)'
]
export function tintFor(key) {
  const s = String(key || '')
  let h = 0
  for (let i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) % 997
  return TINTS[h % TINTS.length]
}

/**
 * 把一个 avatar 值解析成渲染所需的形态。
 * @param {string} value  头像值
 * @param {string} name   显示名（首字母回退用）
 * @param {string} key    稳定标识（username，决定回退底色）
 */
export function resolveAvatar(value, name = '', key = '') {
  const v = String(value || '').trim()
  if (v.startsWith('/uploads/') || v.startsWith('data:image/')) {
    return { type: 'image', src: v, bg: 'var(--soft-2)', label: String(name || '头像') }
  }
  if (v.startsWith('preset:')) {
    const p = PRESET_MAP[v.slice(7)]
    if (p) return { type: 'preset', emoji: p.emoji, bg: p.bg, label: p.label }
  }
  return {
    type: 'letter',
    letter: String(name || key || '萌').charAt(0).toUpperCase(),
    bg: tintFor(key || name),
    label: String(name || '头像')
  }
}

/* ---------------- 他人头像缓存与批量拉取 ---------------- */

/** username -> avatar 值（null 表示该用户没设置）；响应式，组件会自动更新 */
export const avatarCache = reactive({})
const loaded = new Set()
let pending = new Set()
let flushTimer = null

/** 请求合并：同一帧里所有头像请求合成一次 /auth/avatars */
export function ensureAvatars(names) {
  if (apiConfig.USE_MOCK) return
  const todo = [...new Set(names)]
    .map((n) => String(n || '').trim())
    .filter((n) => n && !loaded.has(n))
  if (!todo.length) return
  todo.forEach((n) => pending.add(n))
  clearTimeout(flushTimer)
  flushTimer = setTimeout(flush, 30)
}

async function flush() {
  const batch = [...pending].slice(0, 100)
  pending.clear()
  if (!batch.length) return
  try {
    const res = await fetchAvatars(batch)
    const map = (res && res.avatars) || {}
    for (const n of batch) {
      loaded.add(n)
      avatarCache[n] = map[n] ?? null
    }
  } catch (e) {
    // 失败也标记已查，避免每次渲染重复打接口；下次刷新页面会重试
    for (const n of batch) loaded.add(n)
  }
}

/** 本人改了头像后立刻同步缓存，保证全站显示即时生效 */
export function setAvatarCache(username, value) {
  if (!username) return
  loaded.add(username)
  avatarCache[username] = value || null
}
