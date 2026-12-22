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
          <div class="fe-img-fallback">分类</div>
        </div>
      </div>

      <aside class="fe-panel fe-panel-pad">
        <h2 class="detail-title">{{ detail.typename || '未命名分类' }}</h2>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>分类编号</dt>
            <dd>#{{ detail.id || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>分类名称</dt>
            <dd>{{ detail.typename || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>添加时间</dt>
            <dd>{{ detail.addtime || '-' }}</dd>
          </div>
        </dl>

        <div v-if="btnAuth('newstype', '修改') || btnAuth('newstype', '删除') || btnAuth('newstype', '私聊')" class="fe-manage">
          <el-button v-if="btnAuth('newstype', '修改')" size="small" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('newstype', '删除')" size="small" @click="delClick">删除</el-button>
          <el-button v-if="btnAuth('newstype', '私聊')" size="small" @click="chatClick">联系TA</el-button>
        </div>
      </aside>
    </div>

    <div class="fe-panel detail-panel">
      <el-tabs v-model="activeName" class="detail-tabs">
        <el-tab-pane label="分类信息" name="first">
          <div class="tab-body">
            <div class="fe-prose">
              <p>分类名称：{{ detail.typename || '-' }}</p>
              <p>添加时间：{{ detail.addtime || '-' }}</p>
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

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const tablename = 'newstype'
const breadcrumbItem = [{ name: '公告信息分类' }]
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
  router.push(`/index/newstypeAdd?type=edit&&id=${detail.value.id}`)
}

function chatClick() {
  // 旧工程预留入口
}

function delClick() {
  ElMessageBox.confirm('是否删除此公告信息分类？').then(() => {
    http.post('newstype/delete', [detail.value.id]).then((res: any) => {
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
