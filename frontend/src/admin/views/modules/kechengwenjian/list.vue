<template>
  <div class="main-content">
    <template v-if="showFlag">
      <el-form class="center-form" inline :model="searchForm">
        <el-row class="search-row">
          <div class="search-field">
            <label class="item-label">课程名称</label>
            <el-input v-model="searchForm.kechengmingcheng" placeholder="课程名称" clearable @keyup.enter="search()" />
          </div>
          <el-button type="success" @click="search()">搜索</el-button>
        </el-row>

        <el-row class="actions">
          <el-button v-if="isAuth('kechengwenjian', '新增')" type="success" @click="addOrUpdateHandler()">增加</el-button>
          <el-button v-if="isAuth('kechengwenjian', '删除')" type="danger" :disabled="!dataListSelections.length" @click="deleteHandler()">删除</el-button>
        </el-row>
      </el-form>

      <div class="table-wrap">
        <el-table
          v-if="isAuth('kechengwenjian', '查看')"
          v-loading="dataListLoading"
          :data="dataList"
          border
          @selection-change="selectionChangeHandler"
        >
          <el-table-column type="selection" align="center" width="50" />
          <el-table-column type="index" label="序号" width="50" />
          <el-table-column prop="kechengmingcheng" label="课程名称" />
          <el-table-column prop="kechengfenlei" label="课程分类" />
          <el-table-column prop="kechengtupian" width="200" label="课程图片">
            <template #default="scope">
              <img v-if="scope.row.kechengtupian" :src="resolveUrl(scope.row.kechengtupian.split(',')[0])" width="96" height="54" style="object-fit: cover" />
              <div v-else>无图片</div>
            </template>
          </el-table-column>
          <el-table-column prop="wenjianxinxi" label="文件信息">
            <template #default="scope">
              <el-button v-if="scope.row.wenjianxinxi" link type="primary" size="small" @click="download(scope.row.wenjianxinxi)">下载</el-button>
              <span v-else>无</span>
            </template>
          </el-table-column>
          <el-table-column prop="zhanghao" label="账号" />
          <el-table-column prop="shouji" label="手机" />
          <el-table-column prop="xinxibeizhu" label="信息备注" />
          <el-table-column prop="fasongshijian" label="发送时间" />
          <el-table-column width="300" label="操作">
            <template #default="scope">
              <el-button v-if="isAuth('kechengwenjian', '查看')" type="success" @click="addOrUpdateHandler(scope.row.id, 'info')">详情</el-button>
              <el-button v-if="isAuth('kechengwenjian', '修改')" type="success" @click="addOrUpdateHandler(scope.row.id)">更新</el-button>
              <el-button v-if="isAuth('kechengwenjian', '删除')" type="primary" @click="deleteHandler(scope.row.id)">删除</el-button>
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
import base from '@admin/utils/base'
import { isAuth } from '@admin/utils/utils'

const searchForm = reactive({ kechengmingcheng: '' })
const dataList = ref<any[]>([])
const pageIndex = ref(1)
const pageSize = ref(10)
const totalPage = ref(0)
const dataListLoading = ref(false)
const dataListSelections = ref<any[]>([])
const showFlag = ref(true)
const addOrUpdateFlag = ref(false)
const addOrUpdateRef = ref<InstanceType<typeof AddOrUpdate>>()

function resolveUrl(url: string) {
  if (!url) return ''
  return url.startsWith('http') ? url : base.get().url + url
}

function download(file: string) {
  window.open(base.get().url + file)
}

function getDataList() {
  dataListLoading.value = true
  const params: Record<string, any> = {
    page: pageIndex.value,
    limit: pageSize.value,
    sort: 'fasongshijian',
    order: 'desc'
  }
  if (searchForm.kechengmingcheng) params.kechengmingcheng = '%' + searchForm.kechengmingcheng + '%'
  http({ url: 'kechengwenjian/page', method: 'get', params }).then(({ data }: any) => {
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
    http({ url: 'kechengwenjian/delete', method: 'post', data: ids }).then(({ data }: any) => {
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
