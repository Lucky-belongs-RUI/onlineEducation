<template>
  <div class="fe-container fe-page">
    <div class="detail-head">
      <h1 class="detail-title">{{ detail.title }}</h1>
      <div class="detail-meta">
        <span v-if="detail.name">{{ detail.name }}</span>
        <span v-if="detail.addtime">{{ detail.addtime }}</span>
        <span>点击 {{ detail.clicknum || 0 }}</span>
        <span>点赞 {{ detail.thumbsupnum || 0 }}</span>
        <span>收藏 {{ detail.storeupnum || 0 }}</span>
      </div>
    </div>

    <div class="detail-layout">
      <article class="fe-panel article-panel">
        <div class="article-body fe-prose" v-html="detail.content" />

        <div class="article-actions">
          <el-button size="small" @click="zanClick">{{ zanType ? '取消赞' : '点赞' }}</el-button>
          <el-button size="small" @click="collectClick">{{ collectType ? '取消收藏' : '收藏' }}</el-button>
        </div>

        <div class="article-nav">
          <span class="nav-link" @click="prevClick">上一篇</span>
          <span class="nav-link" @click="nextClick">下一篇</span>
        </div>

        <div class="article-back">
          <el-button @click="backClick">返回列表</el-button>
        </div>
      </article>

      <aside class="fe-panel hot-panel">
        <div class="fe-panel-head">
          <span class="fe-panel-title">热门文章</span>
        </div>
        <div class="hot-body">
          <div v-for="item in hotList" :key="item.id" class="hot-item" @click="toDetail(item.id)">
            <div class="hot-thumb">
              <AppImage :src="item.picture" :alt="item.title" />
            </div>
            <div class="hot-main">
              <div class="hot-title">{{ item.title }}</div>
              <div class="hot-date">{{ item.addtime }}</div>
            </div>
          </div>
          <div v-if="!hotList.length" class="hot-empty">暂无文章</div>
        </div>
      </aside>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const id = ref(route.query.id)
const detail = ref<any>({})
const zanType = ref(false)
let zanForm: any = {}
const collectType = ref(false)
let collectForm: any = {}
const hotList = ref<any[]>([])
const allList = ref<any[]>([])
const currentIndex = ref(0)

function backClick() {
  history.back()
}

function getNewsList() {
  http.get('news/list', { params: { page: 1, limit: 100, sort: 'addtime', order: 'desc' } }).then((res: any) => {
    if (res.data.code === 0) {
      allList.value = res.data.data.list
      const idx = allList.value.findIndex((x) => x.id == id.value)
      if (idx !== -1) currentIndex.value = idx
    }
  })
}

function prevClick() {
  if (currentIndex.value === 0) return ElMessage.error('已经是第一篇了')
  currentIndex.value--
  router.push({ path: '/index/newsDetail', query: { id: allList.value[currentIndex.value].id } })
}

function nextClick() {
  if (currentIndex.value === allList.value.length - 1) return ElMessage.error('已经是最后一篇了')
  currentIndex.value++
  router.push({ path: '/index/newsDetail', query: { id: allList.value[currentIndex.value].id } })
}

function getHotList() {
  http.get('news/autoSort', { params: { page: 1, limit: 4, sort: 'addtime', order: 'desc' } }).then((res: any) => {
    if (res.data.code === 0) hotList.value = res.data.data.list
  })
}

function toDetail(newId: string | number) {
  router.push({ path: '/index/newsDetail', query: { id: newId } })
}

function getDetail() {
  http.get(`news/detail/${id.value}`).then((res: any) => {
    if (res.data && res.data.code === 0) {
      detail.value = res.data.data
      window.scrollTo(0, 100)
      getZan()
      getCollect()
    }
  })
}

function getZan() {
  http.get('storeup/list', {
    params: { page: 1, limit: 1, type: 21, userid: localStorage.getItem('frontUserid'), tablename: 'news', refid: id.value }
  }).then((res: any) => {
    if (res.data && res.data.code === 0) {
      if (res.data.data.list.length) {
        zanType.value = true
        zanForm = res.data.data.list[0]
      } else {
        zanType.value = false
      }
    }
  })
}

function getCollect() {
  http.get('storeup/list', {
    params: { page: 1, limit: 1, type: 1, userid: localStorage.getItem('frontUserid'), tablename: 'news', refid: id.value }
  }).then((res: any) => {
    if (res.data && res.data.code === 0) {
      if (res.data.data.list.length) {
        collectType.value = true
        collectForm = res.data.data.list[0]
      } else {
        collectType.value = false
      }
    }
  })
}

function zanClick() {
  if (zanType.value) {
    http.post('storeup/delete', [zanForm.id]).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage.success('取消成功')
        detail.value.thumbsupnum--
        http.post('news/update', detail.value)
        getZan()
      }
    })
  } else {
    const data = {
      name: detail.value.title, picture: detail.value.picture, refid: detail.value.id,
      type: 21, tablename: 'news', userid: localStorage.getItem('frontUserid')
    }
    http.post('storeup/add', data).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage.success('点赞成功')
        detail.value.thumbsupnum++
        http.post('news/update', detail.value)
        getZan()
      }
    })
  }
}

function collectClick() {
  if (collectType.value) {
    http.post('storeup/delete', [collectForm.id]).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage.success('取消成功')
        detail.value.storeupnum--
        http.post('news/update', detail.value)
        getCollect()
      }
    })
  } else {
    const data = {
      name: detail.value.title, picture: detail.value.picture, refid: detail.value.id,
      type: 1, tablename: 'news', userid: localStorage.getItem('frontUserid')
    }
    http.post('storeup/add', data).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage.success('收藏成功')
        detail.value.storeupnum++
        http.post('news/update', detail.value)
        getCollect()
      }
    })
  }
}

watch(
  () => route.query.id,
  (newId) => {
    id.value = newId
    getDetail()
  }
)

getDetail()
getNewsList()
getHotList()
</script>

<style lang="scss" scoped>
.detail-head {
  padding-bottom: 20px;
  border-bottom: 1px solid var(--fe-border);
}

.detail-title {
  font-size: 32px;
  font-weight: 650;
  line-height: 1.4;
  letter-spacing: -0.5px;
}

.detail-meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 20px;
  margin-top: 14px;
  font-size: 13px;
  color: var(--fe-text-subtle);
}

.detail-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 280px;
  gap: 24px;
  align-items: start;
  margin-top: 24px;
}

.article-panel {
  padding: 32px;
}

.article-body {
  font-size: 15px;
  line-height: 2;
}

.article-actions {
  display: flex;
  gap: 12px;
  margin-top: 28px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}

.article-nav {
  display: flex;
  flex-wrap: wrap;
  gap: 24px;
  margin-top: 20px;
  font-size: 13px;
  color: var(--fe-text-muted);
}

.nav-link {
  cursor: pointer;
  transition: color 0.15s ease;
}

.nav-link:hover {
  color: var(--fe-text);
}

.article-back {
  margin-top: 32px;
  padding-top: 24px;
  border-top: 1px solid var(--fe-border);
}

.hot-panel {
  position: sticky;
  top: calc(var(--fe-header-h) + 16px);
}

.hot-body {
  padding: 8px 20px 16px;
}

.hot-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px solid var(--fe-border);
  cursor: pointer;
}

.hot-item:last-child {
  border-bottom: 0;
}

.hot-thumb {
  flex: none;
  width: 64px;
  height: 48px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-sunken);
  overflow: hidden;
}

.hot-main {
  min-width: 0;
  flex: 1;
}

.hot-title {
  font-size: 13px;
  color: var(--fe-text);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  transition: color 0.15s ease;
}

.hot-item:hover .hot-title {
  color: var(--fe-primary);
}

.hot-date {
  margin-top: 4px;
  font-size: 12px;
  color: var(--fe-text-subtle);
  font-variant-numeric: tabular-nums;
}

.hot-empty {
  padding: 20px 0;
  font-size: 13px;
  color: var(--fe-text-subtle);
  text-align: center;
}

@media (max-width: 900px) {
  .detail-layout {
    grid-template-columns: 1fr;
  }

  .hot-panel {
    position: static;
  }
}

@media (max-width: 640px) {
  .article-panel {
    padding: 20px;
  }

  .detail-title {
    font-size: 24px;
  }
}
</style>
