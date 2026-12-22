<template>
  <div class="fe-container fe-page">
    <article class="about-article">
      <header class="about-head">
        <h1 class="about-title">{{ detail.title }}</h1>
        <p v-if="detail.subtitle" class="about-sub">{{ detail.subtitle }}</p>
      </header>

      <div v-if="detailBanner.length" class="about-media">
        <div class="fe-gallery-main">
          <AppImage :src="swiperBigUrl" :raw="true" :alt="detail.title" />
        </div>
        <div v-if="detailBanner.length > 1" class="about-thumbs">
          <div
            v-for="(item, i) in detailBanner"
            :key="i"
            class="fe-gallery-thumb"
            :class="{ 'is-active': swiperBigUrl === imgUrl(item) }"
            @click="swiperClick3(imgUrl(item))"
          >
            <AppImage :src="imgUrl(item)" :raw="true" :alt="detail.title + i" />
          </div>
        </div>
      </div>

      <div class="fe-prose about-body" v-html="detail.content"></div>

      <div class="about-actions">
        <el-button v-if="btnAuth('aboutus', '修改')" type="primary" @click="editClick">修改</el-button>
        <el-button v-if="btnAuth('aboutus', '删除')" @click="delClick">删除</el-button>
        <el-button v-if="btnAuth('aboutus', '私聊')" @click="chatClick">联系TA</el-button>
        <el-button @click="backClick">返回</el-button>
      </div>
    </article>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'

const baseUrl = config.baseUrl

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const tablename = 'aboutus'
const breadcrumbItem = [{ name: '关于我们' }]
const id = ref(route.query.id)
const detail = ref<any>({})
const detailBanner = ref<string[]>([])
const swiperBigUrl = ref('')
const activeName = ref('first')
const centerType = ref(!!route.query.centerType)

function imgUrl(p: string) {
  if (!p) return ''
  return p.substr(0, 4) === 'http' ? p : baseUrl + p
}

function swiperClick3(src: string) {
  swiperBigUrl.value = src
}

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) {
      detail.value = res.data.data
      const d = res.data.data
      detailBanner.value = [d.picture1, d.picture2, d.picture3].filter(Boolean)
      if (detailBanner.value.length) swiperBigUrl.value = imgUrl(detailBanner.value[0])
    }
  })
}

function backClick() {
  history.back()
}

function btnAuth(t: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(t, key)
  return proxy.isAuth(t, key)
}

function editClick() {
  router.push(`/index/aboutusAdd?type=edit&&id=${detail.value.id}`)
}

function chatClick() {
  // 旧工程预留入口
}

function delClick() {
  ElMessageBox.confirm('是否删除此关于我们？').then(() => {
    http.post('aboutus/delete', [detail.value.id]).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => history.back() })
      }
    })
  })
}

init()
</script>

<style scoped>
.about-article {
  max-width: 860px;
  margin: 0 auto;
  padding: 12px 0 0;
}

.about-head {
  padding-bottom: 24px;
  border-bottom: 1px solid var(--fe-border);
}

.about-title {
  margin: 0;
  font-size: 30px;
  font-weight: 650;
  letter-spacing: -0.4px;
}

.about-sub {
  margin-top: 10px;
  font-size: 14px;
  color: var(--fe-text-subtle);
  letter-spacing: 0.4px;
}

.about-media {
  margin-top: 28px;
}

.about-thumbs {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 10px;
}

.about-thumbs .fe-gallery-thumb {
  width: 120px;
  aspect-ratio: 4 / 3;
}

.about-body {
  margin-top: 28px;
  font-size: 15px;
  line-height: 2;
}

.about-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 40px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}
</style>
