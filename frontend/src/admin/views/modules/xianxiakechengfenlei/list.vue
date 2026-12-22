<template>
  <div class="main-content">
    <template v-if="showFlag">
      <el-form class="center-form" inline :model="searchForm">
        <el-row class="search-row">
          <div class="search-field">
            <label class="item-label">分类名称</label>
            <el-input v-model="searchForm.kechengfenlei" placeholder="分类名称" clearable @keyup.enter="search()" />
          </div>
          <el-button type="success" @click="search()">搜索</el-button>
        </el-row>

        <el-row class="actions">
          <el-button v-if="isAuth('xianxiakechengfenlei', '新增')" type="success" @click="addOrUpdateHandler()">增加</el-button>
          <el-button
            v-if="isAuth('xianxiakechengfenlei', '删除')"
            type="danger"
            :disabled="!dataListSelections.length"
            @click="deleteHandler()"
          >
            删除
          </el-button>
          <el-button v-if="isAuth('xianxiakechengfenlei', '新增')" :loading="syncLoading" @click="syncHandler()">
            同步线上课分类
          </el-button>
        </el-row>

        <p class="tips-line">
          线下课程分类单独维护，课程表单的分类下拉来自这里；点「同步线上课分类」可把线上课程分类复制过来（已存在的不会重复添加）。
        </p>
      </el-form>

      <div class="table-wrap">
        <el-table
          v-if="isAuth('xianxiakechengfenlei', '查看')"
          v-loading="dataListLoading"
          :data="dataList"
          border
          @selection-change="selectionChangeHandler"
        >
          <el-table-column type="selection" align="center" width="50" />
          <el-table-column type="index" label="序号" width="60" />
          <el-table-column prop="kechengfenlei" label="分类名称" min-width="220" show-overflow-tooltip />
          <el-table-column prop="addtime" label="创建时间" width="200" />
          <el-table-column width="220" label="操作" fixed="right" class-name="op-cell">
            <template #default="scope">
              <el-button
                v-if="isAuth('xianxiakechengfenlei', '修改')"
                type="success"
                size="small"
                @click="addOrUpdateHandler(scope.row.id)"
              >
                更新
              </el-button>
              <el-button
                v-if="isAuth('xianxiakechengfenlei', '删除')"
                type="primary"
                size="small"
                @click="deleteHandler(scope.row.id)"
              >
                删除
              </el-button>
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

const searchForm = reactive({ kechengfenlei: '' })
const dataList = ref<any[]>([])
const pageIndex = ref(1)
const pageSize = ref(10)
const totalPage = ref(0)
const dataListLoading = ref(false)
const dataListSelections = ref<any[]>([])
const showFlag = ref(true)
const addOrUpdateFlag = ref(false)
const syncLoading = ref(false)
const addOrUpdateRef = ref<InstanceType<typeof AddOrUpdate>>()

function getDataList() {
  dataListLoading.value = true
  const params: Record<string, any> = { page: pageIndex.value, limit: pageSize.value, sort: 'id', order: 'asc' }
  if (searchForm.kechengfenlei) params.kechengfenlei = '%' + searchForm.kechengfenlei + '%'
  http({ url: 'xianxiakechengfenlei/page', method: 'get', params })
    .then(({ data }: any) => {
      if (data && data.code === 0) {
        dataList.value = data.data.list
        totalPage.value = data.data.total
      } else {
        dataList.value = []
        totalPage.value = 0
      }
      dataListLoading.value = false
    })
    .catch(() => {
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

function addOrUpdateHandler(id?: string | number) {
  showFlag.value = false
  addOrUpdateFlag.value = true
  if (id) nextTick(() => addOrUpdateRef.value?.init(id))
  else nextTick(() => addOrUpdateRef.value?.init())
}

function deleteHandler(id?: string | number) {
  const ids = id ? [Number(id)] : dataListSelections.value.map((item) => Number(item.id))
  ElMessageBox.confirm(`确定进行[${id ? '删除' : '批量删除'}]操作?`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    http({ url: 'xianxiakechengfenlei/delete', method: 'post', data: ids }).then(({ data }: any) => {
      if (data && data.code === 0) {
        ElMessage({ message: '操作成功', type: 'success', duration: 1500, onClose: () => search() })
      } else {
        ElMessage.error(data.msg)
      }
    })
  })
}

function syncHandler() {
  syncLoading.value = true
  http({ url: 'xianxiakechengfenlei/sync', method: 'post' })
    .then(({ data }: any) => {
      syncLoading.value = false
      if (data && data.code === 0) {
        ElMessage.success(data.msg || '同步完成')
        search()
      } else {
        ElMessage.error(data.msg || '同步失败')
      }
    })
    .catch(() => {
      syncLoading.value = false
      ElMessage.error('同步失败')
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

onMounted(() => {
  getDataList()
})
</script>

<style lang="scss" scoped>
.main-content {
  padding: 20px 30px 30px;
  font-size: 14px;
  color: #5d5d5d;
}
.search-row {
  display: flex;
  flex-wrap: wrap;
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
  flex-wrap: wrap;
  gap: 10px;
  width: 100%;
  margin: 20px 0 5px;
}
.tips-line {
  width: 100%;
  margin: 12px 0 0;
  font-size: 12.5px;
  line-height: 1.7;
  color: #8c8c8c;
  text-align: left;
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
:deep(.op-cell) .cell {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  padding: 0 8px;

  .el-button {
    margin: 0;
    padding: 5px 9px;
  }
  .el-button + .el-button {
    margin: 0;
  }
}
</style>
