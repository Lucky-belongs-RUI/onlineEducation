<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <div class="head-actions">
          <el-button v-if="centerType" @click="backClick">返回</el-button>
          <el-button v-if="btnAuth('goumaixinxi', '新增')" type="primary" @click="add('/index/goumaixinxiAdd')">
            添加记录
          </el-button>
        </div>
      </div>
    </div>

    <div class="fe-panel">
      <div class="fe-filter">
        <span class="fe-filter-label">课程名称</span>
        <el-input
          v-model="formSearch.kechengmingcheng"
          class="filter-input"
          placeholder="输入课程名称后回车搜索"
          clearable
          @keydown.enter="getList(1)"
          @clear="getList(1)"
        />
        <div class="fe-search">
          <el-button type="primary" @click="getList(1)">查询</el-button>
          <el-button @click="formSearch.kechengmingcheng = ''; timeRange = []; getList(1)">重置</el-button>
        </div>
      </div>

      <div class="fe-filter">
        <span class="fe-filter-label">购买时间</span>
        <el-date-picker
          v-model="timeRange"
          class="filter-date"
          type="datetimerange"
          range-separator="至"
          start-placeholder="购买时间起始"
          end-placeholder="购买时间结束"
          value-format="YYYY-MM-DD HH:mm:ss"
        />
      </div>

      <template v-if="selectOptionsList.length">
        <div v-for="(item, index) in selectOptionsList" :key="index" class="fe-filter">
          <span class="fe-filter-label">{{ item.name }}</span>
          <div class="fe-chips">
            <span class="fe-chip" :class="{ 'is-active': item.check === -1 }" @click="selectClick2(item, -1)">全部</span>
            <span
              v-for="(item1, index1) in item.list"
              :key="index1"
              class="fe-chip"
              :class="{ 'is-active': item.check === index1 }"
              @click="selectClick2(item, index1)"
            >
              {{ item1 }}
            </span>
          </div>
        </div>
      </template>
    </div>

    <div v-if="dataList.length" class="fe-grid fe-grid--4 list-grid">
      <article v-for="(item, index) in dataList" :key="index" class="fe-card" @click="toDetail(item)">
        <div class="fe-card-cover" @click.stop="imgPreView(item.kechengtupian)">
          <AppImage :src="item.kechengtupian" :alt="item.kechengmingcheng" />
          <span class="pay-badge" :class="payBadgeClass(item.ispay)">{{ payBadgeText(item.ispay) }}</span>
        </div>
        <div class="fe-card-body">
          <h3 class="fe-card-title">{{ item.kechengmingcheng }}</h3>
          <div class="fe-card-meta">
            <span>购买 {{ item.goumaishijian || '-' }}</span>
            <span v-if="item.zhanghao">账号 {{ item.zhanghao }}</span>
          </div>
          <div class="fe-card-foot">
            <div class="fe-price"><small>¥</small>{{ item.kechengjiage || item.price || '0' }}</div>
            <div class="foot-actions">
              <span class="fe-card-link">查看订单</span>
              <span v-if="item.ispay === '未支付'" class="foot-cancel" @click.stop="cancelOrder(item)">取消订单</span>
            </div>
          </div>
        </div>
      </article>
    </div>

    <div v-else class="fe-empty list-grid">
      <strong>暂无购买记录</strong>
      <span>更换筛选条件后再试试</span>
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
      <div class="preview-body">
        <AppImage :src="previewImg" alt="预览图" />
      </div>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const centerType = ref(!!route.query.centerType)
const breadcrumbItem = [{ name: '购买信息' }]
const selectOptionsList = ref<any[]>([])
const formSearch = reactive({ kechengmingcheng: '' })
const timeRange = ref<string[]>([])
const dataList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(9)
const pageSizes = ref([10, 20, 30, 50])
const previewImg = ref('')
const previewVisible = ref(false)
const sortType = ref('goumaishijian')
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
  if (formSearch.kechengmingcheng) params.kechengmingcheng = '%' + formSearch.kechengmingcheng + '%'
  if (timeRange.value && timeRange.value.length) {
    params.goumaishijianstart = timeRange.value[0]
    params.goumaishijianend = timeRange.value[1]
  }
  if (sortType.value) params.sort = sortType.value
  if (sortOrder.value) params.order = sortOrder.value
  http.get(`goumaixinxi/${centerType.value ? 'page' : 'list'}`, { params }).then((res: any) => {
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
  router.push({ path: '/index/goumaixinxiDetail', query })
}

function payBadgeText(status: string) {
  if (status === '已支付') return '已支付'
  if (status === '已取消') return '已取消'
  return '未支付'
}

function payBadgeClass(status: string) {
  if (status === '已支付') return 'is-ok'
  if (status === '已取消') return 'is-gray'
  return 'is-warn'
}

function cancelOrder(item: any) {
  ElMessageBox.confirm('取消后名额会立即释放，需要重新下单，确定取消这笔订单？', '取消订单', {
    confirmButtonText: '确定取消',
    cancelButtonText: '再想想',
    type: 'warning'
  })
    .then(() => {
      http.post('goumaixinxi/cancel', { id: item.id }).then((res: any) => {
        if (res.data && res.data.code === 0) {
          ElMessage.success('订单已取消，名额已释放')
          getList(1)
        } else {
          ElMessage.error((res.data && res.data.msg) || '取消失败')
        }
      })
    })
    .catch(() => {})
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
  max-width: 320px;
}

.filter-date {
  max-width: 420px;
}

.list-grid {
  margin-top: 24px;
}

.fe-card-cover {
  cursor: zoom-in;
}

.pay-badge {
  position: absolute;
  top: 10px;
  right: 10px;
  display: inline-flex;
  align-items: center;
  height: 24px;
  padding: 0 10px;
  font-size: 12px;
  font-weight: 600;
  border: 1px solid transparent;
  backdrop-filter: blur(4px);
}

.pay-badge.is-ok {
  border-color: rgba(16, 185, 129, 0.5);
  background: rgba(16, 185, 129, 0.92);
  color: #fff;
}

.pay-badge.is-warn {
  border-color: rgba(245, 158, 11, 0.55);
  background: rgba(245, 158, 11, 0.95);
  color: #fff;
}

.pay-badge.is-gray {
  border-color: rgba(13, 13, 13, 0.35);
  background: rgba(13, 13, 13, 0.62);
  color: #fff;
}

.foot-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

.foot-cancel {
  font-size: 12px;
  color: #b3352f;
  cursor: pointer;

  &:hover {
    text-decoration: underline;
  }
}

.fe-card-link {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-card:hover .fe-card-link {
  color: var(--fe-text);
}

.preview-body {
  display: grid;
  place-items: center;
  max-height: 70vh;
  overflow: hidden;
  background: var(--fe-bg-sunken);
}

.preview-body :deep(img) {
  max-height: 70vh;
  object-fit: contain;
}

@media (max-width: 720px) {
  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
