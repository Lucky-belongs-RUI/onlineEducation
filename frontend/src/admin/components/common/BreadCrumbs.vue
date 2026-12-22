<template>
  <div class="breadcrumb-preview">
    <el-breadcrumb :style="{ lineHeight: '1', fontSize: 'inherit' }" separator="/">
      <transition-group name="breadcrumb" tag="div" class="box">
        <el-breadcrumb-item v-for="(item, index) in levelList" :key="item.path">
          <span
            v-if="item.redirect === 'noRedirect' || index === levelList.length - 1"
            class="no-redirect"
          >{{ item.name }}</span>
          <a v-else @click.prevent="handleLink(item)">
            <span class="icon iconfont icon-shouye-zhihui" style="display: none"></span>首页
          </a>
        </el-breadcrumb-item>
      </transition-group>
    </el-breadcrumb>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'

interface Crumb {
  path: string
  name?: string
  redirect?: string
  meta?: any
}

const route = useRoute()
const router = useRouter()
const levelList = ref<Crumb[]>([])

function getBreadcrumb() {
  const matched = route.matched.filter((item) => item.meta)
  const list: Crumb[] = [{ path: '/index', name: '首页' }].concat(
    matched.map((m) => ({ path: m.path, name: m.name as string, redirect: m.redirect, meta: m.meta }))
  )
  levelList.value = list.filter((item) => item.meta || item.path === '/index')
}

function handleLink(item: Crumb) {
  if (item.redirect) {
    router.push(item.redirect)
    return
  }
  router.push(item.path || '/')
}

onMounted(getBreadcrumb)
watch(() => route.fullPath, getBreadcrumb)
</script>

<style lang="scss" scoped>
.el-breadcrumb {
  font-size: 13px;
  :deep(.el-breadcrumb__separator) {
    margin: 0 8px;
    color: #d4d4d4;
    font-weight: 400;
  }
  :deep(.el-breadcrumb__inner a) {
    color: #8c8c8c;
    display: inline-block;
    font-weight: 400;
    &:hover {
      color: #0d0d0d;
    }
  }
  :deep(.el-breadcrumb__inner) {
    color: #0d0d0d;
    display: inline-block;
    font-weight: 500;
  }
}
</style>
