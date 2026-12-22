<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <el-button @click="backClick">返回</el-button>
      </div>
    </div>

    <div class="fe-detail">
      <div class="fe-gallery">
        <div class="fe-gallery-main">
          <AppImage v-if="swiperBigUrl" :src="swiperBigUrl" :raw="true" :alt="detail.zhanghao" />
          <div v-else class="fe-img-fallback">暂无头像</div>
        </div>
        <div v-if="detailBanner.length > 1" class="fe-gallery-thumbs">
          <div
            v-for="(item, i) in detailBanner"
            :key="i"
            class="fe-gallery-thumb"
            @click="swiperClick3(item)"
          >
            <AppImage :src="item" :alt="detail.zhanghao + i" />
          </div>
        </div>
      </div>

      <aside class="fe-panel fe-panel-pad">
        <h2 class="detail-title">{{ detail.zhanghao || '未命名用户' }}</h2>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>用户编号</dt>
            <dd>#{{ detail.id || '-' }}</dd>
          </div>
          <div v-for="f in fields" :key="f.label" class="fe-meta-row">
            <dt>{{ f.label }}</dt>
            <dd>{{ detail[f.prop] || '-' }}</dd>
          </div>
        </dl>

        <div v-if="btnAuth('yonghu', '修改') || btnAuth('yonghu', '删除')" class="fe-manage">
          <el-button v-if="btnAuth('yonghu', '修改')" size="small" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('yonghu', '删除')" size="small" @click="delClick">删除</el-button>
        </div>
      </aside>
    </div>

    <div class="fe-panel detail-panel">
      <el-tabs v-model="activeName" class="detail-tabs">
        <el-tab-pane label="用户信息" name="first">
          <div class="tab-body">
            <div class="fe-prose">
              <p v-for="f in fields" :key="f.prop">{{ f.label }}：{{ detail[f.prop] || '-' }}</p>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl

const tablename = 'yonghu'
const breadcrumbItem = [{ name: '用户' }]
const fields = [
  { label: '姓名', prop: 'xingming' },
  { label: '性别', prop: 'xingbie' },
  { label: '手机', prop: 'shouji' }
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
      detailBanner.value = detail.value.touxiang ? detail.value.touxiang.split(',') : []
      if (detailBanner.value.length) {
        const first = detailBanner.value[0]
        swiperBigUrl.value = first.substr(0, 4) === 'http' ? first : baseUrl + first
      }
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
  router.push(`/index/yonghuAdd?type=edit&&id=${detail.value.id}`)
}

function delClick() {
  ElMessageBox.confirm('是否删除此用户？').then(() => {
    http.post('yonghu/delete', [detail.value.id]).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => history.back() })
      }
    })
  })
}

init()
</script>

<style scoped>
.fe-page-head-row {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.detail-title {
  font-size: 24px;
  font-weight: 650;
  letter-spacing: -0.3px;
  line-height: 1.4;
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

@media (max-width: 720px) {
  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
