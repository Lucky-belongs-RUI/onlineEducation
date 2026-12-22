<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head forum-head">
      <el-button type="primary" @click="toForumAdd">发布帖子</el-button>
    </div>

    <div class="fe-filter">
      <span class="fe-filter-label">帖子标题</span>
      <el-input
        v-model="title"
        placeholder="输入标题后回车搜索"
        clearable
        class="filter-input"
        @keydown.enter="getForumList(1)"
        @clear="getForumList(1)"
      />
      <div class="fe-search">
        <el-button type="primary" @click="getForumList(1)">搜索</el-button>
      </div>
    </div>

    <div class="fe-panel forum-panel">
      <template v-if="forumList.length">
        <article
          v-for="item in forumList"
          :key="item.id"
          class="fe-post forum-post"
          @click="toForumDetail(item)"
        >
          <div class="fe-post-head">
            <span>{{ item.username || '匿名用户' }}</span>
            <span v-if="item.addtime">{{ item.addtime }}</span>
          </div>
          <h2 class="fe-post-title">{{ item.title }}</h2>
          <p v-if="item.content" class="fe-post-desc">{{ plain(item.content) }}</p>
          <div class="fe-post-foot">
            <span>查看详情</span>
          </div>
        </article>
      </template>
      <div v-else class="fe-empty forum-empty">
        <strong>暂无帖子</strong>
        <span>成为第一个发起讨论的人吧</span>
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
import http from '@front/utils/http'

const router = useRouter()
const title = ref('')

function plain(html: string) {
  const text = (html || '').replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim()
  return text.length > 120 ? text.slice(0, 120) + '…' : text
}
const forumList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(10)
const pageSizes = ref([10, 20, 30, 50])

function getForumList(page: number) {
  const params: Record<string, any> = {
    page, limit: pageSize.value, isdone: '开放',
    sort: 'istop,toptime', order: 'desc,desc'
  }
  if (title.value) params.title = '%' + title.value + '%'
  http.get('forum/flist', { params }).then((res: any) => {
    if (res.data.code === 0) {
      forumList.value = res.data.data.list
      total.value = res.data.data.total
      pageSize.value = res.data.data.pageSize
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function curChange(page: number) {
  getForumList(page)
}

function toForumAdd() {
  router.push('/index/forumAdd')
}

function toForumDetail(item: any) {
  router.push({ path: '/index/forumDetail', query: { id: item.id } })
}

getForumList(1)
</script>

<style lang="scss" scoped>
.forum-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.filter-input {
  max-width: 320px;
}

.forum-panel {
  margin-top: 16px;
  padding: 0 24px;
}

.forum-post:first-child {
  border-top: 0;
}

.forum-empty {
  border: 0;
}

@media (max-width: 720px) {
  .forum-head {
    flex-direction: column;
    align-items: flex-start;
  }

  .filter-input {
    max-width: 100%;
  }
}
</style>
