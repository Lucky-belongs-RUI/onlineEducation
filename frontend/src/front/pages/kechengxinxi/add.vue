<template>
  <div :style="{ width: '100%', padding: '30px 7% 40px', background: 'none' }">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="180px" :style="{ width: '100%', padding: '30px' }">
      <el-form-item class="fi" label="课程名称" prop="kechengmingcheng">
        <el-input v-model="ruleForm.kechengmingcheng" placeholder="课程名称" clearable :disabled="ro.kechengmingcheng" />
      </el-form-item>
      <el-form-item class="fi" label="课程分类" prop="kechengfenlei">
        <el-select v-model="ruleForm.kechengfenlei" placeholder="请选择课程分类" :disabled="ro.kechengfenlei">
          <el-option v-for="(item, index) in kechengfenleiOptions" :key="index" :label="item" :value="item" />
        </el-select>
      </el-form-item>
      <el-form-item v-if="type !== 'cross' || !ro.kechengtupian" class="fi" label="课程图片" prop="kechengtupian">
        <file-upload tip="点击上传课程图片" action="file/upload" :limit="3" :multiple="true" :fileUrls="ruleForm.kechengtupian || ''" @change="kechengtupianUploadChange" />
      </el-form-item>
      <el-form-item v-else class="fi upload" label="课程图片" prop="kechengtupian">
        <img v-if="ruleForm.kechengtupian.substring(0, 4) === 'http'" class="upload-img" style="margin-right: 20px" :src="ruleForm.kechengtupian.split(',')[0]" width="100" height="100" />
        <img v-else v-for="(item, index) in ruleForm.kechengtupian.split(',')" :key="index" class="upload-img" style="margin-right: 20px" :src="baseUrl + item" width="100" height="100" />
      </el-form-item>
      <el-form-item v-if="type !== 'cross' || !ro.shipinjieshao" class="fi" label="视频介绍" prop="shipinjieshao">
        <file-upload tip="点击上传视频介绍" action="file/upload" :limit="1" :type="2" :multiple="true" :fileUrls="ruleForm.shipinjieshao || ''" @change="shipinjieshaoUploadChange" />
      </el-form-item>
      <el-form-item v-else class="fi upload" label="视频介绍" prop="shipinjieshao">
        <el-button v-if="ruleForm.shipinjieshao" type="success" @click="download(baseUrl + ruleForm.shipinjieshao)">预览</el-button>
        <el-button v-else disabled>暂无</el-button>
      </el-form-item>
      <el-form-item class="fi" label="课程价格" prop="kechengjiage">
        <el-input v-model.number="ruleForm.kechengjiage" placeholder="课程价格" clearable :disabled="ro.kechengjiage" />
      </el-form-item>
      <el-form-item class="fi" label="发布日期" prop="faburiqi">
        <el-date-picker v-model="ruleForm.faburiqi" type="date" format="YYYY 年 MM 月 dd 日" value-format="YYYY-MM-DD" placeholder="发布日期" :disabled="ro.faburiqi" />
      </el-form-item>
      <el-form-item class="fi" label="课程简介" prop="kechengjianjie">
        <el-input v-model="ruleForm.kechengjianjie" type="textarea" :rows="8" placeholder="课程简介" />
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
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import validate from '@front/utils/validate'
import { getCurDate } from '@front/utils/system'
import config from '@front/config'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl
const userTableName = localStorage.getItem('UserTableName')

const ruleForm = reactive<Record<string, any>>({
  kechengmingcheng: '', kechengfenlei: '', kechengtupian: '', shipinjieshao: '',
  kechengjiage: '', kechengjianjie: '', faburiqi: '', clicktime: '', storeupnum: ''
})
const ro = reactive<Record<string, boolean>>({
  kechengmingcheng: false, kechengfenlei: false, kechengtupian: false, shipinjieshao: false,
  kechengjiage: false, kechengjianjie: false, faburiqi: false, clicktime: false, storeupnum: false
})
const formRef = ref<FormInstance>()
const type = ref('')
const kechengfenleiOptions = ref<string[]>([])
const centerType = ref(!!route.query.centerType)

const rules = {
  kechengmingcheng: [{ required: true, message: '课程名称不能为空', trigger: 'blur' }],
  kechengfenlei: [{ required: true, message: '课程分类不能为空', trigger: 'blur' }],
  kechengjiage: [{ validator: validate.isIntNumer, trigger: 'blur' }],
  storeupnum: [{ validator: validate.isIntNumer, trigger: 'blur' }]
}

function download(file: string) {
  window.open(file)
}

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
  http.get('option/kechengfenlei/kechengfenlei').then((res: any) => {
    if (res.data.code === 0) kechengfenleiOptions.value = res.data.data
  })
  if (localStorage.getItem('raffleType')) {
    localStorage.removeItem('raffleType')
    setTimeout(onSubmit, 300)
  }
}

function info() {
  http.get(`kechengxinxi/detail/${route.query.id}`).then((res: any) => {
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
      http.get('kechengxinxi/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
        if (res.data.data.total >= Number(crossoptnum)) {
          ElMessage.error(localStorage.getItem('tips') || '')
          return
        }
        doSubmit()
      })
    } else {
      doSubmit()
    }
  })
}

function doSubmit() {
  const url = ruleForm.id ? 'update' : centerType.value ? 'save' : 'add'
  http.post(`kechengxinxi/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) {
      ElMessage({ message: '操作成功', type: 'success', duration: 1500, onClose: () => router.go(-1) })
    } else {
      ElMessage.error(res.data.msg)
    }
  })
}

function back() {
  router.go(-1)
}

function kechengtupianUploadChange(fileUrls: string) {
  ruleForm.kechengtupian = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

function shipinjieshaoUploadChange(fileUrls: string) {
  ruleForm.shipinjieshao = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

init((route.query.type as string) || '')
ruleForm.faburiqi = getCurDate()
</script>
