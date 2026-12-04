<template>
  <!-- 点击头像时弹出的更换头像面板；与「设置」里的选择器共用同一组件 -->
  <transition name="apd">
    <div v-if="visible" class="apd-mask" @click.self="$emit('close')">
      <div class="apd-card" role="dialog" aria-label="更换头像">
        <header class="apd-head">
          <div class="apd-emoji">🐾</div>
          <h3 class="apd-title">换个头像吧</h3>
          <button type="button" class="apd-close" aria-label="关闭" @click="$emit('close')">×</button>
        </header>

        <div class="apd-body">
          <AvatarPicker :name="name" @change="onChange" />
          <p v-if="saved" class="apd-saved">已保存 ✨</p>
        </div>

        <div class="apd-foot">
          <button type="button" class="apd-done" @click="$emit('close')">完成</button>
        </div>
      </div>
    </div>
  </transition>
</template>

<script setup>
import { ref, watch } from 'vue'
import AvatarPicker from './AvatarPicker.vue'

const props = defineProps({
  visible: { type: Boolean, default: false },
  name: { type: String, default: '' }
})
defineEmits(['close'])

const saved = ref(false)
let timer = null
function onChange() {
  saved.value = true
  clearTimeout(timer)
  timer = setTimeout(() => (saved.value = false), 1600)
}
watch(() => props.visible, (v) => {
  if (!v) { saved.value = false; clearTimeout(timer) }
})
</script>

<style scoped>
.apd-mask {
  position: fixed;
  inset: 0;
  z-index: 120;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: rgba(74, 59, 82, 0.42);
  backdrop-filter: blur(3px);
}
.apd-card {
  width: 100%;
  max-width: 380px;
  background: var(--card);
  border: 3px solid var(--edge);
  border-radius: 22px;
  box-shadow: var(--shadow);
  overflow: hidden;
}
.apd-head {
  position: relative;
  padding: 20px 18px 10px;
  text-align: center;
}
.apd-emoji { font-size: 36px; line-height: 1; }
.apd-title { margin: 6px 0 0; font-size: 17px; font-weight: 800; color: var(--ink); }
.apd-close {
  position: absolute;
  top: 10px;
  right: 12px;
  width: 28px;
  height: 28px;
  border: 0;
  border-radius: 50%;
  background: transparent;
  color: var(--ink-dim);
  font-size: 20px;
  line-height: 1;
  cursor: pointer;
}
.apd-close:hover { background: var(--soft); color: var(--bad); }
.apd-body { padding: 8px 18px 4px; }
.apd-saved {
  margin: 10px 0 0;
  text-align: center;
  font-size: 12px;
  font-weight: 800;
  color: #1e8e5a;
}
.apd-foot { padding: 12px 18px 18px; }
.apd-done {
  width: 100%;
  border: 0;
  border-radius: 999px;
  padding: 11px 0;
  background: linear-gradient(135deg, var(--pink) 0%, var(--pink-deep) 100%);
  color: var(--on-accent);
  font-family: inherit;
  font-size: 14px;
  font-weight: 800;
  cursor: pointer;
  transition: transform 0.15s ease, filter 0.18s ease;
}
.apd-done:hover { transform: translateY(-1px); filter: brightness(1.05); }

.apd-enter-active, .apd-leave-active { transition: opacity 0.2s ease; }
.apd-enter-from, .apd-leave-to { opacity: 0; }
</style>
