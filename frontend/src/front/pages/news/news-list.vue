<template>
  <div class="fe-container fe-page">
    <div class="news-layout">
      <section class="news-main">
        <div v-if="newsList.length" class="fe-panel news-panel">
          <article
            v-for="item in newsList"
            :key="item.id"
            class="news-item"
            @click="toNewsDetail(item)"
          >
            <div class="news-item-head">
              <h2 class="news-item-title">{{ item.title }}</h2>
              <span class="news-item-date">{{ item.addtime }}</span>
            </div>
            <p v-if="item.introduction" class="news-item-desc">{{ item.introduction }}</p>
            <div class="news-item-foot">
              <span v-if="item.name">{{ item.name }}</span>
              <span>点击 {{ item.clicknum || 0 }}</span>
              <span>点赞 {{ item.thumbsupnum || 0 }}</span>
              <span>收藏 {{ item.storeupnum || 0 }}</span>
            </div>
          </article>
        </div>

        <div v-else class="fe-empty">
          <strong>暂无公告</strong>
          <span>换个关键词试试</span>
        </div>

        <div v-if="total > pageSize" class="fe-pager">
          <el-pagination
            background
            :pager-count="7"
            :page-size="pageSize"
            :page-sizes="pageSizes"
            layout="prev, pager, next, total"
            :total="total"
            @current-change="curChange"
          />
        </div>
      </section>

      <aside class="news-side">
        <div class="fe-panel side-block">
          <div class="fe-panel-head">
            <span class="fe-panel-title">搜索公告</span>
          </div>
          <div class="side-body">
            <el-input
              v-model="title"
              placeholder="输入标题后回车搜索"
              clearable
              @keydown.enter="getNewsList(1)"
              @clear="getNewsList(1)"
            />
            <el-button type="primary" class="side-search-btn" @click="getNewsList(1)">搜索</el-button>
          </div>
        </div>

        <div class="fe-panel side-block">
          <div class="fe-panel-head">
            <span class="fe-panel-title">推荐信息</span>
          </div>
          <div class="side-body side-body--flush">
            <div v-for="item in hotList" :key="item.id" class="hot-item" @click="toNewsDetail(item)">
              <div class="hot-thumb">
                <AppImage :src="item.picture" :alt="item.title" />
              </div>
              <div class="hot-main">
                <div class="hot-title">{{ item.title }}</div>
                <div class="hot-date">{{ item.addtime }}</div>
              </div>
            </div>
            <div v-if="!hotList.length" class="hot-empty">暂无推荐</div>
          </div>
        </div>
      </aside>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import http from '@front/utils/http'
import config from '@front/config'

const router = useRouter()
const baseUrl = config.baseUrl
const breadcrumbItem = [{ name: '公告信息' }]
const newsList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(10)
const pageSizes = ref([10, 20, 30, 50])
const title = ref('')
const hotList = ref<any[]>([])

function getNewsList(page?: number) {
  const p = page || 1
  const params: Record<string, any> = { page: p, limit: pageSize.value, sort: 'addtime', order: 'desc' }
  if (title.value) params.title = '%' + title.value + '%'
  http.get('news/list', { params }).then((res: any) => {
    if (res.data.code === 0) {
      newsList.value = res.data.data.list
      total.value = res.data.data.total
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function getHotList() {
  http.get('news/autoSort', { params: { page: 1, limit: 4, sort: 'addtime', order: 'desc' } }).then((res: any) => {
    if (res.data.code === 0) hotList.value = res.data.data.list
  })
}

function curChange(page: number) {
  getNewsList(page)
}

function toNewsDetail(item: any) {
  router.push({ path: '/index/newsDetail', query: { id: item.id } })
}

getNewsList(1)
getHotList()
</script>

<style lang="scss" scoped>
.news-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 280px;
  gap: 24px;
  align-items: start;
}

.news-panel {
  padding: 4px 24px;
}

.news-item {
  padding: 22px 0;
  border-bottom: 1px solid var(--fe-border);
  cursor: pointer;
}

.news-item:last-child {
  border-bottom: 0;
}

.news-item-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 20px;
}

.news-item-title {
  font-size: 17px;
  font-weight: 600;
  line-height: 1.5;
  color: var(--fe-text);
  transition: color 0.15s ease;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.news-item:hover .news-item-title {
  color: var(--fe-primary);
}

.news-item-date {
  flex: none;
  font-size: 12px;
  color: var(--fe-text-subtle);
  font-variant-numeric: tabular-nums;
}

.news-item-desc {
  margin-top: 8px;
  font-size: 13px;
  line-height: 1.8;
  color: var(--fe-text-muted);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.news-item-foot {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 18px;
  margin-top: 12px;
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.news-side {
  display: flex;
  flex-direction: column;
  gap: 16px;
  position: sticky;
  top: calc(var(--fe-header-h) + 16px);
}

.side-body {
  padding: 16px 20px 20px;
}

.side-body--flush {
  padding: 8px 20px 16px;
}

.side-search-btn {
  width: 100%;
  margin-top: 10px;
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
  .news-layout {
    grid-template-columns: 1fr;
  }

  .news-side {
    position: static;
  }
}
</style>
