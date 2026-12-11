<template>
  <span class="ua" :class="{ 'ua-fill': fill }" :style="rootStyle">
    <img v-if="info.type === 'image'" class="ua-img" :src="info.src" :alt="info.label" />
    <template v-else-if="info.type === 'preset'">{{ info.emoji }}</template>
    <template v-else>{{ info.letter }}</template>
  </span>
</template>

<script setup>
// 全站统一头像：自定义图片 / 内置预设 / 首字母回退 三种形态。
// 外部样式类会透传到根 span（尺寸、圆角、边框、字号都由调用方决定）。
import { computed, onMounted, watch } from 'vue'
import { resolveAvatar, avatarCache, ensureAvatars } from '../composables/avatar'

const props = defineProps({
  /** 完整用户对象（可含 avatar）；不传时按 username 去缓存里取 */
  user: { type: Object, default: null },
  username: { type: String, default: '' },
  name: { type: String, default: '' },
  /** 撑满父容器（用于按钮 / 固定尺寸容器内部） */
  fill: { type: Boolean, default: false }
})

const key = computed(() => props.username || props.user?.username || props.user?.key || '')
const displayName = computed(
  () => props.name || props.user?.name || props.user?.nickname || props.user?.authorName || key.value
)

const hasDirect = computed(
  () => !!(props.user && 'avatar' in props.user && props.user.avatar != null)
)
const value = computed(() => {
  if (hasDirect.value) return props.user.avatar
  const k = key.value
  if (k && k in avatarCache) return avatarCache[k]
  return ''
})

const info = computed(() => resolveAvatar(value.value, displayName.value, key.value))
const rootStyle = computed(() => ({ background: info.value.bg }))

function ensure() {
  const k = key.value
  if (k && !hasDirect.value) ensureAvatars([k])
}
onMounted(ensure)
watch(key, ensure)
</script>

<style scoped>
.ua {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  line-height: 1;
  user-select: none;
}
/* fill 模式要继承外层容器的圆角，否则方形背景会从圆形边框里溢出来，
   在底部露出一道白色弧形边（个人名片 / 登录面板的头像都踩过这个坑） */
.ua-fill { width: 100%; height: 100%; border-radius: inherit; }
.ua-img { display: block; width: 100%; height: 100%; object-fit: cover; }
</style>
