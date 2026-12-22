<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head my-head">
      <el-button @click="backClick">返回个人中心</el-button>
    </div>

    <div class="fe-panel my-panel">
      <template v-if="tableData.length">
        <article v-for="row in tableData" :key="row.id" class="fe-post my-post">
          <div class="fe-post-head">
            <span>{{ row.addtime }}</span>
          </div>
          <h2 class="fe-post-title">{{ row.title }}</h2>
          <div class="fe-post-foot my-post-foot">
            <el-button size="small" @click="handleEdit(row)">修改</el-button>
            <el-button size="small" type="danger" plain @click="handleDelete(row)">删除</el-button>
          </div>
        </article>
      </template>
      <div v-else class="fe-empty my-empty">
        <strong>还没有发布过帖子</strong>
        <span>去互动交流发布你的第一个帖子吧</span>
      </div>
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
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'

const router = useRouter()
const tableData = ref<any[]>([])
const total = ref(1)
const pageSize = ref(10)
const pageSizes = ref([10, 20, 30, 50])

function backClick() {
  router.push('/index/center')
}

function getMyForumList(page: number) {
  http.get('forum/page', {
    params: { page, limit: pageSize.value, parentid: 0, sort: 'istop,toptime', order: 'desc,desc' }
  }).then((res: any) => {
    if (res.data.code === 0) {
      tableData.value = res.data.data.list
      total.value = res.data.data.total
      pageSize.value = res.data.data.pageSize
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function curChange(page: number) {
  getMyForumList(page)
}

function handleEdit(row: any) {
  router.push({ path: '/index/forumAdd', query: { id: row.id } })
}

function handleDelete(row: any) {
  ElMessageBox.confirm('是否确认删除?', '提示', { type: 'warning' }).then(() => {
    http.post('forum/delete', [row.id]).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => getMyForumList(1) })
      }
    })
  })
}

getMyForumList(1)
</script>

<style lang="scss" scoped>
.my-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.my-panel {
  padding: 0 24px;
}

.my-post:first-child {
  border-top: 0;
}

.my-post {
  cursor: default;
}

.my-post-foot {
  gap: 10px;
  margin-top: 14px;
}

.my-empty {
  border: 0;
}

@media (max-width: 720px) {
  .my-head {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
