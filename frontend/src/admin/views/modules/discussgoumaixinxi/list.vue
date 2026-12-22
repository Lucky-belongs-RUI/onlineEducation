<template>
  <div class="main-content">
    <template v-if="showFlag">
      <el-form class="center-form" inline :model="searchForm">
        <el-row class="search-row">
          <div class="search-field">
            <label class="item-label">用户名</label>
            <el-input v-model="searchForm.nickname" placeholder="用户名" clearable @keyup.enter="search()" />
          </div>
          <div class="search-field">
            <label class="item-label">评论内容</label>
            <el-input v-model="searchForm.content" placeholder="评论内容" clearable @keyup.enter="search()" />
          </div>
          <el-button type="success" @click="search()">搜索</el-button>
        </el-row>
        <el-row class="search-row">
          <el-button type="success" @click="backClick()">返回</el-button>
        </el-row>

        <el-row class="actions">
          <el-button v-if="isAuth('discussgoumaixinxi', '新增')" type="success" @click="addOrUpdateHandler()">增加</el-button>
          <el-button v-if="isAuth('discussgoumaixinxi', '删除')" type="danger" :disabled="!dataListSelections.length" @click="deleteHandler()">删除</el-button>
        </el-row>
      </el-form>

      <div class="table-wrap">
        <el-table
          v-loading="dataListLoading"
          :data="dataList"
          border
          @selection-change="selectionChangeHandler"
        >
          <el-table-column type="selection" align="center" width="50" />
          <el-table-column type="index" label="序号" width="50" />
          <el-table-column prop="nickname" label="用户名" />
          <el-table-column prop="content" label="评论内容">
            <template #default="scope">
              <span v-html="scope.row.content"></span>
            </template>
          </el-table-column>
          <el-table-column prop="reply" label="回复内容">
            <template #default="scope">
              <span v-html="scope.row.reply"></span>
            </template>
          </el-table-column>
          <el-table-column width="300" label="操作">
            <template #default="scope">
              <el-button v-if="isAuth('discussgoumaixinxi', '修改')" type="success" @click="addOrUpdateHandler(scope.row.id)">更新</el-button>
              <el-button type="success" @click="addOrUpdateHandler(scope.row.id)">回复</el-button>
              <el-button type="primary" @click="deleteHandler(scope.row.id)">删除</el-button>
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
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import AddOrUpdate from './add-or-update.vue'
import http from '@admin/utils/http'
import { isAuth } from '@admin/utils/utils'

const route = useRoute()

const searchForm = reactive({ nickname: '', content: '' })
const dataList = ref<any[]>([])
const pageIndex = ref(1)
const pageSize = ref(10)
const totalPage = ref(0)
const dataListLoading = ref(false)
const dataListSelections = ref<any[]>([])
const showFlag = ref(true)
const addOrUpdateFlag = ref(false)
const addOrUpdateRef = ref<InstanceType<typeof AddOrUpdate>>()

function getDataList() {
  dataListLoading.value = true
  const params: Record<string, any> = {
    page: pageIndex.value,
    limit: pageSize.value,
    sort: 'id',
    order: 'desc',
    refid: route.query.refid
  }
  if (searchForm.nickname) params.nickname = '%' + searchForm.nickname + '%'
  if (searchForm.content) params.content = '%' + searchForm.content + '%'
  http({ url: 'discussgoumaixinxi/page', method: 'get', params }).then(({ data }: any) => {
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

function search() {
  pageIndex.value = 1
  getDataList()
}

function backClick() {
  history.back()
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

function addOrUpdateHandler(id?: string | number) {
  showFlag.value = false
  addOrUpdateFlag.value = true
  if (id) nextTick(() => addOrUpdateRef.value?.init(id, 'else'))
}

function deleteHandler(id?: string | number) {
  const ids = id ? [Number(id)] : dataListSelections.value.map((item) => Number(item.id))
  ElMessageBox.confirm(`确定进行[${id ? '删除' : '批量删除'}]操作?`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    http({ url: 'discussgoumaixinxi/delete', method: 'post', data: ids }).then(({ data }: any) => {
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
  display: flex;
  align-items: center;
  width: 100%;
  text-align: left;
}
.search-field {
  display: inline-flex;
  align-items: center;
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
