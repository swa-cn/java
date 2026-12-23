<template>
  <div class="ap">
    <div class="ap-row">
      <div class="ap-preview">
        <UserAvatar :user="state.currentUser" :name="name" />
      </div>
      <div class="ap-side">
        <p class="ap-hint">挑一个现成的，或上传自己的图片～</p>
        <label class="ap-upload" :class="{ busy }">
          <input
            ref="fileInput"
            type="file"
            accept="image/png,image/jpeg,image/gif,image/webp"
            :disabled="busy"
            @change="onPickFile"
          />
          <span>{{ busy ? '上传中…' : '📷 上传自定义' }}</span>
        </label>
        <button v-if="current" type="button" class="ap-clear" @click="apply('')">恢复默认</button>
      </div>
    </div>

    <div class="ap-presets">
      <button
        v-for="p in AVATAR_PRESETS"
        :key="p.id"
        type="button"
        class="ap-preset"
        :class="{ active: current === 'preset:' + p.id }"
        :style="{ background: p.bg }"
        :title="p.label"
        :aria-label="p.label"
        @click="apply('preset:' + p.id)"
      >{{ p.emoji }}</button>
    </div>

    <p v-if="error" class="ap-err">{{ error }}</p>
  </div>
</template>

<script setup>
// 头像选择器：设置面板内嵌、点击头像弹窗复用同一份。
// 选中即写全局登录态并防抖落库（useAuth.updateProfile），两处自然同步。
import { ref, computed } from 'vue'
import { useAuth } from '../composables/useAuth'
import { AVATAR_PRESETS, setAvatarCache } from '../composables/avatar'
import { uploadAvatar } from '../api/auth'
import UserAvatar from './UserAvatar.vue'

const props = defineProps({
  name: { type: String, default: '' }
})
const emit = defineEmits(['change'])

const { state, updateProfile } = useAuth()
const current = computed(() => state.currentUser?.avatar || '')
const busy = ref(false)
const error = ref('')
const fileInput = ref(null)

function apply(value) {
  error.value = ''
  const username = state.currentUser?.username
  if (!username) return
  if (current.value === value) return
  updateProfile({ avatar: value })
  setAvatarCache(username, value)
  emit('change', value)
}

/** 等比裁成 256×256 正方形 PNG：加载快，mock 模式下也不会撑爆 localStorage */
async function shrinkImage(file) {
  const img = await new Promise((resolve, reject) => {
    const reader = new FileReader()
    reader.onload = () => {
      const im = new Image()
      im.onload = () => resolve(im)
      im.onerror = () => reject(new Error('这张图片打不开，换一张试试'))
      im.src = String(reader.result || '')
    }
    reader.onerror = () => reject(new Error('图片读取失败'))
    reader.readAsDataURL(file)
  })
  const size = 256
  const canvas = document.createElement('canvas')
  canvas.width = size
  canvas.height = size
  const ctx = canvas.getContext('2d')
  const scale = Math.max(size / img.width, size / img.height)
  const w = img.width * scale
  const h = img.height * scale
  ctx.drawImage(img, (size - w) / 2, (size - h) / 2, w, h)
  const blob = await new Promise((resolve) => canvas.toBlob(resolve, 'image/png'))
  if (!blob) throw new Error('图片处理失败')
  return new File([blob], 'avatar.png', { type: 'image/png' })
}

async function onPickFile(e) {
  const file = e.target.files?.[0]
  e.target.value = '' // 允许连续选同一张图
  if (!file) return
  if (!/^image\/(png|jpeg|gif|webp)$/.test(file.type || '')) {
    error.value = '仅支持 PNG / JPG / GIF / WebP 图片'
    return
  }
  if (file.size > 8 * 1024 * 1024) {
    error.value = '图片不能超过 8MB'
    return
  }
  busy.value = true
  error.value = ''
  try {
    const small = await shrinkImage(file)
    const res = await uploadAvatar(small)
    if (res && res.ok && res.url) apply(res.url)
    else error.value = '上传失败，请稍后重试'
  } catch (err) {
    error.value = (err && err.message) || '上传失败，请稍后重试'
  } finally {
    busy.value = false
  }
}
</script>

<style scoped>
.ap { width: 100%; }
.ap-row { display: flex; align-items: center; gap: 14px; }
.ap-preview {
  width: 72px;
  height: 72px;
  flex: none;
  border-radius: 50%;
  border: 3px solid var(--edge);
  box-shadow: 0 10px 22px -12px rgba(124, 78, 140, 0.7);
  overflow: hidden;
}
.ap-preview :deep(.ua) { width: 100%; height: 100%; font-size: 30px; font-weight: 800; color: #fff; }
.ap-side { flex: 1; min-width: 0; }
.ap-hint { margin: 0 0 8px; font-size: 11.5px; color: var(--ink-soft); line-height: 1.5; }
.ap-upload {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 7px 14px;
  border: 2px solid var(--pink);
  border-radius: 999px;
  background: var(--soft);
  color: var(--pink-deep);
  font-size: 12px;
  font-weight: 800;
  cursor: pointer;
  transition: background 0.18s ease, transform 0.14s ease;
}
.ap-upload:hover { background: var(--soft-2); transform: translateY(-1px); }
.ap-upload.busy { opacity: 0.6; cursor: wait; }
.ap-upload input { display: none; }
.ap-clear {
  display: inline-block;
  margin-left: 8px;
  padding: 7px 10px;
  border: 0;
  background: transparent;
  color: var(--ink-dim);
  font-family: inherit;
  font-size: 11.5px;
  font-weight: 700;
  cursor: pointer;
}
.ap-clear:hover { color: var(--bad); }

/* 预设头像单行横向滚动：滚动条只留在这一行下方，不再撑出整个设置面板的底部滚动条 */
.ap-presets {
  display: flex;
  gap: 7px;
  margin-top: 12px;
  padding: 6px 2px 8px;
  overflow-x: auto;
  overflow-y: hidden;
  scrollbar-width: thin;
  scrollbar-color: var(--pink) var(--soft-2);
  -webkit-overflow-scrolling: touch;
}
/* 细粉色滚动条，紧贴头像行下方 */
.ap-presets::-webkit-scrollbar { height: 8px; }
.ap-presets::-webkit-scrollbar-track {
  background: var(--soft-2);
  border-radius: 999px;
}
.ap-presets::-webkit-scrollbar-thumb {
  background: var(--pink);
  border-radius: 999px;
}
.ap-presets::-webkit-scrollbar-thumb:hover { background: var(--pink-deep); }
.ap-preset {
  flex: 0 0 44px;
  width: 44px;
  height: 44px;
  display: grid;
  place-items: center;
  border: 2px solid transparent;
  border-radius: 50%;
  font-size: 20px;
  line-height: 1;
  cursor: pointer;
  transition: transform 0.16s cubic-bezier(0.34, 1.56, 0.64, 1), box-shadow 0.16s ease;
}
.ap-preset:hover { transform: translateY(-3px) scale(1.08); }
.ap-preset.active {
  border-color: var(--pink-deep);
  box-shadow: 0 0 0 3px rgba(255, 126, 179, 0.28);
  transform: translateY(-2px);
}
.ap-err {
  margin: 10px 0 0;
  padding: 7px 10px;
  border-radius: 10px;
  background: rgba(232, 93, 117, 0.1);
  color: #c0392b;
  font-size: 11.5px;
  font-weight: 700;
}

/* 窄屏同样保持单行横向滚动，不再折成两行 */
@media (max-width: 420px) {
  .ap-preset { flex-basis: 40px; width: 40px; height: 40px; font-size: 18px; }
}
</style>
