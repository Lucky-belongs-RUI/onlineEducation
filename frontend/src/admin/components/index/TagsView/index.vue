<template>
  <div id="tags-view-container" class="tags-view-container">
    <scroll-pane ref="scrollPane" class="tags-view-wrapper">
      <div class="tags-view-box">
        <div
          v-for="tag in visitedViews"
          :key="tag.path"
          :class="isActive(tag) ? 'tags-view-item active' : 'tags-view-item'"
          @click="goToTag(tag)"
          @contextmenu.prevent="openMenu(tag, $event)"
        >
          <span class="text">{{ tag.name }}</span>
          <el-icon v-if="!tag.meta?.affix" class="close-icon" @click.stop="closeSelectedTag(tag)">
            <Close />
          </el-icon>
        </div>
      </div>
    </scroll-pane>
    <ul v-show="visible" :style="{ left: left + 'px', top: top + 'px' }" class="contextmenu">
      <li v-if="!(selectedTag.meta && selectedTag.meta.affix)" @click="closeSelectedTag(selectedTag)">关闭当前</li>
      <li @click="closeAllTags(selectedTag)">关闭全部</li>
    </ul>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Close } from '@element-plus/icons-vue'
import ScrollPane from './ScrollPane.vue'
import { useTagsViewStore, type TagView } from '@admin/store/tagsView'

const route = useRoute()
const router = useRouter()
const store = useTagsViewStore()
const scrollPane = ref()

const visible = ref(false)
const top = ref(0)
const left = ref(0)
const selectedTag = ref<TagView>({} as TagView)

const visitedViews = computed(() => store.visitedViews)

function isActive(view: TagView) {
  return view.path === route.path
}

function goToTag(view: TagView) {
  router.push({ path: view.path, query: (view as any).query, fullPath: (view as any).fullPath })
}

function addTags() {
  if (route.name) store.addView(route)
}

function moveToCurrentTag() {
  nextTick(() => {
    const els = document.querySelectorAll('.tags-view-item')
    const tags = store.visitedViews
    for (let i = 0; i < tags.length; i++) {
      if (tags[i].path === route.path) {
        scrollPane.value?.moveToTarget(els[i])
        break
      }
    }
  })
}

function closeSelectedTag(view: TagView) {
  const { visitedViews: list } = store.delView(view)
  visible.value = false
  if (isActive(view)) {
    toLastView(list)
  }
}

function closeAllTags(view: TagView) {
  store.delAllViews()
  visible.value = false
  toLastView(store.visitedViews)
}

function toLastView(views: TagView[]) {
  const latest = views.slice(-1)[0]
  if (latest) {
    router.push(latest.path)
  } else {
    router.push('/')
  }
}

function openMenu(tag: TagView, e: MouseEvent) {
  const menuMinWidth = 105
  const container = document.getElementById('tags-view-container')!
  const offsetLeft = container.getBoundingClientRect().left
  const offsetWidth = container.offsetWidth
  const maxLeft = offsetWidth - menuMinWidth
  const posLeft = e.clientX - offsetLeft + 15
  left.value = posLeft > maxLeft ? maxLeft : posLeft
  top.value = e.clientY
  visible.value = true
  selectedTag.value = tag
}

function closeMenu() {
  visible.value = false
}

watch(() => route.fullPath, () => {
  addTags()
  moveToCurrentTag()
})
watch(visible, (val) => {
  if (val) document.body.addEventListener('click', closeMenu)
  else document.body.removeEventListener('click', closeMenu)
})

onMounted(() => {
  addTags()
  moveToCurrentTag()
})
</script>

<style lang="scss" scoped>
.tags-view-container {
  height: 42px;
  width: 100%;
  padding: 0 22px;
  box-sizing: border-box;
  background: #fff;
  border-bottom: 1px solid #e5e5e5;
  overflow: hidden;

  .contextmenu {
    margin: 0;
    background: #fff;
    z-index: 3000;
    position: absolute;
    list-style-type: none;
    padding: 4px 0;
    border: 1px solid #e5e5e5;
    border-radius: 0;
    font-size: 12px;
    font-weight: 400;
    color: #1a1a1a;
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08);

    li {
      margin: 0;
      padding: 7px 16px;
      cursor: pointer;

      &:hover {
        background: #f7f7f8;
        color: #0d0d0d;
      }
    }
  }
}

.tags-view-wrapper {
  height: 42px;
  display: flex;
  align-items: center;
}

.tags-view-box {
  display: flex;
  align-items: center;
  gap: 6px;
  height: 42px;
  white-space: nowrap;
}

.tags-view-item {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 26px;
  padding: 0 10px;
  font-size: 12px;
  line-height: 1;
  color: #5d5d5d;
  background: #fff;
  border: 1px solid #e5e5e5;
  cursor: pointer;
  transition: all 0.16s ease;

  .close-icon {
    font-size: 11px;
    color: #a3a3a3;

    &:hover {
      color: #0d0d0d;
    }
  }

  &:hover {
    color: #0d0d0d;
    border-color: #0d0d0d;
  }

  &.active {
    color: #fff;
    background: #0d0d0d;
    border-color: #0d0d0d;

    .close-icon,
    .close-icon:hover {
      color: rgba(255, 255, 255, 0.72);
    }
  }
}
</style>
