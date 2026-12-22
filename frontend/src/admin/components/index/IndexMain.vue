<template>
  <div style="height: 100%">
    <el-main class="index-main" :class="{ 'is-collapse': isCollapse }" :style="mainPadding">
      <index-header class="index-header" />

      <index-aside :is-collapse="isCollapse" @oncollapsechange="collapseChange" />

      <bread-crumbs class="bread-crumbs" />

      <tags-view />

      <router-view class="router-view" />
    </el-main>
  </div>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'
import IndexAside from '@admin/components/index/IndexAsideStatic.vue'
import IndexHeader from '@admin/components/index/IndexHeader.vue'
import TagsView from '@admin/components/index/TagsView/index.vue'
import BreadCrumbs from '@admin/components/common/BreadCrumbs.vue'

const isCollapse = ref(false)

const mainPadding = computed(() => ({
  minHeight: '100%',
  padding: isCollapse.value ? '0 0 0 64px' : '0 0 0 216px',
  margin: '0',
  position: 'relative',
  background: '#fff',
  display: 'block'
}))

function collapseChange(collapse: boolean) {
  isCollapse.value = collapse
}
</script>

<style lang="scss" scoped>
.index-main {
  padding: 0;
  display: block;
}

.index-header {
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  padding: 0 22px;
  background: #fff;
  border-bottom: 1px solid #e5e5e5;
  position: relative;
  z-index: 1;
}

.bread-crumbs {
  position: absolute;
  top: 0;
  left: 240px;
  height: 60px;
  display: flex;
  align-items: center;
  font-size: 13px;
  z-index: 9;
  pointer-events: none;

  a {
    pointer-events: auto;
  }
}

.is-collapse .bread-crumbs {
  left: 88px;
}

a {
  text-decoration: none;
  color: #5d5d5d;
}
</style>
