<template>
  <div class="fe-container fe-page">
    <div class="fe-detail">
      <section class="detail-left">
        <div class="fe-gallery-main">
          <AppImage :src="detail.kechengtupian" :alt="detail.kechengmingcheng" />
          <span v-if="statusTag" class="detail-flag" :class="{ 'is-gray': expired }">{{ statusTag }}</span>
        </div>

        <div class="fe-panel detail-block">
          <div class="fe-panel-head">
            <span class="fe-panel-title">课程介绍</span>
          </div>
          <div class="detail-body">
            <p v-if="detail.kechengjianjie" class="detail-text">{{ detail.kechengjianjie }}</p>
            <p v-else class="detail-text is-muted">该课程暂未填写详细介绍。</p>
          </div>
        </div>

        <div class="fe-panel detail-block">
          <div class="fe-panel-head">
            <span class="fe-panel-title">上课信息</span>
            <span class="fe-muted">请按上课时间到指定地点签到</span>
          </div>
          <div class="detail-body">
            <div class="off-info">
              <div class="off-info-row">
                <span class="off-info-label">上课时间</span>
                <span class="off-info-value">{{ formatTime(detail.shangkeshijian) }}</span>
              </div>
              <div class="off-info-row">
                <span class="off-info-label">上课地址</span>
                <span class="off-info-value">{{ detail.shangkedizhi || '详见课程描述' }}</span>
              </div>
              <div class="off-info-row">
                <span class="off-info-label">剩余名额</span>
                <span class="off-info-value">
                  <span class="off-stock" :class="{ 'is-empty': soldOut }">{{ Number(detail.kucun) || 0 }}</span>
                  人
                </span>
              </div>
              <div class="off-info-row">
                <span class="off-info-label">购买状态</span>
                <span class="off-info-value">
                  <span v-if="expired" class="off-status is-gray">已过期</span>
                  <span v-else-if="paid" class="off-status is-ok">已购买</span>
                  <span v-else-if="unpaid" class="off-status is-warn">待支付</span>
                  <span v-else-if="soldOut" class="off-status is-gray">已售罄</span>
                  <span v-else class="off-status">可购买</span>
                </span>
              </div>
            </div>
          </div>
        </div>
      </section>

      <aside class="fe-buybox">
        <div class="fe-buybox-sub">
          <span class="off-badge">{{ detail.kechengfenlei || '线下课程' }}</span>
          <span v-if="expired" class="off-status is-gray">已过期</span>
          <span v-else-if="soldOut" class="off-status is-gray">已售罄</span>
        </div>

        <h1 class="fe-buybox-title">{{ detail.kechengmingcheng || '课程加载中' }}</h1>

        <div class="fe-buybox-price">
          <div class="num"><small>¥</small>{{ detail.kechengjiage ?? '-' }}</div>
          <div class="hint">线下课 · 名额有限</div>
        </div>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>开课时间</dt>
            <dd>{{ formatTime(detail.shangkeshijian) }}</dd>
          </div>
          <div class="fe-meta-row is-block">
            <dt>上课地址</dt>
            <dd>{{ detail.shangkedizhi || '详见课程描述' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>剩余名额</dt>
            <dd>{{ Number(detail.kucun) || 0 }} 人</dd>
          </div>
          <div class="fe-meta-row">
            <dt>购买状态</dt>
            <dd>
              <span v-if="paid" class="off-status is-ok">已购买</span>
              <span v-else-if="unpaid" class="off-status is-warn">待支付</span>
              <span v-else-if="expired" class="off-status is-gray">已过期</span>
              <span v-else>未购买</span>
            </dd>
          </div>
        </dl>

        <p v-if="unpaid" class="pay-countdown" :class="{ 'is-over': remain <= 0 }">
          <template v-if="remain > 0">
            请在 <b>{{ remainText }}</b> 内完成支付，超时订单将自动取消并释放名额
          </template>
          <template v-else>订单支付已超时，正在释放名额…</template>
        </p>

        <div class="fe-buybox-actions">
          <el-button
            type="primary"
            size="large"
            class="buy-btn"
            :loading="actionLoading"
            :disabled="expired || (soldOut && !order) || paid"
            @click="primaryAction"
          >
            {{ actionText }}
          </el-button>
          <el-button v-if="paid" size="large" @click="goOrders">查看我的订单</el-button>
          <el-button v-else-if="unpaid" size="large" :disabled="actionLoading" @click="cancelOrder(false)">
            取消订单
          </el-button>
        </div>

        <p class="fe-buybox-note">
          <span>下单后名额立即占用；未在 1 分钟内支付，订单会自动取消并释放名额。</span>
        </p>
      </aside>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'

const route = useRoute()
const router = useRouter()

/** 与后端 GoumaixinxiService.PAY_TIMEOUT_MINUTES 保持一致：未支付 1 分钟自动取消 */
const PAY_TIMEOUT_SECONDS = 60

const detail = ref<any>({})
const order = ref<any>(null)
const actionLoading = ref(false)
const nowTs = ref(Date.now())
let timer: ReturnType<typeof setInterval> | null = null
let timeoutHandled = false

const Token = computed(() => !!localStorage.getItem('frontToken'))

const expired = computed(() => {
  if (!detail.value.shangkeshijian) return false
  return new Date(String(detail.value.shangkeshijian).replace(/-/g, '/')).getTime() <= Date.now()
})

const soldOut = computed(() => Number(detail.value.kucun || 0) <= 0)
const paid = computed(() => !!order.value && order.value.ispay === '已支付')
const unpaid = computed(() => !!order.value && order.value.ispay === '未支付')

/** 未支付订单剩余支付秒数 */
const remain = computed(() => {
  if (!unpaid.value) return 0
  const created = toTs(order.value.addtime)
  if (!created) return PAY_TIMEOUT_SECONDS
  return Math.max(0, Math.ceil((created + PAY_TIMEOUT_SECONDS * 1000 - nowTs.value) / 1000))
})

const remainText = computed(() => {
  const total = remain.value
  const m = String(Math.floor(total / 60)).padStart(2, '0')
  const s = String(total % 60).padStart(2, '0')
  return `${m}:${s}`
})

const statusTag = computed(() => {
  if (expired.value) return '已过期'
  if (soldOut.value) return '已售罄'
  return ''
})

const actionText = computed(() => {
  if (paid.value) return '已购买'
  if (expired.value) return '已过期 · 不可购买'
  if (unpaid.value) return remain.value > 0 ? '去支付' : '订单已超时'
  if (soldOut.value) return '名额已售罄'
  return '立即购买'
})

function toTs(value: any) {
  if (!value) return 0
  const ts = new Date(String(value).replace(/-/g, '/')).getTime()
  return Number.isNaN(ts) ? 0 : ts
}

function getDetail() {
  http.get(`xianxiakecheng/info/${route.query.id}`).then((res: any) => {
    if (res.data.code === 0) {
      detail.value = res.data.data
      checkOrder()
    } else {
      ElMessage.error(res.data.msg || '课程不存在')
    }
  })
}

function ensureUserId(): Promise<string> {
  const cached = localStorage.getItem('frontUserid')
  if (cached) return Promise.resolve(cached)
  const table = localStorage.getItem('UserTableName') || 'yonghu'
  return http.get(`${table}/session`).then((res: any) => {
    if (res.data.code === 0 && res.data.data) {
      localStorage.setItem('frontUserid', res.data.data.id)
      localStorage.setItem('sessionForm', JSON.stringify(res.data.data))
      return String(res.data.data.id)
    }
    return ''
  })
}

function checkOrder() {
  if (!Token.value) return
  ensureUserId().then((uid) => {
    if (!uid) return
    http
      .get('goumaixinxi/list', {
        params: {
          page: 1,
          limit: 5,
          crossuserid: uid,
          crossrefid: detail.value.id,
          crosstable: 'xianxiakecheng',
          sort: 'addtime',
          order: 'desc'
        }
      })
      .then((res: any) => {
        if (res.data.code === 0) {
          const list = res.data.data.list || []
          // 已取消的订单不再占用名额，不作为待支付订单展示
          order.value = list.find((item: any) => item.ispay !== '已取消') || null
          timeoutHandled = false
        }
      })
  })
}

/** 取消订单：auto=true 表示倒计时结束后的自动取消 */
function cancelOrder(auto: boolean) {
  if (!order.value) return
  const run = () => {
    actionLoading.value = true
    http
      .post('goumaixinxi/cancel', { id: order.value.id })
      .then((res: any) => {
        actionLoading.value = false
        if (res.data && res.data.code === 0) {
          ElMessage.success(auto ? '支付超时，订单已自动取消，名额已释放' : '订单已取消，名额已释放')
        } else if (!auto) {
          ElMessage.error((res.data && res.data.msg) || '取消失败，请稍后重试')
        }
        getDetail()
      })
      .catch(() => {
        actionLoading.value = false
        if (!auto) ElMessage.error('取消失败，请稍后重试')
        getDetail()
      })
  }

  if (auto) {
    run()
    return
  }
  ElMessageBox.confirm('取消后名额会立即释放，需要重新下单，确定取消这笔订单？', '取消订单', {
    confirmButtonText: '确定取消',
    cancelButtonText: '继续支付',
    type: 'warning'
  })
    .then(run)
    .catch(() => {})
}

function buy() {
  actionLoading.value = true
  ensureUserId()
    .then((uid) => {
      actionLoading.value = false
      if (!uid) {
        ElMessage.warning('登录状态已失效，请重新登录')
        router.push('/login')
        return
      }
      localStorage.setItem('crossTable', 'xianxiakecheng')
      localStorage.setItem('crossObj', JSON.stringify(detail.value))
      localStorage.setItem('statusColumnName', '[1]')
      localStorage.setItem('statusColumnValue', '')
      localStorage.setItem('tips', '该课程您已购买，请勿重复下单')
      router.push({ path: '/index/goumaixinxiAdd', query: { type: 'cross' } })
    })
    .catch(() => {
      actionLoading.value = false
    })
}

function goPay(target: any) {
  localStorage.setItem('paytable', 'goumaixinxi')
  localStorage.setItem('payObject', JSON.stringify(target))
  router.push('/index/pay')
}

function primaryAction() {
  if (paid.value) return
  if (expired.value) {
    ElMessage.warning('该课程已过上课时间，无法购买')
    return
  }
  if (!Token.value) {
    ElMessage.warning('请先登录后再购买课程')
    router.push('/login')
    return
  }
  if (unpaid.value) {
    if (remain.value <= 0) {
      ElMessage.warning('订单已超时，正在自动取消并释放名额，请重新下单')
      if (!timeoutHandled) {
        timeoutHandled = true
        cancelOrder(true)
      }
      return
    }
    goPay(order.value)
    return
  }
  if (soldOut.value) {
    ElMessage.warning('该课程名额已售罄')
    return
  }
  buy()
}

function goOrders() {
  router.push({ path: '/index/goumaixinxi', query: { centerType: 1 } })
}

function formatTime(value: string) {
  if (!value) return '-'
  return String(value).slice(0, 16)
}

// 倒计时到 0 时自动取消订单（后端定时任务也会兜底）
watch(remain, (value) => {
  if (value <= 0 && unpaid.value && !timeoutHandled) {
    timeoutHandled = true
    cancelOrder(true)
  }
})

onMounted(() => {
  getDetail()
  timer = setInterval(() => {
    nowTs.value = Date.now()
  }, 1000)
})

onUnmounted(() => {
  if (timer) clearInterval(timer)
})
</script>

<style scoped>
.detail-left {
  display: flex;
  flex-direction: column;
  gap: 20px;
  min-width: 0;
}

.detail-block {
  padding: 0;
}

.detail-body {
  padding: 18px 24px 22px;
}

.detail-text {
  font-size: 14px;
  line-height: 1.9;
  color: var(--fe-text-muted);
  white-space: pre-line;
}

.detail-text.is-muted {
  color: var(--fe-text-subtle);
}

.detail-flag {
  position: absolute;
  top: 14px;
  right: 14px;
  padding: 4px 12px;
  font-size: 12px;
  color: #fff;
  background: rgba(179, 53, 47, 0.9);
  letter-spacing: 0.4px;
}

.detail-flag.is-gray {
  background: rgba(13, 13, 13, 0.72);
}

.off-info {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.off-info-row {
  display: flex;
  align-items: flex-start;
  gap: 16px;
  font-size: 13px;
}

.off-info-label {
  flex: none;
  width: 72px;
  color: var(--fe-text-subtle);
}

.off-info-value {
  color: var(--fe-text);
  line-height: 1.7;
}

.off-stock {
  color: var(--fe-accent);
  font-weight: 600;
}

.off-stock.is-empty {
  color: var(--fe-text-subtle);
}

.off-badge {
  display: inline-block;
  padding: 3px 10px;
  font-size: 12px;
  color: #fff;
  background: var(--fe-primary);
  letter-spacing: 0.3px;
}

.off-status {
  display: inline-block;
  padding: 2px 8px;
  font-size: 12px;
  border: 1px solid var(--fe-border);
  color: var(--fe-text-muted);
}

.off-status.is-ok {
  color: var(--fe-accent);
  border-color: rgba(16, 185, 129, 0.4);
  background: rgba(16, 185, 129, 0.06);
}

.off-status.is-warn {
  color: #8a5a00;
  border-color: rgba(180, 120, 0, 0.35);
  background: rgba(245, 158, 11, 0.08);
}

.off-status.is-gray {
  color: var(--fe-text-subtle);
  border-color: var(--fe-border);
  background: var(--fe-bg-muted);
}

.meta-wrap {
  max-width: 220px;
  line-height: 1.7;
}

.fe-meta-row.is-block {
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
}

.fe-meta-row.is-block dd {
  text-align: left;
  line-height: 1.7;
}

.buy-btn {
  width: 100%;
  height: 46px;
  font-size: 15px;
}

.pay-countdown {
  margin: 0 0 14px;
  padding: 10px 12px;
  font-size: 12.5px;
  line-height: 1.6;
  color: #8a5a00;
  background: rgba(245, 158, 11, 0.08);
  border: 1px solid rgba(180, 120, 0, 0.28);

  b {
    font-variant-numeric: tabular-nums;
    font-weight: 650;
  }
}

.pay-countdown.is-over {
  color: var(--fe-text-subtle);
  background: var(--fe-bg-muted);
  border-color: var(--fe-border);
}

@media (max-width: 900px) {
  .fe-detail {
    grid-template-columns: 1fr;
    gap: 24px;
  }
}
</style>
