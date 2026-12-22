<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <div class="page-head-actions">
          <el-button v-if="centerType" size="small" @click="backClick">返回</el-button>
          <el-button v-if="btnAuth('aboutus', '新增')" type="primary" @click="add('/index/aboutusAdd')">
            新增内容
          </el-button>
        </div>
      </div>
    </div>

    <div class="fe-panel">
      <div class="fe-filter">
        <span class="fe-filter-label">标题</span>
        <el-input
          v-model="formSearch.title"
          class="search-input"
          placeholder="输入标题后回车搜索"
          clearable
          @keydown.enter="getList(1)"
          @clear="getList(1)"
        />
        <div class="fe-search">
          <el-button @click="sortClick('clicknum')">点击量</el-button>
          <el-button type="primary" @click="getList(1)">查询</el-button>
        </div>
      </div>
    </div>

    <div v-if="dataList.length" class="fe-panel news-list">
      <div v-for="item in dataList" :key="item.id" class="fe-news-row" @click="toDetail(item)">
        <div class="news-main">
          <h3 class="fe-news-title">{{ item.title }}</h3>
          <p class="news-sub">{{ item.subtitle || '暂无摘要' }}</p>
        </div>
        <span class="fe-news-date">{{ item.addtime }}</span>
      </div>
    </div>

    <div v-else class="fe-empty">
      <strong>暂无内容</strong>
      <span>换个关键词试试，或稍后再来查看</span>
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
        @size-change="sizeChange"
      />
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import http from '@front/utils/http'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const centerType = ref(!!route.query.centerType)
const breadcrumbItem = [{ name: '关于我们' }]
const selectOptionsList = ref<any[]>([])
const formSearch = reactive({ title: '' })
const dataList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(9)
const pageSizes = ref([10, 20, 30, 50])
const sortType = ref('id')
const sortOrder = ref('desc')

function selectClick2(row: any, index: number) {
  row.check = index
  if (index === -1) formSearch[row.tableName] = ''
  else formSearch[row.tableName] = row.list[index]
  getList()
}

function add(path: string) {
  const query: Record<string, any> = {}
  if (centerType.value) query.centerType = 1
  router.push({ path, query })
}

function getList(page = 1) {
  const params: Record<string, any> = { page, limit: pageSize.value }
  if (formSearch.title) params.title = '%' + formSearch.title + '%'
  if (sortType.value) params.sort = sortType.value
  if (sortOrder.value) params.order = sortOrder.value
  http.get(`aboutus/${centerType.value ? 'page' : 'list'}`, { params }).then((res: any) => {
    if (res.data.code === 0) {
      dataList.value = res.data.data.list
      total.value = Number(res.data.data.total)
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function sortClick(t: string) {
  if (sortType.value === t) {
    sortOrder.value = sortOrder.value === 'desc' ? 'asc' : 'desc'
  } else {
    sortType.value = t
    sortOrder.value = 'desc'
  }
  getList(1)
}

function curChange(page: number) {
  getList(page)
}

function sizeChange(size: number) {
  pageSize.value = size
  getList(1)
}

function toDetail(item: any) {
  const query: Record<string, any> = { id: item.id }
  if (centerType.value) query.centerType = 1
  router.push({ path: '/index/aboutusDetail', query })
}

function btnAuth(tableName: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(tableName, key)
  return proxy.isAuth(tableName, key)
}

function backClick() {
  router.push('/index/center')
}

getList(1)
</script>

<style scoped>
.fe-page-head-row {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.page-head-actions {
  display: flex;
  gap: 12px;
  flex: none;
}

.search-input {
  max-width: 320px;
}

.news-list {
  margin-top: 24px;
  padding: 0 24px;
}

.news-main {
  min-width: 0;
}

.news-sub {
  margin-top: 6px;
  font-size: 13px;
  color: var(--fe-text-subtle);
  line-height: 1.7;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

@media (max-width: 720px) {
  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
