<template>
  <div class="fe-container fe-page">
    <div class="fe-panel">
      <div v-if="categories.length" class="fe-filter">
        <span class="fe-filter-label">课程分类</span>
        <div class="fe-chips">
          <span class="fe-chip" :class="{ 'is-active': curFenlei === '' }" @click="pickFenlei('')">全部</span>
          <span
            v-for="(item, index) in categories"
            :key="index"
            class="fe-chip"
            :class="{ 'is-active': curFenlei === item }"
            @click="pickFenlei(item)"
          >
            {{ item }}
          </span>
        </div>
      </div>

      <div class="fe-filter">
        <span class="fe-filter-label">课程名称</span>
        <el-input
          v-model="keyword"
          placeholder="输入课程名称后回车搜索"
          clearable
          class="filter-input"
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
      <article
        v-for="item in dataList"
        :key="item.id"
        class="fe-card off-card"
        :class="{ 'is-expired': isExpired(item) }"
        @click="toDetail(item)"
      >
        <div class="fe-card-cover">
          <AppImage :src="item.kechengtupian" :alt="item.kechengmingcheng" />
          <span v-if="item.kechengfenlei" class="fe-card-tag">{{ item.kechengfenlei }}</span>
          <span v-if="isExpired(item)" class="off-flag is-gray">已过期</span>
          <span v-else-if="!Number(item.kucun)" class="off-flag">已售罄</span>
        </div>
        <div class="fe-card-body">
          <h3 class="fe-card-title">{{ item.kechengmingcheng }}</h3>

          <div class="off-lines">
            <p class="off-line">
              <span class="off-label">上课时间</span>
              <span class="off-value">{{ formatTime(item.shangkeshijian) }}</span>
            </p>
            <p class="off-line">
              <span class="off-label">上课地址</span>
              <span class="off-value ellipsis">{{ item.shangkedizhi || '详见课程描述' }}</span>
            </p>
          </div>

          <div class="fe-card-meta">
            <span class="off-stock" :class="{ 'is-empty': !Number(item.kucun) }">
              剩余名额 {{ Number(item.kucun) }}
            </span>
            <span>{{ item.faburiqi }}</span>
          </div>

          <div class="fe-card-foot">
            <div class="fe-price"><small>¥</small>{{ item.kechengjiage }}</div>
            <span class="fe-card-link">{{ isExpired(item) ? '已结束' : '查看详情' }}</span>
          </div>
        </div>
      </article>
    </div>

    <div v-else class="fe-empty list-grid">
      <strong>没有找到匹配的线下课程</strong>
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
      />
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import http from '@front/utils/http'

const router = useRouter()

const dataList = ref<any[]>([])
const categories = ref<string[]>([])
const keyword = ref('')
const curFenlei = ref('')
const total = ref(0)
const pageSize = ref(9)
const pageSizes = ref([9, 18, 27, 45])

function getCategories() {
  http.get('xianxiakecheng/categories').then((res: any) => {
    if (res.data.code === 0) categories.value = res.data.data || []
  })
}

function getList(page = 1) {
  const params: Record<string, any> = { page, limit: pageSize.value }
  if (keyword.value) params.kechengmingcheng = '%' + keyword.value + '%'
  if (curFenlei.value) params.kechengfenlei = curFenlei.value
  http.get('xianxiakecheng/list', { params }).then((res: any) => {
    if (res.data.code === 0) {
      dataList.value = res.data.data.list
      total.value = Number(res.data.data.total)
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function pickFenlei(name: string) {
  curFenlei.value = name
  getList(1)
}

function resetSearch() {
  keyword.value = ''
  curFenlei.value = ''
  getList(1)
}

function curChange(page: number) {
  getList(page)
}

function isExpired(item: any) {
  if (!item.shangkeshijian) return false
  return new Date(String(item.shangkeshijian).replace(/-/g, '/')).getTime() <= Date.now()
}

function formatTime(value: string) {
  if (!value) return '-'
  return String(value).slice(0, 16)
}

function toDetail(item: any) {
  router.push({ path: '/index/xianxiakechengDetail', query: { id: item.id } })
}

getCategories()
getList(1)
</script>

<style scoped>
.filter-input {
  max-width: 320px;
}

.off-card {
  position: relative;
}

.off-card.is-expired {
  opacity: 0.72;
}

.off-flag {
  position: absolute;
  top: 10px;
  right: 10px;
  padding: 3px 10px;
  font-size: 12px;
  color: #fff;
  background: rgba(179, 53, 47, 0.9);
  letter-spacing: 0.4px;
}

.off-flag.is-gray {
  background: rgba(13, 13, 13, 0.72);
}

.off-lines {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin: 2px 0 4px;
}

.off-line {
  display: flex;
  gap: 8px;
  font-size: 12px;
  line-height: 1.6;
  color: var(--fe-text-muted);
}

.off-label {
  flex: none;
  color: var(--fe-text-subtle);
}

.off-value {
  min-width: 0;
}

.off-value.ellipsis {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.off-stock {
  color: var(--fe-accent);
  font-weight: 500;
}

.off-stock.is-empty {
  color: var(--fe-text-subtle);
}
</style>
