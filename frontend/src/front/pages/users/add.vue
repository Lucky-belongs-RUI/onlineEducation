<template>
  <div :style="{ width: '100%', padding: '30px 7% 40px', background: 'none' }">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="180px" :style="{ width: '100%', padding: '30px' }">
      <el-form-item class="fi" label="用户名" prop="username">
        <el-input v-model="ruleForm.username" placeholder="用户名" clearable :disabled="ro.username" />
      </el-form-item>
      <el-form-item class="fi" label="密码" prop="password">
        <el-input v-model="ruleForm.password" placeholder="密码" clearable :disabled="ro.password" />
      </el-form-item>
      <el-form-item class="fi" label="角色" prop="role">
        <el-input v-model="ruleForm.role" placeholder="角色" clearable :disabled="ro.role" />
      </el-form-item>

      <el-form-item :style="{ padding: '0', margin: '0' }">
        <el-button type="primary" :style="{ width: '128px', height: '36px', borderRadius: '6px', background: '#1e3c4f', border: '0' }" @click="onSubmit">提交</el-button>
        <el-button :style="{ width: '128px', height: '40px', marginLeft: '20px', borderRadius: '6px', border: '1px solid #1e3c4f', color: '#1e3c4f' }" @click="back">返回</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { type FormInstance } from 'element-plus'
import http from '@front/utils/http'

const route = useRoute()
const router = useRouter()

const ruleForm = reactive<Record<string, any>>({ username: '', password: '', role: '' })
const ro = reactive({ username: false, password: false, role: false })
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)

const rules = {
  username: [{ required: true, message: '用户名不能为空', trigger: 'blur' }],
  password: [{ required: true, message: '密码不能为空', trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'username') { ruleForm.username = obj[o]; ro.username = true }
      if (o === 'password') { ruleForm.password = obj[o]; ro.password = true }
      if (o === 'role') { ruleForm.role = obj[o]; ro.role = true }
    }
  } else if (t === 'edit') {
    info()
  }
  if (localStorage.getItem('raffleType')) {
    localStorage.removeItem('raffleType')
    setTimeout(onSubmit, 300)
  }
}

function info() {
  http.get(`users/detail/${route.query.id}`).then((res: any) => {
    if (res.data.code === 0) Object.assign(ruleForm, res.data.data)
  })
}

function onSubmit() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    let crossuserid: number | undefined
    let crossrefid: number | undefined
    let crossoptnum: string | undefined

    if (type.value === 'cross') {
      const statusColumnName = localStorage.getItem('statusColumnName')
      const statusColumnValue = localStorage.getItem('statusColumnValue')
      if (statusColumnName) {
        const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
        if (!statusColumnName.startsWith('[')) {
          for (const o in obj) {
            if (o === statusColumnName) obj[o] = statusColumnValue
          }
          const table = localStorage.getItem('crossTable')
          http.post(table + '/update', obj)
        } else {
          crossuserid = Number(localStorage.getItem('frontUserid'))
          crossrefid = obj.id
          crossoptnum = statusColumnName.replace(/\[/, '').replace(/\]/, '')
        }
      }
    }

    if (crossrefid && crossuserid) {
      ruleForm.crossuserid = crossuserid
      ruleForm.crossrefid = crossrefid
      http.get('users/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
        if (res.data.data.total >= Number(crossoptnum)) return
        doSubmit()
      })
    } else {
      doSubmit()
    }
  })
}

function doSubmit() {
  const url = ruleForm.id ? 'update' : centerType.value ? 'save' : 'add'
  http.post(`users/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) router.go(-1)
  })
}

function back() {
  router.go(-1)
}

init((route.query.type as string) || '')
</script>
