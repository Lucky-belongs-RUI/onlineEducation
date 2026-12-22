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

      <!-- 文件信息 -->
      <aside class="fe-buybox">
        <div class="fe-buybox-sub">
          <span v-if="detail.kechengfenlei" class="fe-badge">{{ detail.kechengfenlei }}</span>
          <span class="fe-muted">发送于 {{ detail.fasongshijian || detail.addtime || '-' }}</span>
        </div>

        <h1 class="fe-buybox-title">{{ detail.kechengmingcheng || '课程文件' }}</h1>

        <div class="fe-file-block">
          <div class="fe-file-block-head">文件信息</div>
          <div class="fe-file-row">
            <span class="fe-file-icon">
              <el-icon><Document /></el-icon>
            </span>
            <div class="fe-file-main">
              <div class="fe-file-name">{{ (detail.wenjianxinxi || '未命名资料').split('/').pop() }}</div>
              <div class="fe-file-sub">{{ detail.xinxibeizhu || '课程配套资料' }}</div>
            </div>
            <el-button type="primary" plain @click="download(detail.wenjianxinxi)">下载</el-button>
          </div>
        </div>

        <dl class="fe-meta-list">
          <div v-for="f in fields" :key="f.label" class="fe-meta-row">
            <dt>{{ f.label }}</dt>
            <dd>{{ detail[f.prop] || '-' }}</dd>
          </div>
        </dl>

        <div
          v-if="btnAuth('kechengwenjian', '修改') || btnAuth('kechengwenjian', '删除') || btnAuth('kechengwenjian', '私聊')"
          class="fe-manage"
        >
          <el-button v-if="btnAuth('kechengwenjian', '修改')" size="small" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('kechengwenjian', '删除')" size="small" @click="delClick">删除</el-button>
          <el-button v-if="btnAuth('kechengwenjian', '私聊')" size="small" @click="chatClick">联系TA</el-button>
        </div>
      </aside>
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import axios from 'axios'
import http from '@front/utils/http'
import config from '@front/config'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const tablename = 'kechengwenjian'
const breadcrumbItem = [{ name: '课程文件' }]
const fields = [
  { label: '课程分类', prop: 'kechengfenlei' },
  { label: '账号', prop: 'zhanghao' },
  { label: '手机', prop: 'shouji' },
  { label: '信息备注', prop: 'xinxibeizhu' },
  { label: '发送时间', prop: 'fasongshijian' }
]
const id = ref(route.query.id)
const detail = ref<any>({})
const detailBanner = ref<string[]>([])
const swiperBigUrl = ref('')
const activeName = ref('first')
const centerType = ref(!!route.query.centerType)

function swiperClick3(src: string) {
  swiperBigUrl.value = src.substr(0, 4) === 'http' ? src : baseUrl + src
}

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) {
      detail.value = res.data.data
      detailBanner.value = detail.value.kechengtupian ? detail.value.kechengtupian.split(',') : []
      if (detailBanner.value.length) {
        const first = detailBanner.value[0]
        swiperBigUrl.value = first.substr(0, 4) === 'http' ? first : baseUrl + first
      }
    }
  })
}

function download(file: string) {
  if (!file) {
    ElMessage.error('文件不存在')
    return
  }
  const fileName = file.replace(/upload\//g, '')
  axios
    .get(`${baseUrl}file/download`, {
      params: { fileName },
      headers: { Token: localStorage.getItem('frontToken') || '' },
      responseType: 'blob'
    })
    .then((res: any) => {
      const blob = new Blob([res.data])
      const url = URL.createObjectURL(blob)
      const link = document.createElement('a')
      link.href = url
      link.download = fileName
      document.body.appendChild(link)
      link.click()
      document.body.removeChild(link)
      URL.revokeObjectURL(url)
    })
    .catch(() => ElMessage.error('文件下载失败，请稍后重试'))
}

function backClick() {
  history.back()
}

function btnAuth(t: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(t, key)
  return proxy.isAuth(t, key)
}

function editClick() {
  router.push(`/index/kechengwenjianAdd?type=edit&&id=${detail.value.id}`)
}

function chatClick() {
  // 旧工程预留入口
}

function delClick() {
  ElMessageBox.confirm('是否删除此课程文件？').then(() => {
    http.post('kechengwenjian/delete', [detail.value.id]).then((res: any) => {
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

.fe-muted {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.fe-file-block {
  margin-top: 22px;
  padding-top: 22px;
  border-top: 1px solid var(--fe-border);
}

.fe-file-block-head {
  margin-bottom: 12px;
  font-size: 13px;
  font-weight: 600;
  color: var(--fe-text-muted);
}

.fe-manage {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}
</style>
