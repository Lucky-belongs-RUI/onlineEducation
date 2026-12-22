<template>
  <div class="fe-container fe-page">
    <div class="fe-detail">
      <div class="fe-gallery">
        <div class="fe-gallery-main">
          <AppImage v-if="detail.image" :src="detail.image" :alt="detail.kechengfenlei" />
          <div v-else class="fe-img-fallback">暂无分类图片</div>
        </div>
      </div>

      <aside class="fe-panel fe-panel-pad">
        <h1 class="fe-detail-title">{{ detail.kechengfenlei || '课程分类' }}</h1>
        <p class="fe-detail-desc">课程分类信息，包含该分类下的课程与资料入口。</p>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>分类名称</dt>
            <dd>{{ detail.kechengfenlei || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>分类编号</dt>
            <dd>#{{ detail.id }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>创建时间</dt>
            <dd>{{ detail.addtime || '-' }}</dd>
          </div>
        </dl>

        <div class="fe-detail-actions">
          <el-button v-if="btnAuth('kechengfenlei', '修改')" type="primary" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('kechengfenlei', '删除')" @click="delClick">删除</el-button>
          <el-button v-if="btnAuth('kechengfenlei', '私聊')" @click="chatClick">联系TA</el-button>
          <el-button @click="backClick">返回</el-button>
        </div>
      </aside>
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const tablename = 'kechengfenlei'
const breadcrumbItem = [{ name: '课程分类' }]
const id = ref(route.query.id)
const detail = ref<any>({})
const activeName = ref('first')
const centerType = ref(!!route.query.centerType)

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) detail.value = res.data.data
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
  router.push(`/index/kechengfenleiAdd?type=edit&&id=${detail.value.id}`)
}

function delClick() {
  ElMessageBox.confirm('是否删除此课程分类？').then(() => {
    http.post('kechengfenlei/delete', [detail.value.id]).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => history.back() })
      }
    })
  })
}

function chatClick() {
  // 旧工程预留入口，默认无权限不展示
}

init()
</script>

<style scoped>
.fe-detail-title {
  font-size: 26px;
  font-weight: 650;
  letter-spacing: -0.3px;
  line-height: 1.4;
}

.fe-detail-desc {
  margin-top: 10px;
  font-size: 13px;
  color: var(--fe-text-subtle);
  line-height: 1.8;
}

.fe-detail-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 24px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}
</style>
