<template>
  <img
    v-if="showImage"
    class="app-image"
    :src="resolved"
    :alt="alt"
    loading="lazy"
    @error="failed = true"
  />
  <div v-else class="fe-img-fallback">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4">
      <rect x="3" y="4" width="18" height="16" rx="0" />
      <circle cx="8.5" cy="9.5" r="1.6" />
      <path d="M21 16l-5.2-5.2L6 20" />
    </svg>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import config from '@front/config'

const props = withDefaults(
  defineProps<{
    src?: string
    alt?: string
    /** 传入 true 时不再拼接 baseUrl */
    raw?: boolean
  }>(),
  { src: '', alt: '', raw: false }
)

const failed = ref(false)

const resolved = computed(() => {
  const v = (props.src || '').split(',')[0]
  if (!v) return ''
  if (props.raw) return v
  if (/^(https?:)?\/\//.test(v) || v.startsWith('/') || v.startsWith('data:')) return v
  return config.baseUrl + v.replace(/^\/+/, '')
})

const showImage = computed(() => !!resolved.value && !failed.value)

watch(
  () => props.src,
  () => {
    failed.value = false
  }
)
</script>

<style scoped>
.app-image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}
</style>
