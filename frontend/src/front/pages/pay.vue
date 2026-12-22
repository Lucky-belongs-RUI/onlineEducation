<template>
  <div class="fe-container fe-page">
    <template v-if="obj">
      <div class="fe-checkout">
        <div class="fe-panel">
          <div class="fe-panel-head">
            <span class="fe-panel-title">选择支付方式</span>
            <span class="pay-tip">演示环境：确认后订单状态直接置为已支付</span>
          </div>
          <div class="pay-body">
            <div class="fe-pay-options">
              <div
                v-for="(p, i) in payTypes"
                :key="i"
                class="fe-pay-option"
                :class="{ 'is-active': type === p.name }"
                @click="type = p.name"
              >
                <img :src="p.img" :alt="p.name" />
                <span>{{ p.name }}</span>
                <el-icon v-if="type === p.name" class="pay-check"><Select /></el-icon>
              </div>
            </div>

            <div class="pay-note">
              <el-icon><InfoFilled /></el-icon>
              <span>支付成功后，课程课件会立即解锁，可在课程详情页或个人中心下载。</span>
            </div>
          </div>
        </div>

        <aside class="fe-summary">
          <div class="fe-summary-title">订单信息</div>
          <div class="summary-course">
            <div class="summary-cover">
              <AppImage :src="obj.kechengtupian" :alt="obj.kechengmingcheng" />
            </div>
            <div class="summary-name">{{ obj.kechengmingcheng }}</div>
          </div>
          <div class="fe-summary-row">
            <span>课程分类</span>
            <span>{{ obj.kechengfenlei || '-' }}</span>
          </div>
          <div class="fe-summary-row">
            <span>购买时间</span>
            <span>{{ obj.goumaishijian || '-' }}</span>
          </div>
          <div class="fe-summary-row">
            <span>订单状态</span>
            <span>{{ obj.ispay === '已支付' ? '已支付' : obj.ispay === '已取消' ? '已取消（支付超时）' : '待支付' }}</span>
          </div>
          <div class="fe-summary-row is-total">
            <span>应付金额</span>
            <span class="amount">¥ {{ obj.kechengjiage }}</span>
          </div>
          <el-button type="primary" size="large" class="summary-submit" :loading="submitting" @click="submitTap">
            确认支付
          </el-button>
          <el-button size="large" class="summary-back" @click="back">返回</el-button>
        </aside>
      </div>
    </template>

    <div v-else class="fe-empty">
      <strong>没有待支付的订单</strong>
      <span>请从课程详情页或购买信息中进入支付</span>
      <el-button type="primary" style="margin-top: 12px" @click="router.push('/index/kechengxinxi')">去选课</el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'
import AppImage from '@front/components/AppImage.vue'
import weixin from '@front/assets/weixin.png'
import zhifubao from '@front/assets/zhifubao.png'
import jianshe from '@front/assets/jianshe.png'
import nongye from '@front/assets/nongye.png'
import zhongguo from '@front/assets/zhongguo.png'
import jiaotong from '@front/assets/jiaotong.png'

const router = useRouter()

const payTypes = [
  { name: '微信支付', img: weixin },
  { name: '支付宝支付', img: zhifubao },
  { name: '建设银行', img: jianshe },
  { name: '农业银行', img: nongye },
  { name: '中国银行', img: zhongguo },
  { name: '交通银行', img: jiaotong }
]

const type = ref('微信支付')
const table = ref(localStorage.getItem('paytable'))
const obj = ref(JSON.parse(localStorage.getItem('payObject') || 'null'))
const submitting = ref(false)

function submitTap() {
  if (!obj.value) {
    ElMessage.error('订单信息不存在，请重新下单')
    return
  }
  if (!type.value) {
    ElMessage.error('请选择支付方式')
    return
  }
  if (!table.value) {
    ElMessage.error('订单类型缺失，请重新下单')
    return
  }
  if (obj.value.ispay === '已取消') {
    ElMessage.error('该订单已超时取消，名额已释放，请重新下单')
    return
  }
  if (obj.value.ispay === '已支付') {
    ElMessage.warning('该订单已支付，请勿重复支付')
    return
  }
  ElMessageBox.confirm(`确认使用「${type.value}」支付 ¥${obj.value.kechengjiage}？`, '确认支付', {
    confirmButtonText: '确认支付',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    submitting.value = true
    // 走 /pay 而不是 /update：后端只会把「未支付」的订单改成已支付，
    // 已被取消的超时订单无法被重新置为已支付，避免名额已归还却被标记为已付。
    http
      .post(`${table.value}/pay`, { id: obj.value.id })
      .then((res: any) => {
        submitting.value = false
        if (res.data && res.data.code === 0) {
          obj.value.ispay = '已支付'
          localStorage.removeItem('payObject')
          localStorage.removeItem('paytable')
          ElMessage({ message: '支付成功', type: 'success', duration: 1500, onClose: () => back() })
        } else {
          ElMessage.error((res.data && res.data.msg) || '支付失败')
        }
      })
      .catch(() => {
        submitting.value = false
        ElMessage.error('支付失败，请稍后重试')
      })
  })
}

function back() {
  const courseId = obj.value && obj.value.crossrefid
  if (courseId) {
    const path =
      obj.value.crosstable === 'xianxiakecheng' ? '/index/xianxiakechengDetail' : '/index/kechengxinxiDetail'
    router.replace({ path, query: { id: courseId } })
  } else {
    history.back()
  }
}
</script>

<style scoped>
.pay-tip {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.pay-body {
  padding: 24px;
}

.pay-check {
  margin-left: auto;
  color: var(--fe-primary);
}

.pay-note {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 20px;
  padding: 12px 16px;
  background: var(--fe-bg-muted);
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.summary-course {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px 0;
  border-bottom: 1px solid var(--fe-border);
}

.summary-cover {
  width: 78px;
  height: 58px;
  flex: none;
  border: 1px solid var(--fe-border);
  overflow: hidden;
  background: var(--fe-bg-sunken);
}

.summary-name {
  font-size: 14px;
  font-weight: 600;
  line-height: 1.5;
}

.fe-summary-title {
  padding-bottom: 12px;
  border-bottom: 1px solid var(--fe-border);
  font-size: 15px;
  font-weight: 600;
}

.summary-submit {
  width: 100%;
  height: 46px;
  margin-top: 20px;
}

.summary-back {
  width: 100%;
  height: 42px;
  margin: 10px 0 0;
}
</style>
