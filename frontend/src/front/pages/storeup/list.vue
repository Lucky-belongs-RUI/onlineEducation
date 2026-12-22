<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <el-button size="small" @click="backClick">返回</el-button>
      </div>
    </div>

    <div class="fe-panel">
      <div class="fe-filter">
        <span class="fe-filter-label">名称</span>
        <el-input
          v-model="formSearch.name"
          class="search-input"
          placeholder="输入名称后回车搜索"
          clearable
          @keydown.enter="getStoreupList(1)"
          @clear="getStoreupList(1)"
        />
        <div class="fe-search">
          <el-button type="primary" @click="getStoreupList(1)">查询</el-button>
        </div>
      </div>
    </div>

    <div v-if="storeupList.length" class="fe-grid fe-grid--4 list-grid">
      <article v-for="(item, index) in storeupList" :key="index" class="fe-card" @click="toDetail(item)">
        <div class="fe-card-cover">
          <AppImage :src="item.picture" :alt="item.name" />
        </div>
        <div class="fe-card-body">
          <h3 class="fe-card-title">{{ item.name }}</h3>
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
      <strong>暂无收藏内容</strong>
      <span>在详情页点击收藏后即可在此查看</span>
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
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import http from '@front/utils/http'
import config from '@front/config'

const router = useRouter()
const baseUrl = config.baseUrl
const formSearch = reactive({ name: '' })
const storeupType = ref(Number(localStorage.getItem('storeupType') || 1))
const storeupList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(8)
const pageSizes = ref([10, 20, 30, 50])

function backClick() {
  router.push('/index/center')
}

function getStoreupList(page: number) {
  const params: Record<string, any> = {
    page, limit: pageSize.value, type: storeupType.value,
    userid: localStorage.getItem('frontUserid'), sort: 'addtime', order: 'desc'
  }
  if (formSearch.name) params.name = '%' + formSearch.name + '%'
  http.get('storeup/list', { params }).then((res: any) => {
    if (res.data.code === 0) {
      storeupList.value = res.data.data.list
      total.value = res.data.data.total
      pageSize.value = res.data.data.pageSize
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function curChange(page: number) {
  getStoreupList(page)
}

function toDetail(item: any) {
  router.push({ path: `/index/${item.tablename}Detail`, query: { id: item.refid } })
}

getStoreupList(1)
</script>

<style scoped>
.fe-page-head-row {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.search-input {
  max-width: 320px;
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
