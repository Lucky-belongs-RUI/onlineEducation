<template>
  <div class="fe-container fe-page">
    <div class="detail-toolbar">
      <el-button size="small" @click="backClick">返回</el-button>
    </div>

    <div class="fe-detail">
      <!-- 图片画廊 -->
      <div class="fe-gallery">
        <div class="fe-gallery-main">
          <AppImage v-if="swiperBigUrl" :src="swiperBigUrl" :raw="true" :alt="detail.kechengmingcheng" />
          <div v-else class="fe-img-fallback">暂无课程图片</div>
        </div>
        <div v-if="detailBanner.length > 1" class="fe-gallery-thumbs">
          <div
            v-for="(item, i) in detailBanner"
            :key="i"
            class="fe-gallery-thumb"
            :class="{ 'is-active': swiperBigUrl === (item.substr(0, 4) === 'http' ? item : baseUrl + item) }"
            @click="swiperClick3(item)"
          >
            <AppImage :src="item" :alt="detail.kechengmingcheng + i" />
          </div>
        </div>
      </div>

      <!-- 订单信息 -->
      <aside class="fe-buybox">
        <div class="fe-buybox-sub">
          <span v-if="detail.kechengfenlei" class="fe-badge">{{ detail.kechengfenlei }}</span>
          <span
            class="fe-status"
            :class="statusClass"
          >
            {{ statusText }}
          </span>
        </div>

        <h1 class="fe-buybox-title">{{ detail.kechengmingcheng || '购买信息' }}</h1>

        <div class="fe-buybox-price">
          <span class="num"><small>¥</small>{{ detail.kechengjiage || '0' }}</span>
          <span class="hint">{{ statusHint }}</span>
        </div>

        <div class="fe-buybox-actions">
          <el-button
            v-if="detail.ispay === '已支付'"
            type="primary"
            size="large"
            class="fe-pay-btn"
            @click="goCourse"
          >
            查看课程与课件
          </el-button>
          <el-button
            v-if="centerType && (detail.ispay === '未支付' || !detail.ispay) && btnAuth('goumaixinxi', '支付')"
            type="primary"
            size="large"
            class="fe-pay-btn"
            @click="payClick"
          >
            立即支付
          </el-button>
          <el-button
            v-if="detail.ispay === '未支付'"
            size="large"
            :loading="canceling"
            @click="cancelClick"
          >
            取消订单
          </el-button>
        </div>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>订单编号</dt>
            <dd>#{{ detail.id }}</dd>
          </div>
          <div v-for="f in fields" :key="f.label" class="fe-meta-row">
            <dt>{{ f.label }}</dt>
            <dd>{{ detail[f.prop] || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>支付状态</dt>
            <dd>
              <span class="fe-status" :class="statusClass">{{ statusText }}</span>
            </dd>
          </div>
        </dl>

        <div
          v-if="
            btnAuth('goumaixinxi', '修改') ||
            btnAuth('goumaixinxi', '删除') ||
            btnAuth('goumaixinxi', '私聊') ||
            btnAuth('goumaixinxi', '发送文件')
          "
          class="fe-manage"
        >
          <el-button v-if="btnAuth('goumaixinxi', '修改')" size="small" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('goumaixinxi', '删除')" size="small" @click="delClick">删除</el-button>
          <el-button v-if="btnAuth('goumaixinxi', '私聊')" size="small" @click="chatClick">联系TA</el-button>
          <el-button
            v-if="btnAuth('goumaixinxi', '发送文件')"
            size="small"
            @click="onAcross('kechengwenjian', '否', '是', '', '')"
          >
            发送文件
          </el-button>
        </div>
      </aside>
    </div>

    <!-- 评论 -->
    <div class="fe-panel detail-panel">
      <el-tabs v-model="activeName">
        <el-tab-pane label="评论" name="second">
          <div class="tab-body">
            <el-form class="comment-form" :model="form" :rules="rules" ref="formRef" label-position="top">
              <el-form-item label="评论" prop="content">
                <editor v-model="form.content" class="editor" action="file/upload" />
              </el-form-item>
              <el-form-item class="comment-actions">
                <el-button type="primary" @click="submitForm">立即提交</el-button>
                <el-button @click="resetForm">重置</el-button>
              </el-form-item>
            </el-form>

            <div v-if="infoList.length" class="comment-list">
              <div
                v-for="item in infoList"
                :key="item.id"
                class="comment-item"
                @mouseenter="showIndex = item.id"
                @mouseleave="showIndex = -1"
              >
                <div class="comment-user">
                  <span class="comment-avatar">
                    <AppImage v-if="item.avatarurl" :src="item.avatarurl" :alt="item.nickname" />
                    <AppImage v-else :src="touxiang" :raw="true" :alt="item.nickname" />
                  </span>
                  <span class="comment-name">{{ item.nickname }}</span>
                </div>
                <div class="comment-content">
                  <div v-html="item.content" />
                  <div class="comment-del">
                    <el-button v-if="showIndex === item.id && userid === item.userid" size="small" @click="discussDel(item.id)">
                      删除
                    </el-button>
                  </div>
                </div>
                <div v-if="item.reply" class="comment-reply">回复：<span v-html="item.reply" /></div>
              </div>
            </div>

            <div v-else class="fe-empty">
              <strong>暂无评论</strong>
              <span>留下你的第一条评论吧</span>
            </div>

            <div v-if="total > pageSize" class="fe-pager">
              <el-pagination
                background
                :pager-count="7"
                :page-size="pageSize"
                :page-sizes="pageSizes"
                layout="prev, pager, next"
                :total="total"
                @current-change="curChange"
              />
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, getCurrentInstance, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'
import touxiang from '@front/assets/touxiang.png'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const tablename = 'goumaixinxi'
const breadcrumbItem = [{ name: '购买信息' }]
const fields = [
  { label: '课程分类', prop: 'kechengfenlei' },
  { label: '购买时间', prop: 'goumaishijian' },
  { label: '课程价格', prop: 'kechengjiage' },
  { label: '账号', prop: 'zhanghao' },
  { label: '手机', prop: 'shouji' }
]
const id = ref(route.query.id)
const detail = ref<any>({})
const detailBanner = ref<string[]>([])
const swiperBigUrl = ref('')
const activeName = ref('second')
const centerType = ref(!!route.query.centerType)
const userid = localStorage.getItem('frontUserid')
const showIndex = ref(-1)
const infoList = ref<any[]>([])
const formRef = ref<FormInstance>()
const form = reactive<Record<string, any>>({
  content: '', userid, nickname: localStorage.getItem('username'), avatarurl: ''
})
const rules = {
  content: [{ required: true, message: '请输入内容', trigger: 'blur' }]
}
const total = ref(1)
const pageSize = ref(5)
const pageSizes = ref([10, 20, 30, 50])
const canceling = ref(false)

const statusText = computed(() => {
  if (detail.value.ispay === '已支付') return '已支付'
  if (detail.value.ispay === '已取消') return '已取消'
  return '未支付'
})

const statusClass = computed(() => {
  if (detail.value.ispay === '已支付') return 'is-ok'
  if (detail.value.ispay === '已取消') return 'is-gray'
  return 'is-warn'
})

const statusHint = computed(() => {
  if (detail.value.ispay === '已支付') return '已支付，课程课件已解锁'
  if (detail.value.ispay === '已取消') return '订单已取消，名额已释放，可重新下单'
  return '待支付，完成后即可解锁课件'
})

/** 取消未支付订单：线下课程会立即释放名额 */
function cancelClick() {
  ElMessageBox.confirm('取消后名额会立即释放，需要重新下单，确定取消这笔订单？', '取消订单', {
    confirmButtonText: '确定取消',
    cancelButtonText: '再想想',
    type: 'warning'
  })
    .then(() => {
      canceling.value = true
      http
        .post('goumaixinxi/cancel', { id: detail.value.id })
        .then((res: any) => {
          canceling.value = false
          if (res.data && res.data.code === 0) {
            ElMessage.success('订单已取消，名额已释放')
            init()
          } else {
            ElMessage.error((res.data && res.data.msg) || '取消失败')
          }
        })
        .catch(() => {
          canceling.value = false
          ElMessage.error('取消失败，请稍后重试')
        })
    })
    .catch(() => {})
}

function swiperClick3(src: string) {
  swiperBigUrl.value = src.substr(0, 4) === 'http' ? src : baseUrl + src
}

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) {
      detail.value = res.data.data
      detailBanner.value = detail.value.kechengtupian ? detail.value.kechengtupian.split(',') : []
      getDiscussList(1)
      if (detailBanner.value.length) {
        const first = detailBanner.value[0]
        swiperBigUrl.value = first.substr(0, 4) === 'http' ? first : baseUrl + first
      }
    }
  })
}

function onAcross(acrossTable: string, crossOptAudit: string, crossOptPay: string, statusColumnName: string, tips: string, statusColumnValue?: string) {
  if (crossOptPay === '是' && detail.value.ispay !== '已支付') {
    ElMessage.error('请支付完成再操作')
    return
  }
  localStorage.setItem('crossTable', tablename)
  localStorage.setItem('crossObj', JSON.stringify(detail.value))
  localStorage.setItem('statusColumnName', statusColumnName)
  localStorage.setItem('statusColumnValue', statusColumnValue || '')
  localStorage.setItem('tips', tips)
  if (statusColumnName && !statusColumnName.startsWith('[')) {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === statusColumnName && obj[o] === statusColumnValue) {
        ElMessage.error(tips)
        return
      }
    }
  }
  router.push({ path: '/index/' + acrossTable + 'Add', query: { type: 'cross' } })
}

function payClick() {
  localStorage.setItem('paytable', 'goumaixinxi')
  localStorage.setItem('payObject', JSON.stringify(detail.value))
  router.push('/index/pay')
}

function goCourse() {
  if (!detail.value.crossrefid) {
    ElMessage.info('该订单未关联课程')
    return
  }
  const path =
    detail.value.crosstable === 'xianxiakecheng' ? '/index/xianxiakechengDetail' : '/index/kechengxinxiDetail'
  router.push({ path, query: { id: detail.value.crossrefid } })
}

function getDiscussList(page: number) {
  http.get('discussgoumaixinxi/list', { params: { page, limit: pageSize.value, refid: detail.value.id } }).then((res: any) => {
    if (res.data.code === 0) {
      infoList.value = res.data.data.list
      total.value = res.data.data.total
      pageSize.value = res.data.data.pageSize
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function curChange(page: number) {
  getDiscussList(page)
}

function discussDel(did: string | number) {
  ElMessageBox.confirm('是否删除此评论？').then(() => {
    http.post('discussgoumaixinxi/delete', [did]).then((res: any) => {
      if (res.data && res.data.code === 0) {
        addDiscussNum(1)
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => getDiscussList(1) })
      }
    })
  })
}

function submitForm() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    form.refid = detail.value.id
    form.avatarurl = localStorage.getItem('frontHeadportrait') || ''
    http.post('discussgoumaixinxi/add', form).then((res: any) => {
      if (res.data.code === 0) {
        form.content = ''
        addDiscussNum(2)
        getDiscussList(1)
        ElMessage.success('评论成功!')
      }
    })
  })
}

function resetForm() {
  formRef.value?.resetFields()
}

function addDiscussNum(t: number) {
  if (t === 2) detail.value.discussnum++
  else if (t === 1) detail.value.discussnum = detail.value.discussnum ? detail.value.discussnum - 1 : 0
  http.post('goumaixinxi/update', detail.value)
}

function backClick() {
  history.back()
}

function btnAuth(t: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(t, key)
  return proxy.isAuth(t, key)
}

function editClick() {
  router.push(`/index/goumaixinxiAdd?type=edit&&id=${detail.value.id}`)
}

function chatClick() {
  // 旧工程预留入口
}

function delClick() {
  ElMessageBox.confirm('是否删除此购买信息？').then(() => {
    http.post('goumaixinxi/delete', [detail.value.id]).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => history.back() })
      }
    })
  })
}

init()
</script>

<style scoped>
.detail-toolbar {
  display: flex;
  justify-content: flex-end;
  padding: 16px 0 0;
}

.fe-badge {
  display: inline-flex;
  align-items: center;
  height: 22px;
  padding: 0 8px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-muted);
  font-size: 12px;
  color: var(--fe-text-muted);
}

.fe-status {
  display: inline-flex;
  align-items: center;
  height: 22px;
  padding: 0 8px;
  border: 1px solid var(--fe-border);
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-status.is-ok {
  border-color: rgba(16, 185, 129, 0.35);
  background: var(--fe-accent-soft);
  color: #0b7a55;
}

.fe-status.is-warn {
  border-color: rgba(245, 158, 11, 0.35);
  background: rgba(245, 158, 11, 0.1);
  color: #a16207;
}

.fe-status.is-gray {
  border-color: var(--fe-border);
  background: var(--fe-bg-muted);
  color: var(--fe-text-subtle);
}

.fe-pay-btn {
  width: 100%;
  height: 46px;
  font-size: 15px;
}

.fe-manage {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}

.detail-panel {
  margin-top: 40px;
  padding: 8px 24px 24px;
}

.tab-body {
  padding: 8px 0 12px;
}

.comment-form {
  padding-bottom: 8px;
  margin-bottom: 24px;
  border-bottom: 1px solid var(--fe-border);
}

.comment-form :deep(.el-form-item__label) {
  font-size: 13px;
  color: var(--fe-text-muted);
}

.editor {
  width: 100%;
}

.comment-actions {
  margin-bottom: 0;
}

.comment-item {
  padding: 18px 0;
  border-bottom: 1px solid var(--fe-border);
}

.comment-item:first-child {
  border-top: 1px solid var(--fe-border);
}

.comment-user {
  display: flex;
  align-items: center;
  gap: 10px;
}

.comment-avatar {
  display: block;
  width: 40px;
  height: 40px;
  overflow: hidden;
  border-radius: 50%;
  background: var(--fe-bg-sunken);
  flex: none;
}

.comment-name {
  font-size: 14px;
  font-weight: 600;
  color: var(--fe-text);
}

.comment-content {
  margin-top: 12px;
  font-size: 14px;
  line-height: 1.9;
  color: var(--fe-text-muted);
  word-break: break-word;
}

.comment-del {
  display: flex;
  justify-content: flex-end;
  margin-top: 8px;
}

.comment-reply {
  margin-top: 10px;
  padding: 10px 14px;
  background: var(--fe-bg-muted);
  font-size: 13px;
  line-height: 1.8;
  color: var(--fe-text-muted);
}

@media (max-width: 720px) {
  .detail-panel {
    padding: 8px 12px 16px;
  }
}
</style>
