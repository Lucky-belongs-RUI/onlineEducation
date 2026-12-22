<template>
  <div class="main-content">
    <template v-if="showFlag">
      <el-form class="center-form" inline :model="searchForm">
        <el-row class="search-row">
          <div class="search-field">
            <label class="item-label">课程名称</label>
            <el-input v-model="searchForm.kechengmingcheng" placeholder="课程名称" clearable @keyup.enter="search()" />
          </div>
          <div class="search-field">
            <label class="item-label">购买时间</label>
            <el-date-picker v-model="searchForm.goumaishijianstart" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" placeholder="购买时间起始" />
            至
            <el-date-picker v-model="searchForm.goumaishijianend" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" placeholder="购买时间结束" />
          </div>
          <div class="search-field">
            <label class="item-label">是否支付</label>
            <el-select v-model="searchForm.ispay" clearable placeholder="是否支付">
              <el-option v-for="(item, index) in isPayOptions" :key="index" :label="item" :value="item" />
            </el-select>
          </div>
          <el-button type="success" @click="search()">搜索</el-button>
        </el-row>

        <el-row class="actions">
          <el-button v-if="isAuth('goumaixinxi', '新增')" type="success" @click="addOrUpdateHandler()">增加</el-button>
          <el-button v-if="isAuth('goumaixinxi', '删除')" type="danger" :disabled="!dataListSelections.length" @click="deleteHandler()">删除</el-button>
          <el-button v-if="isAuth('goumaixinxi', '支付')" type="success" :disabled="!dataListSelections.length" @click="payBatch()">批量支付</el-button>
        </el-row>
      </el-form>

      <div class="table-wrap">
        <el-table
          v-if="isAuth('goumaixinxi', '查看')"
          v-loading="dataListLoading"
          :data="dataList"
          border
          @selection-change="selectionChangeHandler"
        >
          <el-table-column type="selection" align="center" width="50" />
          <el-table-column type="index" label="序号" width="50" />
          <el-table-column prop="kechengmingcheng" label="课程名称" />
          <el-table-column label="课程类型" width="100">
            <template #default="scope">
              <span :class="['order-type', { 'is-offline': scope.row.crosstable === 'xianxiakecheng' }]">
                {{ scope.row.crosstable === 'xianxiakecheng' ? '线下课' : '线上课' }}
              </span>
            </template>
          </el-table-column>
          <el-table-column prop="kechengfenlei" label="课程分类" />
          <el-table-column prop="kechengtupian" width="200" label="课程图片">
            <template #default="scope">
              <img v-if="scope.row.kechengtupian" :src="resolveUrl(scope.row.kechengtupian.split(',')[0])" width="96" height="54" style="object-fit: cover" />
              <div v-else>无图片</div>
            </template>
          </el-table-column>
          <el-table-column prop="goumaishijian" label="购买时间" />
          <el-table-column prop="kechengjiage" label="课程价格" />
          <el-table-column prop="zhanghao" label="账号" />
          <el-table-column prop="shouji" label="手机" />
          <el-table-column prop="ispay" label="是否支付">
            <template #default="scope">
              <span style="margin-right: 10px" :class="{ 'pay-canceled': scope.row.ispay === '已取消' }">
                {{ scope.row.ispay === '已支付' ? '已支付' : scope.row.ispay === '已取消' ? '已取消' : '未支付' }}
              </span>
              <el-button
                v-if="scope.row.ispay !== '已支付' && scope.row.ispay !== '已取消' && isAuth('goumaixinxi', '支付')"
                link
                type="primary"
                size="small"
                @click="payHandler(scope.row)"
              >
                支付
              </el-button>
            </template>
          </el-table-column>
          <el-table-column prop="discussnum" label="评论数" />
          <el-table-column width="320" label="操作">
            <template #default="scope">
              <el-button v-if="isAuth('goumaixinxi', '查看')" type="success" @click="addOrUpdateHandler(scope.row.id, 'info')">详情</el-button>
              <el-button v-if="isAuth('goumaixinxi', '发送文件')" type="success" @click="wenjianCrossHandler(scope.row)">发送文件</el-button>
              <el-button v-if="isAuth('goumaixinxi', '修改')" type="success" @click="addOrUpdateHandler(scope.row.id)">更新</el-button>
              <el-button v-if="isAuth('goumaixinxi', '查看评论')" type="success" @click="disscussListHandler(scope.row.id)">查看评论</el-button>
              <el-button v-if="isAuth('goumaixinxi', '删除')" type="primary" @click="deleteHandler(scope.row.id)">删除</el-button>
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
    <kechengwenjian-add-or-update v-if="wenjianCrossFlag" ref="wenjianCrossRef" @back="closeCross" @refresh="onCrossRefresh" />
  </div>
</template>

<script setup lang="ts">
import { nextTick, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import AddOrUpdate from './add-or-update.vue'
import KechengwenjianAddOrUpdate from '../kechengwenjian/add-or-update.vue'
import http from '@admin/utils/http'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'
import { isAuth } from '@admin/utils/utils'

const router = useRouter()

const searchForm = reactive({
  kechengmingcheng: '',
  goumaishijianstart: '',
  goumaishijianend: '',
  ispay: ''
})
const isPayOptions = ['已支付', '未支付']
const dataList = ref<any[]>([])
const pageIndex = ref(1)
const pageSize = ref(10)
const totalPage = ref(0)
const dataListLoading = ref(false)
const dataListSelections = ref<any[]>([])
const showFlag = ref(true)
const addOrUpdateFlag = ref(false)
const addOrUpdateRef = ref<InstanceType<typeof AddOrUpdate>>()
const wenjianCrossFlag = ref(false)
const wenjianCrossRef = ref<InstanceType<typeof KechengwenjianAddOrUpdate>>()

function resolveUrl(url: string) {
  if (!url) return ''
  return url.startsWith('http') ? url : base.get().url + url
}

function getDataList() {
  dataListLoading.value = true
  const params: Record<string, any> = {
    page: pageIndex.value,
    limit: pageSize.value,
    sort: 'goumaishijian',
    order: 'desc'
  }
  if (searchForm.kechengmingcheng) params.kechengmingcheng = '%' + searchForm.kechengmingcheng + '%'
  if (searchForm.goumaishijianstart) params.goumaishijianstart = searchForm.goumaishijianstart
  if (searchForm.goumaishijianend) params.goumaishijianend = searchForm.goumaishijianend
  if (searchForm.ispay) params.ispay = searchForm.ispay
  http({ url: 'goumaixinxi/page', method: 'get', params }).then(({ data }: any) => {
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

function payHandler(row: any) {
  storage.set('paytable', 'goumaixinxi')
  storage.set('payObject', row)
  router.push('/pay')
}

function payBatch() {
  for (const item of dataListSelections.value) {
    if (item.ispay === '已支付') {
      ElMessage.error('所选订单存在已支付订单')
      return
    }
  }
  ElMessageBox.confirm('是否支付所选订单？').then(() => {
    const arr = JSON.parse(JSON.stringify(dataListSelections.value))
    arr.forEach((item: any) => {
      item.ispay = '已支付'
      http({ url: 'goumaixinxi/update', method: 'post', data: item })
    })
    ElMessage({ message: '支付成功', type: 'success', duration: 1500, onClose: () => getDataList() })
  })
}

function wenjianCrossHandler(row: any) {
  if (row.ispay !== '已支付') {
    ElMessage.success('请支付完成再操作')
    return
  }
  showFlag.value = false
  addOrUpdateFlag.value = false
  wenjianCrossFlag.value = true
  storage.set('crossObj', row)
  storage.set('crossTable', 'goumaixinxi')
  nextTick(() => wenjianCrossRef.value?.init(row.id, 'cross'))
}

function disscussListHandler(id: string | number) {
  router.push({ path: '/discussgoumaixinxi', query: { refid: String(id) } })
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
    http({ url: 'goumaixinxi/delete', method: 'post', data: ids }).then(({ data }: any) => {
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
function closeCross() {
  showFlag.value = true
  wenjianCrossFlag.value = false
}
function onChildRefresh() {
  showFlag.value = true
  addOrUpdateFlag.value = false
  getDataList()
}
function onCrossRefresh() {
  showFlag.value = true
  wenjianCrossFlag.value = false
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
.order-type {
  display: inline-block;
  padding: 1px 7px;
  font-size: 12px;
  color: #5d5d5d;
  background: #f2f2f2;
  border: 1px solid #e5e5e5;
}
.order-type.is-offline {
  color: #0b7a58;
  background: #eefaf5;
  border-color: #b9e8d6;
}
.pay-canceled {
  color: #8c8c8c;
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
