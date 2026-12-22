<template>
  <div ref="scrollRef" class="scroll-container" @wheel.prevent="handleScroll">
    <slot />
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

const tagAndTagSpacing = 4
const scrollRef = ref<HTMLElement>()

function handleScroll(e: WheelEvent) {
  const el = scrollRef.value!
  const eventDelta = e.deltaY || e.deltaX
  el.scrollLeft = el.scrollLeft + eventDelta
}

function moveToTarget(currentTag: any) {
  const el = scrollRef.value!
  const containerWidth = el.offsetWidth
  const tagList = el.querySelectorAll('.tags-view-item')

  let firstTag: Element | undefined
  let lastTag: Element | undefined
  if (tagList.length > 0) {
    firstTag = tagList[0]
    lastTag = tagList[tagList.length - 1]
  }

  const currentEl = (currentTag as any).$el || currentTag
  if (firstTag === currentEl) {
    el.scrollLeft = 0
  } else if (lastTag === currentEl) {
    el.scrollLeft = el.scrollWidth - containerWidth
  } else {
    const idx = Array.from(tagList).indexOf(currentEl)
    const prevTag = tagList[idx - 1] as HTMLElement
    const nextTag = tagList[idx + 1] as HTMLElement
    if (nextTag) {
      const afterNext = nextTag.offsetLeft + nextTag.offsetWidth + tagAndTagSpacing
      if (afterNext > el.scrollLeft + containerWidth) {
        el.scrollLeft = afterNext - containerWidth
      }
    }
    if (prevTag) {
      const beforePrev = prevTag.offsetLeft - tagAndTagSpacing
      if (beforePrev < el.scrollLeft) {
        el.scrollLeft = beforePrev
      }
    }
  }
}

defineExpose({ moveToTarget })
</script>

<style lang="scss" scoped>
.scroll-container {
  white-space: nowrap;
  position: relative;
  overflow-x: auto;
  overflow-y: hidden;
  width: 100%;
  height: 49px;
}
.scroll-container::-webkit-scrollbar {
  display: none;
}
</style>
