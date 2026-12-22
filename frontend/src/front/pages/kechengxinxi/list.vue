<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <el-button v-if="btnAuth('kechengxinxi', '新增')" type="primary" @click="add('/index/kechengxinxiAdd')">
          新增课程
        </el-button>
      </div>
    </div>

    <div class="fe-panel">
      <div class="fe-filter">
        <span class="fe-filter-label">课程分类</span>
        <div class="fe-chips">
          <span class="fe-chip" :class="{ 'is-active': swiperIndex === -1 }" @click="getList(1, '全部')">全部</span>
          <span
            v-for="(item, index) in fenlei"
            :key="index"
            class="fe-chip"
            :class="{ 'is-active': swiperIndex === index }"
            @click="getList(1, item[feileiColumn])"
          >
            {{ item[feileiColumn] }}
          </span>
        </div>
      </div>

      <div class="fe-filter">
        <span class="fe-filter-label">课程名称</span>
        <el-input
          v-model="formSearch.kechengmingcheng"
          placeholder="输入课程名称后回车搜索"
          clearable
          style="max-width: 320px"
          @keydown.enter="getList(1)"
          @clear="getList(1)"
        />
        <div class="fe-search">
          <el-button type="primary" @click="getList(1)">搜索</el-button>
          <el-button @click="resetSearch">重置</el-button>
        </div>
      </div>
    </div>

    <div v-if="dataList.length" class="fe-grid fe-grid--4 list-grid">
      <article v-for="item in dataList" :key="item.id" class="fe-card" @click="toDetail(item)">
        <div class="fe-card-cover">
          <AppImage :src="item.kechengtupian" :alt="item.kechengmingcheng" />
          <span v-if="item.kechengfenlei" class="fe-card-tag">{{ item.kechengfenlei }}</span>
        </div>
        <div class="fe-card-body">
          <h3 class="fe-card-title">{{ item.kechengmingcheng }}</h3>
          <p class="fe-card-desc">{{ item.kechengjianjie }}</p>
          <div class="fe-card-meta">
            <span>{{ item.faburiqi }}</span>
            <span>收藏 {{ item.storeupnum || 0 }}</span>
          </div>
          <div class="fe-card-foot">
            <div class="fe-price"><small>¥</small>{{ item.kechengjiage }}</div>
            <span class="fe-card-link">查看详情</span>
          </div>
        </div>
      </article>
    </div>

    <div v-else class="fe-empty list-grid">
      <strong>没有找到匹配的课程</strong>
      <span>试着更换分类或清空搜索条件</span>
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
const swiperIndex = ref(-1)
const fenlei = ref<any[]>([])
const feileiColumn = ref('kechengfenlei')
const selectOptionsList = ref<any[]>([])
const formSearch = reactive({ kechengmingcheng: '' })
const dataList = ref<any[]>([])
const total = ref(0)
const pageSize = ref(9)
const pageSizes = ref([10, 20, 30, 50])
const sortType = ref('faburiqi')
const sortOrder = ref('desc')
const curFenlei = ref('全部')

function getFenlei() {
  http.get('kechengfenlei/list').then((res: any) => {
    if (res.data.code === 0) fenlei.value = res.data.data.list
  })
}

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

function getList(page = 1, fenleiName?: string) {
  if (fenleiName === '全部') swiperIndex.value = -1
  if (fenleiName) {
    curFenlei.value = fenleiName
    for (let i = 0; i < fenlei.value.length; i++) {
      if (fenleiName === fenlei.value[i][feileiColumn.value]) {
        swiperIndex.value = i
        break
      }
    }
  }
  const params: Record<string, any> = { page, limit: pageSize.value }
  if (formSearch.kechengmingcheng) params.kechengmingcheng = '%' + formSearch.kechengmingcheng + '%'
  if (curFenlei.value !== '全部') params.kechengfenlei = curFenlei.value
  if (sortType.value) params.sort = sortType.value
  if (sortOrder.value) params.order = sortOrder.value
  http.get(`kechengxinxi/${centerType.value ? 'page' : 'list'}`, { params }).then((res: any) => {
    if (res.data.code === 0) {
      dataList.value = res.data.data.list
      total.value = Number(res.data.data.total)
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function resetSearch() {
  formSearch.kechengmingcheng = ''
  curFenlei.value = '全部'
  swiperIndex.value = -1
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
  router.push({ path: '/index/kechengxinxiDetail', query })
}

function btnAuth(tableName: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(tableName, key)
  return proxy.isAuth(tableName, key)
}

getFenlei()
getList(1, '全部')
</script>

<style scoped>
.fe-page-head-row {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.list-grid {
  margin-top: 24px;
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
}
</style>
