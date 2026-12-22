<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <div class="head-actions">
          <el-button v-if="centerType" @click="backClick">返回</el-button>
          <el-button v-if="btnAuth('newstype', '新增')" type="primary" @click="add('/index/newstypeAdd')">
            新增分类
          </el-button>
        </div>
      </div>
    </div>

    <div class="fe-panel">
      <div class="fe-filter">
        <span class="fe-filter-label">分类名称</span>
        <el-input
          v-model="formSearch.typename"
          class="filter-input"
          placeholder="输入分类名称后回车查询"
          clearable
          @keydown.enter="getList(1)"
          @clear="getList(1)"
        />
        <div class="fe-search">
          <el-button type="primary" @click="getList(1)">查询</el-button>
          <el-button @click="formSearch.typename = ''; getList(1)">重置</el-button>
        </div>
      </div>

      <div class="fe-filter">
        <span class="fe-filter-label">排序</span>
        <div class="fe-chips">
          <span class="fe-chip" :class="{ 'is-active': sortType === 'clicknum' }" @click="sortClick('clicknum')">
            点击量
          </span>
        </div>
      </div>
    </div>

    <div v-if="dataList.length" class="fe-grid fe-grid--4 list-grid">
      <article v-for="item in dataList" :key="item.id" class="fe-card" @click="toDetail(item)">
        <div class="fe-card-cover">
          <div class="fe-img-fallback">{{ (item.typename || '分').slice(0, 1) }}</div>
        </div>
        <div class="fe-card-body">
          <h3 class="fe-card-title">{{ item.typename }}</h3>
          <div class="fe-card-meta">
            <span>编号 #{{ item.id }}</span>
            <span>{{ item.addtime }}</span>
          </div>
          <div class="fe-card-foot">
            <span class="fe-card-link">查看详情</span>
          </div>
        </div>
      </article>
    </div>

    <div v-else class="fe-empty list-grid">
      <strong>暂无分类数据</strong>
      <span>换个关键字试试，或先新增一个分类</span>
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
const breadcrumbItem = [{ name: '公告信息分类' }]
const selectOptionsList = ref<any[]>([])
const formSearch = reactive({ typename: '' })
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
  if (formSearch.typename) params.typename = '%' + formSearch.typename + '%'
  if (sortType.value) params.sort = sortType.value
  if (sortOrder.value) params.order = sortOrder.value
  http.get(`newstype/${centerType.value ? 'page' : 'list'}`, { params }).then((res: any) => {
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
  router.push({ path: '/index/newstypeDetail', query })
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

.head-actions {
  display: flex;
  gap: 12px;
  flex: none;
}

.filter-input {
  width: 320px;
}

.list-grid {
  margin-top: 24px;
}

.fe-card-cover .fe-img-fallback {
  font-size: 32px;
  font-weight: 600;
  color: #c8c8cc;
}

.fe-card-link {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-card:hover .fe-card-link {
  color: var(--fe-text);
}

@media (max-width: 720px) {
  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }

  .filter-input {
    width: 100%;
  }
}
</style>
