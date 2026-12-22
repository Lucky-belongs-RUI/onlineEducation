<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <div class="head-actions">
          <el-button v-if="centerType" @click="backClick">返回</el-button>
          <el-button v-if="btnAuth('yonghu', '新增')" type="primary" @click="add('/index/yonghuAdd')">
            新增用户
          </el-button>
        </div>
      </div>
    </div>

    <div class="fe-panel">
      <div class="fe-filter">
        <span class="fe-filter-label">账号</span>
        <el-input
          v-model="formSearch.zhanghao"
          class="filter-input"
          placeholder="输入账号后回车查询"
          clearable
          @keydown.enter="getList(1)"
          @clear="getList(1)"
        />
        <span class="fe-filter-label">姓名</span>
        <el-input
          v-model="formSearch.xingming"
          class="filter-input"
          placeholder="输入姓名后回车查询"
          clearable
          @keydown.enter="getList(1)"
          @clear="getList(1)"
        />
        <div class="fe-search">
          <el-button type="primary" @click="getList(1)">查询</el-button>
          <el-button @click="formSearch.zhanghao = ''; formSearch.xingming = ''; getList(1)">重置</el-button>
        </div>
      </div>
    </div>

    <div v-if="dataList.length" class="fe-grid fe-grid--4 list-grid">
      <article v-for="item in dataList" :key="item.id" class="fe-card" @click="toDetail(item)">
        <div class="fe-card-cover" @click.stop="imgPreView(item.touxiang)">
          <AppImage :src="item.touxiang" :alt="item.zhanghao" />
        </div>
        <div class="fe-card-body">
          <h3 class="fe-card-title">{{ item.zhanghao }}</h3>
          <p class="fe-card-desc">{{ item.xingming || '暂无姓名' }}</p>
          <div class="fe-card-meta">
            <span>{{ item.addtime }}</span>
          </div>
          <div class="fe-card-foot">
            <span class="fe-card-link">查看详情</span>
          </div>
        </div>
      </article>
    </div>

    <div v-else class="fe-empty list-grid">
      <strong>暂无用户数据</strong>
      <span>换个关键字试试，或先新增一位用户</span>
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

    <el-dialog v-model="previewVisible" title="预览图" width="50%">
      <div class="preview-figure">
        <AppImage :src="previewImg" :alt="'头像预览'" />
      </div>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import http from '@front/utils/http'
import config from '@front/config'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const centerType = ref(!!route.query.centerType)
const breadcrumbItem = [{ name: '用户' }]
const selectOptionsList = ref<any[]>([])
const formSearch = reactive({ zhanghao: '', xingming: '' })
const dataList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(9)
const pageSizes = ref([10, 20, 30, 50])
const previewImg = ref('')
const previewVisible = ref(false)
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
  if (formSearch.zhanghao) params.zhanghao = '%' + formSearch.zhanghao + '%'
  if (formSearch.xingming) params.xingming = '%' + formSearch.xingming + '%'
  if (sortType.value) params.sort = sortType.value
  if (sortOrder.value) params.order = sortOrder.value
  http.get(`yonghu/${centerType.value ? 'page' : 'list'}`, { params }).then((res: any) => {
    if (res.data.code === 0) {
      dataList.value = res.data.data.list
      total.value = Number(res.data.data.total)
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function curChange(page: number) {
  getList(page)
}

function sizeChange(size: number) {
  pageSize.value = size
  getList(1)
}

function imgPreView(url: string) {
  previewImg.value = url
  previewVisible.value = true
}

function toDetail(item: any) {
  const query: Record<string, any> = { id: item.id }
  if (centerType.value) query.centerType = 1
  router.push({ path: '/index/yonghuDetail', query })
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
  width: 220px;
}

.list-grid {
  margin-top: 24px;
}

.fe-card-cover {
  cursor: zoom-in;
}

.fe-card-link {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-card:hover .fe-card-link {
  color: var(--fe-text);
}

.preview-figure {
  width: 100%;
  aspect-ratio: 4 / 3;
  background: var(--fe-bg-sunken);
  border: 1px solid var(--fe-border);
}

@media (max-width: 900px) {
  .filter-input {
    width: 100%;
  }

  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
