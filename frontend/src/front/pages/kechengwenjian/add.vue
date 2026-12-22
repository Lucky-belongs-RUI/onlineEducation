<template>
  <div :style="{ width: '100%', padding: '30px 7% 40px', background: 'none' }">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="180px" :style="{ width: '100%', padding: '30px' }">
      <el-form-item class="fi" label="课程名称" prop="kechengmingcheng">
        <el-input v-model="ruleForm.kechengmingcheng" placeholder="课程名称" clearable :disabled="ro.kechengmingcheng" />
      </el-form-item>
      <el-form-item class="fi" label="课程分类" prop="kechengfenlei">
        <el-input v-model="ruleForm.kechengfenlei" placeholder="课程分类" clearable :disabled="ro.kechengfenlei" />
      </el-form-item>
      <el-form-item v-if="type !== 'cross' || !ro.kechengtupian" class="fi" label="课程图片" prop="kechengtupian">
        <file-upload tip="点击上传课程图片" action="file/upload" :limit="3" :multiple="true" :fileUrls="ruleForm.kechengtupian || ''" @change="kechengtupianUploadChange" />
      </el-form-item>
      <el-form-item v-else class="fi upload" label="课程图片" prop="kechengtupian">
        <img v-if="ruleForm.kechengtupian.substring(0, 4) === 'http'" class="upload-img" style="margin-right: 20px" :src="ruleForm.kechengtupian.split(',')[0]" width="100" height="100" />
        <img v-else v-for="(item, index) in ruleForm.kechengtupian.split(',')" :key="index" class="upload-img" style="margin-right: 20px" :src="baseUrl + item" width="100" height="100" />
      </el-form-item>
      <el-form-item class="fi" label="文件信息" prop="wenjianxinxi">
        <file-upload tip="点击上传文件信息" action="file/upload" :limit="1" :type="3" :multiple="true" :fileUrls="ruleForm.wenjianxinxi || ''" @change="wenjianxinxiUploadChange" />
      </el-form-item>
      <el-form-item class="fi" label="账号" prop="zhanghao">
        <el-input v-model="ruleForm.zhanghao" placeholder="账号" clearable :disabled="ro.zhanghao" />
      </el-form-item>
      <el-form-item class="fi" label="手机" prop="shouji">
        <el-input v-model="ruleForm.shouji" placeholder="手机" clearable :disabled="ro.shouji" />
      </el-form-item>
      <el-form-item class="fi" label="信息备注" prop="xinxibeizhu">
        <el-input v-model="ruleForm.xinxibeizhu" placeholder="信息备注" clearable :disabled="ro.xinxibeizhu" />
      </el-form-item>
      <el-form-item class="fi" label="发送时间" prop="fasongshijian">
        <el-date-picker v-model="ruleForm.fasongshijian" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" placeholder="发送时间" :disabled="true || ro.fasongshijian" />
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
import { getCurDateTime } from '@front/utils/system'
import config from '@front/config'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl
const userTableName = localStorage.getItem('UserTableName')

const ruleForm = reactive<Record<string, any>>({
  kechengmingcheng: '', kechengfenlei: '', kechengtupian: '', wenjianxinxi: '',
  zhanghao: '', shouji: '', xinxibeizhu: '', fasongshijian: ''
})
const ro = reactive<Record<string, boolean>>({
  kechengmingcheng: false, kechengfenlei: false, kechengtupian: false, wenjianxinxi: false,
  zhanghao: false, shouji: false, xinxibeizhu: false, fasongshijian: false
})
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)
const rules = {}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'kechengtupian') {
        ruleForm.kechengtupian = obj[o].split(',')[0]
        ro.kechengtupian = true
      } else if (o in ro) {
        ruleForm[o] = obj[o]
        ro[o] = true
      }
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
  http.get(`kechengwenjian/detail/${route.query.id}`).then((res: any) => {
    if (res.data.code === 0) Object.assign(ruleForm, res.data.data)
  })
}

function onSubmit() {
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
    http.get('kechengwenjian/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
      if (res.data.data.total >= Number(crossoptnum)) {
        return
      }
      doSubmit()
    })
  } else {
    doSubmit()
  }
}

function doSubmit() {
  const url = ruleForm.id ? 'update' : centerType.value ? 'save' : 'add'
  http.post(`kechengwenjian/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) {
      router.go(-1)
    }
  })
}

function back() {
  router.go(-1)
}

function kechengtupianUploadChange(fileUrls: string) {
  ruleForm.kechengtupian = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

function wenjianxinxiUploadChange(fileUrls: string) {
  ruleForm.wenjianxinxi = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

init((route.query.type as string) || '')
ruleForm.fasongshijian = getCurDateTime()
</script>
