<template>
  <div>
    <div class="breadcrumb-preview" :style="{ padding: '16px 20px', margin: '16px auto', borderRadius: '30px', background: '#fff', width: '86%' }">
      <el-breadcrumb separator="'" :style="{ fontSize: '16px', display: 'flex', justifyContent: 'flex-start' }">
        <el-breadcrumb-item to="/"><a>首页</a></el-breadcrumb-item>
        <el-breadcrumb-item v-for="(item, index) in breadcrumbItem" :key="index"><a>{{ item.name }}</a></el-breadcrumb-item>
      </el-breadcrumb>
    </div>

    <div v-if="centerType" :style="{ padding: '16px 20px', margin: '16px auto', borderRadius: '30px', background: '#fff', width: '86%' }">
      <el-button size="small" @click="backClick">返回</el-button>
    </div>

    <div class="list-preview" :style="{ padding: '0 7%', background: '#fafafa', width: '100%' }">
      <el-form :inline="true" class="list-form-pv" :model="formSearch" :style="{ padding: '12px 6px', margin: '172px 0 0', float: 'right', borderRadius: '12px', background: '#fff', width: '380px' }">
        <el-form-item :style="{ width: '100%', margin: '0 0 10px' }">
          <div class="lable" :style="{ width: '120px', lineHeight: '42px', textAlign: 'right', display: 'inline-block' }">名称：</div>
          <el-input v-model="formSearch.name" placeholder="名称" clearable @keydown.enter="getList(1)" />
        </el-form-item>
        <el-button type="primary" :style="{ border: '0', borderRadius: '30px', background: '#1e3c4f', width: '100px', height: '36px' }" @click="getList(1)">查询</el-button>
        <el-button v-if="btnAuth('config', '新增')" type="primary" :style="{ border: '0', borderRadius: '30px', background: '#1c6a6d', width: '100px', height: '36px' }" @click="add('/index/configAdd')">添加</el-button>
      </el-form>

      <div class="select2" :style="{ width: '100%', padding: '10px 0', background: '#fff' }">
        <div v-for="(item, index) in selectOptionsList" :key="index" class="list" :style="{ padding: '0 20px', margin: '4px 0', borderWidth: '0 0 1px', borderStyle: 'dashed' }">
          <div :style="{ padding: '0 5px', textAlign: 'right', display: 'inline-block', lineHeight: '32px' }">{{ item.name }}：</div>
          <div :style="{ display: 'inline-block' }">
            <div class="item" :class="item.check === -1 ? 'active' : ''" @click="selectClick2(item, -1)">全部</div>
            <div v-for="(item1, index1) in item.list" :key="item1" class="item" :class="item.check === index1 ? 'active' : ''" @click="selectClick2(item, index1)">{{ item1 }}</div>
          </div>
        </div>
      </div>

      <div class="sort_view" :style="{ padding: '10px 20px', margin: '26px 0 0', borderRadius: '12px', float: 'left', textAlign: 'right', background: '#fff', width: 'calc(100% - 400px)' }">
        <el-button :style="{ border: '0', borderRadius: '4px', background: '#ededed' }" @click="sortClick('clicknum')">
          <span :style="{ color: '#333', lineHeight: '20px', fontSize: '14px' }">点击量</span>
        </el-button>
      </div>

      <div class="list list4" :style="{ minHeight: '900px', padding: '20px 0', width: 'calc(100% - 400px)', float: 'left' }">
        <div :style="{ display: 'flex', flexWrap: 'wrap', padding: '0 0 0 2%' }">
          <div v-for="(item, index) in dataList" :key="index" class="item" :style="{ width: '31.3%', margin: '0 2% 30px 0', position: 'relative', overflow: 'hidden', background: '#fff', height: '480px' }" @click.stop="toDetail(item)">
            <div class="content">
              <div :style="{ width: '48%', height: '100%', padding: '30% 10px 20px 0', lineHeight: '30px', textIndent: '2em', overflow: 'hidden', borderWidth: '0 1px 0 0', borderStyle: 'dashed' }">{{ item.url }}</div>
              <div class="info" :style="{ display: 'block', width: '48%', height: '100%', padding: '30% 0 0' }">
                <div v-if="item.price" :style="{ padding: '0 0 0 20px', lineHeight: '40px', fontSize: '14px', color: '#fff' }"><span style="font-size: 12px">￥</span>{{ item.price }}</div>
                <div :style="{ padding: '0 0 0 20px', lineHeight: '40px' }">{{ item.addtime }}</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <el-pagination
        id="pagination"
        background
        :pager-count="7"
        :page-size="pageSize"
        :page-sizes="pageSizes"
        prev-text="上一页"
        next-text="下一页"
        layout="prev, pager, next"
        :total="total"
        :style="{ padding: '5px 0', margin: '20px auto', textAlign: 'left', width: '100%', clear: 'both', lineHeight: '40px', height: '40px' }"
        @current-change="curChange"
        @size-change="sizeChange"
      />
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import http from '@front/utils/http'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const centerType = ref(!!route.query.centerType)
const breadcrumbItem = [{ name: '轮播图管理' }]
const selectOptionsList = ref<any[]>([])
const formSearch = reactive({ name: '' })
const dataList = ref<any[]>([])
const total = ref(1)
const pageSize = ref(9)
const pageSizes = ref([10, 20, 30, 50])
const sortType = ref('id')
const sortOrder = ref('desc')

function selectClick2(row: any, index: number) {
  row.check = index
  if (index === -1) formSearch[row.tableName] = ''
  else formSearch[row.tableName] = row.list[index]
  getList()
}

function add(path: string) {
  const query: Record<string, any> = {}
  if (centerType.value) query.centerType = 1
  router.push({ path, query })
}

function getList(page = 1) {
  const params: Record<string, any> = { page, limit: pageSize.value }
  if (formSearch.name) params.name = '%' + formSearch.name + '%'
  if (sortType.value) params.sort = sortType.value
  if (sortOrder.value) params.order = sortOrder.value
  http.get(`config/${centerType.value ? 'page' : 'list'}`, { params }).then((res: any) => {
    if (res.data.code === 0) {
      dataList.value = res.data.data.list
      total.value = Number(res.data.data.total)
      pageSize.value = Number(res.data.data.pageSize)
      pageSizes.value = [pageSize.value, pageSize.value * 2, pageSize.value * 3, pageSize.value * 5]
    }
  })
}

function sortClick(t: string) {
  if (sortType.value === t) {
    sortOrder.value = sortOrder.value === 'desc' ? 'asc' : 'desc'
  } else {
    sortType.value = t
    sortOrder.value = 'desc'
  }
  getList(1)
}

function curChange(page: number) {
  getList(page)
}

function sizeChange(size: number) {
  pageSize.value = size
  getList(1)
}

function toDetail(item: any) {
  const query: Record<string, any> = { id: item.id }
  if (centerType.value) query.centerType = 1
  router.push({ path: '/index/configDetail', query })
}

function btnAuth(tableName: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(tableName, key)
  return proxy.isAuth(tableName, key)
}

function backClick() {
  router.push('/index/center')
}

getList(1)
</script>

<style lang="scss" scoped>
.list4 .item .content {
  position: absolute;
  left: 0;
  bottom: -100%;
  display: flex;
  width: 100%;
  height: 100%;
  padding: 20px;
  color: #fff;
  background: rgba(142, 157, 167, 0.9);
  transition: 0.3s;
}
.list4 .item:hover .content {
  bottom: 0;
}
.select2 .item {
  display: inline-block;
  padding: 0 5px;
  line-height: 32px;
  color: #666;
}
.select2 .item.active {
  color: #275bb2;
}
</style>
