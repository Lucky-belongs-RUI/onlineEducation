<template>
  <div>
    <div class="breadcrumb-preview" :style="{ padding: '16px 20px', margin: '16px auto', borderRadius: '30px', background: '#fff', width: '86%' }">
      <el-breadcrumb separator="'" :style="{ fontSize: '16px', display: 'flex', justifyContent: 'flex-start' }">
        <el-breadcrumb-item to="/"><a>首页</a></el-breadcrumb-item>
        <el-breadcrumb-item to="/index/users"><a>{{ breadcrumbItem[0].name }}</a></el-breadcrumb-item>
        <el-breadcrumb-item><a href="javascript:void(0)">详情</a></el-breadcrumb-item>
      </el-breadcrumb>
    </div>

    <div :style="{ padding: '16px 20px', margin: '16px auto', borderRadius: '30px', background: '#fff', width: '86%' }">
      <el-button size="small" @click="backClick">返回</el-button>
    </div>

    <div class="detail-preview" :style="{ display: 'flex', flexWrap: 'wrap', padding: '0 7%', margin: '40px auto', width: '100%', justifyContent: 'space-between' }">
      <div class="attr" :style="{ display: 'flex', flexWrap: 'wrap', width: '40%', minHeight: '600px', padding: '10px 0 20px', background: '#fff', order: '1' }">
        <div class="info" :style="{ flex: 1, order: 2, width: '100%', background: '#fff' }">
          <div class="item" :style="{ display: 'flex', height: '50px', margin: '0 0 10px', padding: '0 40px 0 20px', alignItems: 'center' }" />
          <div class="item" :style="{ display: 'flex', margin: '0 0 4px', padding: '0 10px' }">
            <div class="lable" :style="{ width: 'auto', height: '40px', lineHeight: '40px', fontSize: '14px', color: '#000', textAlign: 'right' }">用户名</div>
            <div :style="{ flex: 1, padding: '8px 10px 0', fontSize: '14px', lineHeight: '24px', color: '#333' }">{{ detail.username }}</div>
          </div>
          <div class="item" :style="{ display: 'flex', margin: '0 0 4px', padding: '0 10px' }">
            <div class="lable" :style="{ width: 'auto', height: '40px', lineHeight: '40px', fontSize: '14px', color: '#000', textAlign: 'right' }">角色</div>
            <div :style="{ flex: 1, padding: '8px 10px 0', fontSize: '14px', lineHeight: '24px', color: '#333' }">{{ detail.role }}</div>
          </div>
          <div class="btn" :style="{ display: 'flex', flexWrap: 'wrap', width: '450px', padding: '10px 30px' }">
            <el-button v-if="btnAuth('users', '修改')" :style="{ height: '36px', borderRadius: '6px', background: '#1c6a6d', color: '#fff', border: '0' }" @click="editClick">修改</el-button>
            <el-button v-if="btnAuth('users', '删除')" :style="{ height: '36px', marginLeft: '10px', borderRadius: '6px', background: '#86be9c', color: '#fff', border: '0' }" @click="delClick">删除</el-button>
            <el-button v-if="btnAuth('users', '私聊') && detail.id != mid" :style="{ height: '36px', marginLeft: '10px', borderRadius: '6px', background: '#86be9c', color: '#fff', border: '0' }" @click="chatClick">联系TA</el-button>
          </div>
        </div>
      </div>

      <el-tabs class="detail" v-model="activeName" type="border-card" :style="{ width: '100%', margin: '20px auto 40px', order: 40 }" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { getCurrentInstance, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import http from '@front/utils/http'

const { proxy } = getCurrentInstance() as any
const route = useRoute()
const router = useRouter()

const tablename = 'users'
const breadcrumbItem = [{ name: '管理员' }]
const id = ref(route.query.id)
const detail = ref<any>({})
const activeName = ref('first')
const mid = localStorage.getItem('frontUserid')
const centerType = ref(!!route.query.centerType)

function init() {
  http.get(`${tablename}/detail/${id.value}`).then((res: any) => {
    if (res.data.code === 0) detail.value = res.data.data
  })
}

function backClick() {
  history.back()
}

function btnAuth(t: string, key: string) {
  if (centerType.value) return proxy.isBackAuth(t, key)
  return proxy.isAuth(t, key)
}

function editClick() {
  router.push(`/index/usersAdd?type=edit&&id=${detail.value.id}`)
}

function chatClick() {
  // 旧工程预留入口
}

function delClick() {
  ElMessageBox.confirm('是否删除此管理员？').then(() => {
    http.post('users/delete', [detail.value.id]).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({ type: 'success', message: '删除成功!', duration: 1500, onClose: () => history.back() })
      }
    })
  })
}

init()
</script>
