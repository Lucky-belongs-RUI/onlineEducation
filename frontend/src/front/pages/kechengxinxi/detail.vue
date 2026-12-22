<template>
  <div class="fe-container fe-page">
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
            :class="{ 'is-active': swiperBigUrl === resolveUrl(item) }"
            @click="swiperClick3(item)"
          >
            <AppImage :src="item" :alt="detail.kechengmingcheng + i" />
          </div>
        </div>
      </div>

      <!-- 购买信息 -->
      <aside class="fe-buybox">
        <div class="fe-buybox-sub">
          <span v-if="detail.kechengfenlei" class="fe-badge">{{ detail.kechengfenlei }}</span>
          <span class="fe-muted">发布于 {{ detail.faburiqi || '-' }}</span>
        </div>

        <h1 class="fe-buybox-title">{{ detail.kechengmingcheng }}</h1>

        <div class="fe-buybox-price">
          <span class="num"><small>¥</small>{{ detail.kechengjiage }}</span>
          <span class="hint">一次购买，解锁本课程全部课件资料</span>
        </div>

        <div class="fe-buybox-actions">
          <el-button
            v-if="canBuy"
            type="primary"
            size="large"
            class="fe-buy-btn"
            :loading="actionLoading"
            @click="primaryAction"
          >
            {{ actionText }}
          </el-button>
          <el-button v-if="actionHint" link class="fe-buy-hint" @click="primaryAction">{{ actionHint }}</el-button>

          <el-button size="large" class="fe-store-btn" @click="storeup(isStoreup ? -1 : 1)">
            {{ isStoreup ? '取消收藏' : '收藏课程' }}
          </el-button>
        </div>

        <div class="fe-buybox-note">
          <el-icon><CircleCheck /></el-icon>
          <span>购买后可在「个人中心 - 购买信息」中随时查看订单与课件。</span>
        </div>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>课程编号</dt>
            <dd>#{{ detail.id }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>课程分类</dt>
            <dd>{{ detail.kechengfenlei || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>包含课件</dt>
            <dd>{{ courseFiles.length }} 份</dd>
          </div>
          <div class="fe-meta-row">
            <dt>收藏人数</dt>
            <dd>{{ detail.storeupnum || 0 }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>购买状态</dt>
            <dd>
              <span v-if="paid" class="fe-status is-ok">已购买</span>
              <span v-else-if="purchased" class="fe-status is-warn">待支付</span>
              <span v-else class="fe-status">未购买</span>
            </dd>
          </div>
        </dl>

        <div v-if="btnAuth('kechengxinxi', '修改') || btnAuth('kechengxinxi', '删除')" class="fe-manage">
          <el-button v-if="btnAuth('kechengxinxi', '修改')" size="small" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('kechengxinxi', '删除')" size="small" @click="delClick">删除</el-button>
        </div>
      </aside>
    </div>

    <!-- 详情标签页 -->
    <div class="fe-panel detail-panel">
      <el-tabs v-model="activeName" class="detail-tabs">
        <el-tab-pane label="课程介绍" name="first">
          <div class="tab-body">
            <div v-if="detail.shipinjieshao" class="video-wrap">
              <video :src="resolveUrl(detail.shipinjieshao)" controls>
                您的浏览器不支持视频播放
              </video>
            </div>
            <div class="fe-prose" v-if="detail.kechengjianjie">{{ detail.kechengjianjie }}</div>
            <div v-else class="fe-empty">
              <strong>暂无课程介绍</strong>
              <span>课程介绍补充后会展示在这里</span>
            </div>
          </div>
        </el-tab-pane>

        <el-tab-pane name="second">
          <template #label>
            课程目录
            <span class="tab-count">{{ courseFiles.length }}</span>
          </template>
          <div class="tab-body">
            <template v-if="paid">
              <div v-if="courseFiles.length" class="file-list">
                <div v-for="(file, index) in courseFiles" :key="file.id" class="fe-file-row">
                  <span class="fe-file-index">{{ String(index + 1).padStart(2, '0') }}</span>
                  <span class="fe-file-icon">
                    <el-icon><Document /></el-icon>
                  </span>
                  <div class="fe-file-main">
                    <div class="fe-file-name">{{ fileName(file.wenjianxinxi) }}</div>
                    <div class="fe-file-sub">
                      {{ file.xinxibeizhu || '课程配套资料' }} · {{ file.fasongshijian || file.addtime || '' }}
                    </div>
                  </div>
                  <el-button type="primary" plain @click="download(file.wenjianxinxi)">下载</el-button>
                </div>
              </div>
              <div v-else class="fe-empty">
                <strong>该课程暂未上传课件</strong>
                <span>老师上传资料后即可在此下载</span>
              </div>
            </template>

            <div v-else class="fe-locked">
              <span class="fe-locked-icon">
                <el-icon><Lock /></el-icon>
              </span>
              <strong>{{ purchased ? '订单待支付，支付后即可查看课件' : '购买课程后可查看全部课件' }}</strong>
              <p>课件目录共 {{ courseFiles.length }} 份资料，完成购买后会自动解锁，可在个人中心长期查看。</p>
              <el-button v-if="canBuy" type="primary" @click="primaryAction">
                {{ purchased ? '去支付' : '立即购买' }}
              </el-button>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, getCurrentInstance, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'
import AppImage from '@front/components/AppImage.vue'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const tablename = 'kechengxinxi'
const id = ref(route.query.id)
const detail = ref<any>({})
const detailBanner = ref<string[]>([])
const swiperBigUrl = ref('')
const activeName = ref('first')
const centerType = ref(!!route.query.centerType)
const isStoreup = ref(false)
const courseFiles = ref<any[]>([])
const purchased = ref(false)
const paid = ref(false)
const order = ref<any>(null)
const actionLoading = ref(false)
let storeupInfo: any = {}

const Token = computed(() => !!localStorage.getItem('frontToken'))

const canBuy = computed(() => {
  if (!Token.value) return true
  return proxy.isAuth(tablename, '购买课程') || proxy.isBackAuth(tablename, '购买课程')
})

const actionText = computed(() => {
  if (paid.value) return '进入课程目录'
  if (purchased.value) return '去支付'
  return '立即购买'
})

const actionHint = computed(() => (paid.value ? '已解锁全部课件资料' : ''))

function resolveUrl(src: string) {
  if (!src) return ''
  if (/^(https?:)?\/\//.test(src) || src.startsWith('/')) return src
  return baseUrl + src.replace(/^\/+/, '')
}

function swiperClick3(src: string) {
  swiperBigUrl.value = resolveUrl(src)
}

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) {
      detail.value = res.data.data
      detailBanner.value = detail.value.kechengtupian ? detail.value.kechengtupian.split(',') : []
      if (detailBanner.value.length) {
        swiperBigUrl.value = resolveUrl(detailBanner.value[0])
      }
      loadCourseFiles()
      if (localStorage.getItem('frontToken')) {
        ensureUserId().then(() => {
          getStoreupStatus()
          checkPurchase(true)
        })
      }
    }
  })
}

/** 直接打开详情页时 localStorage 可能缺少用户 id，这里补一次会话信息 */
function ensureUserId(): Promise<string> {
  const cached = localStorage.getItem('frontUserid')
  if (cached) return Promise.resolve(cached)
  const table = localStorage.getItem('UserTableName')
  if (!table) return Promise.resolve('')
  return http.get(`${table}/session`).then((res: any) => {
    if (res.data.code === 0 && res.data.data) {
      const uid = String(res.data.data.id || '')
      localStorage.setItem('frontUserid', uid)
      localStorage.setItem('sessionForm', JSON.stringify(res.data.data))
      return uid
    }
    return ''
  })
}

function loadCourseFiles() {
  http
    .get('kechengwenjian/list', { params: { page: 1, limit: 100, kechengmingcheng: detail.value.kechengmingcheng } })
    .then((res: any) => {
      if (res.data.code === 0) {
        const list = res.data.data.list || []
        courseFiles.value = list.filter(
          (f: any) => (f.kechengmingcheng || '').trim() === (detail.value.kechengmingcheng || '').trim()
        )
      }
    })
}

function checkPurchase(silent = false) {
  const uid = localStorage.getItem('frontUserid')
  if (!uid || !detail.value.id) return
  http
    .get('goumaixinxi/list', {
      params: { page: 1, limit: 1, crossuserid: uid, crossrefid: detail.value.id, sort: 'addtime', order: 'desc' }
    })
    .then((res: any) => {
      if (res.data.code === 0) {
        const list = res.data.data.list || []
        if (list.length) {
          order.value = list[0]
          purchased.value = true
          paid.value = list[0].ispay === '已支付'
        } else {
          order.value = null
          purchased.value = false
          paid.value = false
          if (!silent) ElMessage.info('已取消支付，可随时回来继续购买')
        }
      }
    })
}

function primaryAction() {
  if (!Token.value) {
    ElMessage.warning('请先登录后再购买课程')
    router.push('/login')
    return
  }
  if (paid.value) {
    activeName.value = 'second'
    const el = document.querySelector('.detail-panel')
    if (el) el.scrollIntoView({ behavior: 'smooth', block: 'start' })
    return
  }
  if (purchased.value && order.value) {
    goPay(order.value)
    return
  }
  buy()
}

function goPay(target: any) {
  localStorage.setItem('paytable', 'goumaixinxi')
  localStorage.setItem('payObject', JSON.stringify(target))
  router.push('/index/pay')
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
      onAcross('goumaixinxi', '', '', '[1]', '已购买操作！')
    })
    .catch(() => {
      actionLoading.value = false
    })
}

function onAcross(acrossTable: string, crossOptAudit: string, crossOptPay: string, statusColumnName: string, tips: string, statusColumnValue?: string) {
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

function storeup(t: number) {
  if (!Token.value) {
    ElMessage.warning('请先登录后再收藏')
    router.push('/login')
    return
  }
  if (t === 1 && !isStoreup.value) {
    const params = {
      name: detail.value.kechengmingcheng,
      picture: detailBanner.value[0],
      refid: detail.value.id,
      type: 1,
      tablename: 'kechengxinxi',
      userid: localStorage.getItem('frontUserid')
    }
    http.post('storeup/add', params).then((res: any) => {
      if (res.data.code === 0) {
        isStoreup.value = true
        detail.value.storeupnum = (detail.value.storeupnum || 0) + 1
        http.post('kechengxinxi/update', detail.value)
        ElMessage.success('收藏成功!')
      }
    })
  }
  if (t === -1 && isStoreup.value) {
    http
      .get('storeup/list', {
        params: {
          page: 1,
          limit: 1,
          type: 1,
          refid: detail.value.id,
          tablename: 'kechengxinxi',
          userid: localStorage.getItem('frontUserid')
        }
      })
      .then((res: any) => {
        if (res.data.code === 0 && res.data.data.list.length) {
          storeupInfo = res.data.data.list[0]
          http.post('storeup/delete', [storeupInfo.id]).then((r2: any) => {
            if (r2.data.code === 0) {
              isStoreup.value = false
              detail.value.storeupnum = Math.max((detail.value.storeupnum || 1) - 1, 0)
              http.post('kechengxinxi/update', detail.value)
              ElMessage.success('取消成功!')
            }
          })
        }
      })
  }
}

function getStoreupStatus() {
  http
    .get('storeup/list', {
      params: {
        page: 1,
        limit: 1,
        type: 1,
        refid: detail.value.id,
        tablename: 'kechengxinxi',
        userid: localStorage.getItem('frontUserid')
      }
    })
    .then((res: any) => {
      if (res.data.code === 0 && res.data.data.list.length) {
        isStoreup.value = true
        storeupInfo = res.data.data.list[0]
      }
    })
}

function fileName(path: string) {
  if (!path) return '未命名资料'
  const name = path.split('/').pop() || path
  const matched = name.match(/courseware_(\d+)/)
  if (matched) return `课程讲义 · 第 ${matched[1]} 讲.pdf`
  return name.replace(/^\d+_/, '')
}

function download(file: string) {
  if (!file) {
    ElMessage.error('文件不存在')
    return
  }
  if (!paid.value) {
    ElMessage.warning('购买课程后才可以下载课件')
    return
  }
  const name = file.replace(/upload\//g, '')
  fetch(`${baseUrl}file/download?fileName=${encodeURIComponent(name)}`, {
    headers: { Token: localStorage.getItem('frontToken') || '' }
  })
    .then((res) => {
      if (!res.ok) throw new Error('download failed')
      return res.blob()
    })
    .then((blob) => {
      const url = URL.createObjectURL(blob)
      const link = document.createElement('a')
      link.href = url
      link.download = fileName(name)
      document.body.appendChild(link)
      link.click()
      document.body.removeChild(link)
      URL.revokeObjectURL(url)
    })
    .catch(() => ElMessage.error('文件下载失败，请稍后重试'))
}

function btnAuth(t: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(t, key)
  return proxy.isAuth(t, key)
}

function editClick() {
  router.push(`/index/kechengxinxiAdd?type=edit&&id=${detail.value.id}`)
}

function delClick() {
  ElMessageBox.confirm('是否删除此课程信息？').then(() => {
    http.post('kechengxinxi/delete', [detail.value.id]).then((res: any) => {
      if (res.data.code === 0) {
        http
          .get('storeup/list', { params: { page: 1, limit: 100, refid: detail.value.id, tablename: 'kechengxinxi' } })
          .then((obj: any) => {
            if (obj.data && obj.data.code === 0) {
              const arr = obj.data.data.list.map((x: any) => x.id)
              const finish = () =>
                ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => history.back() })
              if (arr.length) http.post('storeup/delete', arr).then(finish)
              else finish()
            }
          })
      }
    })
  })
}

init()
</script>

<style scoped>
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

.fe-muted {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-buy-btn {
  width: 100%;
  height: 46px;
  font-size: 15px;
}

.fe-store-btn {
  width: 100%;
  height: 44px;
}

.fe-buy-hint {
  align-self: center;
  font-size: 12px;
  color: var(--fe-text-subtle);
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

.fe-manage {
  display: flex;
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

.video-wrap {
  margin-bottom: 20px;
  border: 1px solid var(--fe-border);
  background: #000;
  aspect-ratio: 16 / 9;
  max-width: 760px;
}

.video-wrap video {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.tab-count {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 18px;
  height: 18px;
  margin-left: 4px;
  padding: 0 5px;
  background: var(--fe-bg-muted);
  font-size: 11px;
  color: var(--fe-text-subtle);
}

.file-list {
  margin-top: 8px;
}
</style>
