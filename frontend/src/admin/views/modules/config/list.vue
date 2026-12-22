<template>
  <div class="main-content">
    <template v-if="showFlag">
      <div class="table-wrap">
        <el-table
          v-if="isAuth('config', '查看')"
          v-loading="dataListLoading"
          :data="dataList"
          border
        >
          <el-table-column type="index" label="序号" width="50" />
          <el-table-column prop="name" label="名称" />
          <el-table-column prop="value" label="值" width="200">
            <template #default="scope">
              <img v-if="scope.row.value" :src="resolveUrl(scope.row.value.split(',')[0])" width="100" height="100" style="object-fit: cover" />
              <div v-else>无图片</div>
            </template>
          </el-table-column>
          <el-table-column width="300" label="操作">
            <template #default="scope">
              <el-button v-if="isAuth('config', '查看')" type="success" @click="addOrUpdateHandler(scope.row.id, 'info')">详情</el-button>
              <el-button v-if="isAuth('config', '修改')" type="success" @click="addOrUpdateHandler(scope.row.id)">更新</el-button>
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
import { nextTick, onMounted, ref } from 'vue'
import AddOrUpdate from './add-or-update.vue'
import http from '@admin/utils/http'
import base from '@admin/utils/base'
import { isAuth } from '@admin/utils/utils'

const dataList = ref<any[]>([])
const pageIndex = ref(1)
const pageSize = ref(10)
const totalPage = ref(0)
const dataListLoading = ref(false)
const showFlag = ref(true)
const addOrUpdateFlag = ref(false)
const addOrUpdateRef = ref<InstanceType<typeof AddOrUpdate>>()

function resolveUrl(url: string) {
  if (!url) return ''
  return url.startsWith('http') ? url : base.get().url + url
}

function getDataList() {
  dataListLoading.value = true
  const params = { page: pageIndex.value, limit: pageSize.value, sort: 'id', order: 'desc', name: '%picture%' }
  http({ url: 'config/page', method: 'get', params }).then(({ data }: any) => {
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

function sizeChangeHandle(val: number) {
  pageSize.value = val
  pageIndex.value = 1
  getDataList()
}

function currentChangeHandle(val: number) {
  pageIndex.value = val
  getDataList()
}

function addOrUpdateHandler(id?: string | number, type?: string) {
  showFlag.value = false
  addOrUpdateFlag.value = true
  if (id) nextTick(() => addOrUpdateRef.value?.init(id, type === 'info' ? 'info' : 'else'))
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
