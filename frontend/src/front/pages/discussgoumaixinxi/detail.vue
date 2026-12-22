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
          <div class="fe-img-fallback">评论</div>
        </div>
      </div>

      <aside class="fe-panel fe-panel-pad">
        <h2 class="detail-title">{{ detail.nickname || '匿名用户' }}</h2>

        <dl class="fe-meta-list">
          <div class="fe-meta-row">
            <dt>关联表 id</dt>
            <dd>{{ detail.refid || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>用户名</dt>
            <dd>{{ detail.nickname || '-' }}</dd>
          </div>
          <div class="fe-meta-row">
            <dt>评论时间</dt>
            <dd>{{ detail.addtime || '-' }}</dd>
          </div>
        </dl>

        <div class="detail-block">
          <h4 class="detail-block-title">评论内容</h4>
          <div class="fe-prose">{{ detail.content || '暂无评论内容' }}</div>
        </div>
        <div v-if="detail.reply" class="detail-block">
          <h4 class="detail-block-title">回复内容</h4>
          <div class="fe-prose">{{ detail.reply }}</div>
        </div>

        <div
          v-if="btnAuth('discussgoumaixinxi', '修改') || btnAuth('discussgoumaixinxi', '删除') || btnAuth('discussgoumaixinxi', '私聊')"
          class="fe-manage"
        >
          <el-button v-if="btnAuth('discussgoumaixinxi', '修改')" size="small" @click="editClick">修改</el-button>
          <el-button v-if="btnAuth('discussgoumaixinxi', '删除')" size="small" @click="delClick">删除</el-button>
          <el-button v-if="btnAuth('discussgoumaixinxi', '私聊')" size="small" @click="chatClick">联系TA</el-button>
        </div>
      </aside>
    </div>

    <div class="fe-panel detail-panel">
      <el-tabs v-model="activeName" class="detail-tabs">
        <el-tab-pane label="评论" name="second">
          <div class="tab-body">
            <el-form ref="formRef" class="comment-form" :model="form" :rules="rules" label-position="top">
              <el-form-item label="评论内容" prop="content">
                <editor v-model="form.content" class="editor" action="file/upload" />
              </el-form-item>
              <div class="comment-actions">
                <el-button type="primary" @click="submitForm">立即提交</el-button>
                <el-button @click="resetForm">重置</el-button>
              </div>
            </el-form>

            <div v-if="infoList.length" class="comment-list">
              <article
                v-for="item in infoList"
                :key="item.id"
                class="comment-item"
                @mouseenter="showIndex = item.id"
                @mouseleave="showIndex = -1"
              >
                <div class="comment-head">
                  <span class="comment-avatar">
                    <AppImage :src="item.avatarurl || touxiang" :alt="item.nickname" />
                  </span>
                  <span class="comment-name">{{ item.nickname }}</span>
                  <el-button
                    v-if="showIndex === item.id && userid === item.userid"
                    size="small"
                    class="comment-del"
                    @click="discussDel(item.id)"
                  >
                    删除
                  </el-button>
                </div>
                <div class="comment-content" v-html="item.content"></div>
                <div v-if="item.reply" class="comment-reply">
                  回复：<span v-html="item.reply"></span>
                </div>
              </article>
            </div>
            <div v-else class="fe-empty">
              <strong>还没有评论</strong>
              <span>快来发表第一条评论吧</span>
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
              />
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'
import touxiang from '@front/assets/touxiang.png'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const tablename = 'discussgoumaixinxi'
const breadcrumbItem = [{ name: '购买信息评论表' }]
const id = ref(route.query.id)
const detail = ref<any>({})
const activeName = ref('second')
const userid = localStorage.getItem('frontUserid')
const showIndex = ref(-1)
const infoList = ref<any[]>([])
const formRef = ref<FormInstance>()

const form = reactive<Record<string, any>>({
  content: '',
  userid: localStorage.getItem('frontUserid'),
  nickname: localStorage.getItem('username'),
  avatarurl: ''
})
const rules = {
  content: [{ required: true, message: '请输入内容', trigger: 'blur' }]
}

const total = ref(1)
const pageSize = ref(5)
const pageSizes = ref([10, 20, 30, 50])
const centerType = ref(!!route.query.centerType)

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) {
      detail.value = res.data.data
      getDiscussList(1)
    }
  })
}

function getDiscussList(page: number) {
  http.get('discussdiscussgoumaixinxi/list', { params: { page, limit: pageSize.value, refid: detail.value.id } }).then((res: any) => {
    if (res.data.code === 0) {
      infoList.value = res.data.data.list
      total.value = res.data.data.total
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function curChange(page: number) {
  getDiscussList(page)
}

function submitForm() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    form.refid = detail.value.id
    form.avatarurl = localStorage.getItem('frontHeadportrait') || ''
    http.post('discussdiscussgoumaixinxi/add', form).then((res: any) => {
      if (res.data.code === 0) {
        form.content = ''
        addDiscussNum(2)
        getDiscussList(1)
        ElMessage({ type: 'success', message: '评论成功!', duration: 1500 })
      }
    })
  })
}

function resetForm() {
  formRef.value!.resetFields()
}

function discussDel(did: number) {
  ElMessageBox.confirm('是否删除此评论？').then(() => {
    http.post('discussdiscussgoumaixinxi/delete', [did]).then((res: any) => {
      if (res.data && res.data.code === 0) {
        addDiscussNum(1)
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => getDiscussList(1) })
      }
    })
  })
}

function addDiscussNum(t: number) {
  if (t === 2) detail.value.discussnum++
  else if (t === 1) detail.value.discussnum = detail.value.discussnum ? detail.value.discussnum - 1 : 0
  http.post('discussgoumaixinxi/update', detail.value)
}

function backClick() {
  history.back()
}

function btnAuth(t: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(t, key)
  return proxy.isAuth(t, key)
}

function editClick() {
  router.push(`/index/discussgoumaixinxiAdd?type=edit&&id=${detail.value.id}`)
}

function chatClick() {
  // 旧工程预留入口
}

function delClick() {
  ElMessageBox.confirm('是否删除此购买信息评论表？').then(() => {
    http.post('discussgoumaixinxi/delete', [detail.value.id]).then((res: any) => {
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

.detail-block {
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid var(--fe-border);
}

.detail-block-title {
  margin-bottom: 8px;
  font-size: 13px;
  font-weight: 600;
  color: var(--fe-text-muted);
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

.comment-form {
  padding-bottom: 24px;
  margin-bottom: 8px;
  border-bottom: 1px solid var(--fe-border);
}

.comment-form :deep(.el-form-item__label) {
  padding-bottom: 6px;
  font-size: 13px;
  color: var(--fe-text-muted);
  line-height: 1.4;
}

.comment-actions {
  display: flex;
  gap: 12px;
}

.comment-item {
  padding: 20px 0;
  border-bottom: 1px solid var(--fe-border);
}

.comment-head {
  display: flex;
  align-items: center;
  gap: 10px;
}

.comment-avatar {
  display: block;
  flex: none;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  overflow: hidden;
  background: var(--fe-bg-sunken);
}

.comment-name {
  font-size: 15px;
  font-weight: 600;
  color: var(--fe-text);
}

.comment-del {
  margin-left: auto;
}

.comment-content {
  margin-top: 12px;
  font-size: 14px;
  line-height: 1.9;
  color: var(--fe-text-muted);
  word-break: break-word;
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
  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
