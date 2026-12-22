<template>
  <div :style="{ width: '100%', padding: '30px 7% 40px', background: 'none' }">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="180px" :style="{ width: '100%', padding: '30px' }">
      <el-form-item class="fi" label="名称" prop="name">
        <el-input v-model="ruleForm.name" placeholder="名称" clearable :disabled="ro.name" />
      </el-form-item>

      <el-form-item v-if="!ro.value" class="fi" label="值" prop="value">
        <file-upload tip="点击上传值" action="file/upload" :limit="3" :multiple="true" :fileUrls="ruleForm.value || ''" @change="valueUploadChange" />
      </el-form-item>
      <el-form-item v-else class="fi" label="值" prop="value">
        <img :src="ruleForm.value.split(',')[0]" width="100" height="100" style="margin-right: 20px" />
      </el-form-item>

      <el-form-item class="fi" label="url" prop="url">
        <el-input v-model="ruleForm.url" type="textarea" :rows="8" placeholder="url" :disabled="ro.url" />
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
import config from '@front/config'

const route = useRoute()
const router = useRouter()

const ruleForm = reactive<Record<string, any>>({ name: '', value: '', url: '' })
const ro = reactive({ name: false, value: false, url: false })
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)

const rules = {
  name: [{ required: true, message: '名称不能为空', trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'name') { ruleForm.name = obj[o]; ro.name = true }
      if (o === 'value') { ruleForm.value = obj[o].split(',')[0]; ro.value = true }
      if (o === 'url') { ruleForm.url = obj[o]; ro.url = true }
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
  http.get(`config/detail/${route.query.id}`).then((res: any) => {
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
      http.get('config/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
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
  http.post(`config/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) router.go(-1)
  })
}

function back() {
  router.go(-1)
}

function valueUploadChange(fileUrls: string) {
  ruleForm.value = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

init((route.query.type as string) || '')
</script>
