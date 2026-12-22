<template>
  <div class="fe-container fe-page">
    <div class="post-head">
      <div class="post-head-main">
        <h1 class="post-title">{{ detail.title }}</h1>
        <div class="post-meta">
          <span>发布人：{{ detail.username || '匿名用户' }}</span>
          <span v-if="detail.addtime">发布时间：{{ detail.addtime }}</span>
        </div>
      </div>
      <el-button size="small" @click="zanClick">{{ zanType ? '取消赞' : '点赞' }}（{{ allZan }}）</el-button>
    </div>

    <article class="fe-panel post-body">
      <div class="fe-prose" v-html="detail.content" />
    </article>

    <section class="fe-panel comment-panel">
      <div class="comment-head">
        <span class="comment-title">评论列表</span>
        <el-button type="primary" size="small" @click="addComment">点击评论</el-button>
      </div>

      <template v-if="commentList && commentList.length">
        <div
          v-for="item in commentList"
          :key="item.id"
          class="comment-item"
          @mouseenter="showIndex = item.id"
          @mouseleave="showIndex = -1"
        >
          <div class="comment-user">
            <span class="comment-avatar">
              <AppImage :src="item.avatarurl || touxiang" :alt="item.username" />
            </span>
            <span class="comment-name">{{ item.username || '匿名用户' }}</span>
          </div>

          <div class="comment-content" v-html="item.content" />

          <div class="comment-actions">
            <el-button
              v-if="showIndex === item.id && showIndex1 === -1"
              size="small"
              type="primary"
              @click="replyClick(item.id)"
            >
              回复
            </el-button>
            <el-button
              v-if="showIndex === item.id && userid === item.userid && showIndex1 === -1"
              size="small"
              @click="commentDel(item.id)"
            >
              删除
            </el-button>
          </div>

          <div v-if="item.childs && item.childs.length" class="comment-children">
            <div
              v-for="items in item.childs"
              :key="items.id"
              class="comment-reply"
              @mouseenter="showIndex1 = items.id"
              @mouseleave="showIndex1 = -1"
            >
              <div class="comment-user">
                <span class="comment-avatar">
                  <AppImage :src="items.avatarurl || touxiang" :alt="items.username" />
                </span>
                <span class="comment-name">{{ items.username || '匿名用户' }}</span>
              </div>
              <div class="comment-content" v-html="items.content" />
              <div class="comment-actions">
                <el-button
                  v-if="showIndex === item.id && userid === items.userid && showIndex1 === items.id"
                  size="small"
                  @click="commentDel(items.id)"
                >
                  删除
                </el-button>
              </div>
            </div>
          </div>
        </div>
      </template>

      <div v-else class="fe-empty comment-empty">
        <strong>还没有评论</strong>
        <span>来说说你的想法吧</span>
      </div>
    </section>

    <div class="post-back">
      <el-button @click="backClick">返回</el-button>
    </div>

    <el-dialog v-model="dialogFormVisible" title="添加评论">
      <el-form :model="form" :rules="rules" ref="formRef">
        <el-form-item label="评论" label-width="60px" prop="content">
          <editor v-model="form.content" class="editor" action="file/upload" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogFormVisible = false">取 消</el-button>
        <el-button type="primary" @click="addForum">确 定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'
import touxiang from '@front/assets/touxiang.png'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl
const id = ref(route.query.id)
const detail = ref<any>({})
const commentList = ref<any[]>([])
const dialogFormVisible = ref(false)
const formRef = ref<FormInstance>()
const userid = localStorage.getItem('frontUserid')
const form = reactive<Record<string, any>>({
  content: '', parentid: '', userid,
  username: localStorage.getItem('username'), avatarurl: ''
})
const rules = {
  content: [{ required: true, message: '请输入评论', trigger: 'blur' }]
}
const zanType = ref(false)
let zanForm: any = {}
const allZan = ref(0)
const showIndex = ref(-1)
const showIndex1 = ref(-1)

function backClick() {
  history.back()
}

function getDetail() {
  http.get(`forum/list/${id.value}`).then((res: any) => {
    if (res.data.code === 0) {
      const d = res.data.data
      d.content = d.content.replace(/img src/gi, 'img style="width:100%;" src')
      detail.value = d
      commentList.value = d.childs
      getZan()
      getAllZan()
    }
  })
}

function getZan() {
  http.get('storeup/list', {
    params: { page: 1, limit: 1, type: 21, userid, tablename: 'forum', refid: id.value }
  }).then((res: any) => {
    if (res.data && res.data.code === 0) {
      if (res.data.data.list.length) {
        zanType.value = true
        zanForm = res.data.data.list[0]
      } else {
        zanType.value = false
      }
    }
  })
}

function getAllZan() {
  http.get('storeup/list', {
    params: { page: 1, type: 21, tablename: 'forum', refid: id.value }
  }).then((res: any) => {
    if (res.data && res.data.code === 0) allZan.value = Number(res.data.data.total)
  })
}

function zanClick() {
  if (zanType.value) {
    http.post('storeup/delete', [zanForm.id]).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage.success('取消成功')
        getZan()
        getAllZan()
      }
    })
  } else {
    const data = {
      name: detail.value.title, picture: '1', refid: detail.value.id,
      type: 21, tablename: 'forum', userid
    }
    http.post('storeup/add', data).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage.success('点赞成功')
        getZan()
        getAllZan()
      }
    })
  }
}

function addComment() {
  form.parentid = detail.value.id
  dialogFormVisible.value = true
}

function replyClick(cid: string | number) {
  form.parentid = cid
  dialogFormVisible.value = true
}

function commentDel(cid: string | number) {
  ElMessageBox.confirm('是否删除此评论？').then(() => {
    http.post('forum/delete', [cid]).then((res: any) => {
      if (res.data && res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: getDetail })
      }
    })
  })
}

function addForum() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    form.avatarurl = localStorage.getItem('frontHeadportrait') || ''
    http.post('forum/add', form).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({
          type: 'success', message: '评论成功!', duration: 1500,
          onClose: () => {
            form.content = ''
            dialogFormVisible.value = false
            getDetail()
          }
        })
      }
    })
  })
}

getDetail()
</script>

<style lang="scss" scoped>
.post-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 24px;
  padding-bottom: 20px;
  border-bottom: 1px solid var(--fe-border);
}

.post-head-main {
  min-width: 0;
}

.post-title {
  font-size: 26px;
  font-weight: 650;
  line-height: 1.45;
  letter-spacing: -0.3px;
}

.post-meta {
  display: flex;
  flex-wrap: wrap;
  gap: 20px;
  margin-top: 12px;
  font-size: 13px;
  color: var(--fe-text-subtle);
}

.post-body {
  margin-top: 24px;
  padding: 32px;
}

.comment-panel {
  margin-top: 24px;
  padding: 0 24px 12px;
}

.comment-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 18px 0;
  border-bottom: 1px solid var(--fe-border);
}

.comment-title {
  font-size: 16px;
  font-weight: 600;
}

.comment-item {
  padding: 20px 0;
  border-bottom: 1px solid var(--fe-border);
}

.comment-item:last-child {
  border-bottom: 0;
}

.comment-user {
  display: flex;
  align-items: center;
  gap: 10px;
}

.comment-avatar {
  flex: none;
  width: 34px;
  height: 34px;
  border-radius: 50%;
  overflow: hidden;
  background: var(--fe-bg-sunken);
}

.comment-name {
  font-size: 14px;
  font-weight: 500;
  color: var(--fe-text);
}

.comment-content {
  margin-top: 10px;
  font-size: 14px;
  line-height: 1.8;
  color: var(--fe-text-muted);
  word-break: break-word;
}

.comment-content :deep(img) {
  max-width: 100%;
  height: auto;
}

.comment-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
  margin-top: 8px;
}

.comment-children {
  margin-top: 16px;
  padding-left: 20px;
  border-left: 2px solid var(--fe-border);
}

.comment-reply {
  padding: 14px 0;
  border-bottom: 1px solid var(--fe-border);
}

.comment-reply:last-child {
  border-bottom: 0;
}

.comment-empty {
  margin: 20px 0;
  border-width: 1px;
}

.post-back {
  margin-top: 24px;
}

.editor {
  width: 100%;
}

@media (max-width: 640px) {
  .post-head {
    flex-direction: column;
  }

  .post-body {
    padding: 20px;
  }

  .post-title {
    font-size: 21px;
  }
}
</style>
