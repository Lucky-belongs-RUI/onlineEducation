<template>
  <div class="main-content">
    <template v-if="showFlag">
      <el-form class="center-form" inline :model="searchForm">
        <el-row v-if="!forumChild" class="search-row">
          <div class="search-field">
            <label class="item-label">帖子标题</label>
            <el-input v-model="searchForm.title" placeholder="帖子标题" clearable @keyup.enter="search()" />
          </div>
          <el-button type="success" @click="search()">搜索</el-button>
        </el-row>
        <el-row v-if="forumChild" class="search-row">
          <el-button type="success" @click="search()">返回</el-button>
        </el-row>

        <el-row class="actions">
          <el-button v-if="!forumChild && isAuth('forum', '新增')" type="success" @click="addOrUpdateHandler()">增加</el-button>
          <el-button v-if="isAuth('forum', '删除')" type="danger" :disabled="!dataListSelections.length" @click="deleteHandler()">删除</el-button>
        </el-row>
      </el-form>

      <div class="table-wrap">
        <el-table
          v-if="isAuth('forum', '查看')"
          v-loading="dataListLoading"
          :data="dataList"
          border
          @selection-change="selectionChangeHandler"
        >
          <el-table-column type="selection" align="center" width="50" />
          <el-table-column type="index" label="序号" width="50" />
          <el-table-column v-if="!forumChild" prop="title" label="帖子标题" />
          <el-table-column v-if="forumChild" prop="content" label="帖子内容">
            <template #default="scope">
              <span v-html="scope.row.content"></span>
            </template>
          </el-table-column>
          <el-table-column prop="username" label="用户名" />
          <el-table-column v-if="!forumChild" prop="isdone" label="状态" />
          <el-table-column v-if="!forumChild" prop="istop" label="是否置顶">
            <template #default="scope">
              <el-switch
                v-model="scope.row.istop"
                active-text="开"
                inactive-text="关"
                :active-value="1"
                :inactive-value="0"
                active-color="#ff0000"
                inactive-color="#0000ff"
                @change="(e: any) => istopChange(e, scope.row)"
              />
            </template>
          </el-table-column>
          <el-table-column v-if="!forumChild" prop="toptime" label="置顶时间" />
          <el-table-column width="300" label="操作">
            <template #default="scope">
              <el-button v-if="!forumChild && isAuth('forum', '查看')" type="success" @click="addOrUpdateHandler(scope.row.id, 'info')">详情</el-button>
              <el-button v-if="!forumChild && isAuth('forum', '修改')" type="success" @click="addOrUpdateHandler(scope.row.id)">更新</el-button>
              <el-button type="success" @click="search(scope.row.id, 'child')">查看评论</el-button>
              <el-button v-if="isAuth('forum', '删除')" type="primary" @click="deleteHandler(scope.row.id)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <el-pagination
        v-model:current-page="pageIndex"
        v-model:page-size="pageSize"
        :page-sizes="[10, 50, 100, 200]"
        :total="totalPage"
        background
        layout="total, prev, pager, next, sizes, jumper"
        prev-text="上一页"
        next-text="下一页"
        @size-change="sizeChangeHandle"
        @current-change="currentChangeHandle"
      />
    </template>

    <add-or-update v-if="addOrUpdateFlag" ref="addOrUpdateRef" @back="closeChild" @refresh="onChildRefresh" />
  </div>
</template>

<script setup lang="ts">
import { nextTick, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import AddOrUpdate from './add-or-update.vue'
import http from '@admin/utils/http'
import { isAuth } from '@admin/utils/utils'

const searchForm = reactive({ title: '' })
const forumChild = ref(false)
const dataList = ref<any[]>([])
const pageIndex = ref(1)
const pageSize = ref(10)
const totalPage = ref(0)
const dataListLoading = ref(false)
const dataListSelections = ref<any[]>([])
const showFlag = ref(true)
const addOrUpdateFlag = ref(false)
const addOrUpdateRef = ref<InstanceType<typeof AddOrUpdate>>()
let parentId: string | number = 0

function pad(n: number) {
  return n < 10 ? '0' + n : '' + n
}
function nowStr() {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}

function getDataList() {
  dataListLoading.value = true
  const params: Record<string, any> = {
    page: pageIndex.value,
    limit: pageSize.value,
    parentid: parentId,
    sort: 'id'
  }
  if (searchForm.title) params.title = '%' + searchForm.title + '%'
  http({ url: 'forum/page', method: 'get', params }).then(({ data }: any) => {
    if (data && data.code === 0) {
      dataList.value = data.data.list
      totalPage.value = data.data.total
    } else {
      dataList.value = []
      totalPage.value = 0
    }
    dataListLoading.value = false
  })
}

function search(id?: string | number, flag?: string) {
  if (id) {
    forumChild.value = true
    parentId = id
  } else {
    forumChild.value = false
    parentId = 0
  }
  pageIndex.value = 1
  getDataList()
}

function istopChange(e: any, row: any) {
  if (e === 1) {
    row.toptime = nowStr()
  } else {
    row.toptime = row.addtime
  }
  http({ url: 'forum/update', method: 'post', data: row })
}

function sizeChangeHandle(val: number) {
  pageSize.value = val
  pageIndex.value = 1
  getDataList()
}

function currentChangeHandle(val: number) {
  pageIndex.value = val
  getDataList()
}

function selectionChangeHandler(val: any[]) {
  dataListSelections.value = val
}

function addOrUpdateHandler(id?: string | number, type?: string) {
  showFlag.value = false
  addOrUpdateFlag.value = true
  if (id) nextTick(() => addOrUpdateRef.value?.init(id, type === 'info' ? 'info' : 'else'))
}

function deleteHandler(id?: string | number) {
  const ids = id ? [Number(id)] : dataListSelections.value.map((item) => Number(item.id))
  ElMessageBox.confirm(`确定进行[${id ? '删除' : '批量删除'}]操作?`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    http({ url: 'forum/delete', method: 'post', data: ids }).then(({ data }: any) => {
      if (data && data.code === 0) {
        ElMessage({ message: '操作成功', type: 'success', duration: 1500, onClose: () => search() })
      } else {
        ElMessage.error(data.msg)
      }
    })
  })
}

function closeChild() {
  showFlag.value = true
  addOrUpdateFlag.value = false
}

function onChildRefresh() {
  showFlag.value = true
  addOrUpdateFlag.value = false
  getDataList()
}

onMounted(getDataList)
</script>

<style lang="scss" scoped>
.main-content {
  padding: 20px 30px 30px;
  font-size: 16px;
  color: #666;
}
.search-row {
  display: block;
  width: 100%;
  text-align: left;
}
.search-field {
  display: inline-block;
  margin-right: 10px;
  .item-label {
    margin-right: 10px;
    font-weight: 500;
    line-height: 40px;
  }
}
.actions {
  display: flex;
  width: 100%;
  margin: 20px 0 5px;
}
.table-wrap {
  width: 100%;
  margin: 10px 0 0;
  background: rgba(255, 255, 255, 0.9);
}
.el-pagination {
  margin: 20px 0 0;
  text-align: left;
  font-weight: 500;
}
</style>
