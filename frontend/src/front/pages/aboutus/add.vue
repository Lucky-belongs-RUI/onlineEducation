<template>
  <div class="fe-container fe-page">
    <div class="fe-panel fe-panel-pad">
      <el-form
        ref="formRef"
        class="add-update-preview"
        :model="ruleForm"
        :rules="rules"
        label-position="top"
      >
        <div class="form-grid">
          <el-form-item class="fi" label="标题" prop="title">
            <el-input v-model="ruleForm.title" placeholder="标题" clearable :disabled="ro.title" />
          </el-form-item>
          <el-form-item class="fi" label="副标题" prop="subtitle">
            <el-input v-model="ruleForm.subtitle" placeholder="副标题" clearable :disabled="ro.subtitle" />
          </el-form-item>
        </div>

        <div class="form-grid">
          <el-form-item class="fi" label="图片1" prop="picture1">
            <template v-if="!ro.picture1">
              <file-upload
                tip="点击上传图片1"
                action="file/upload"
                :limit="3"
                :multiple="true"
                :fileUrls="ruleForm.picture1 || ''"
                @change="picture1UploadChange"
              />
            </template>
            <AppImage v-else :src="ruleForm.picture1" alt="图片1" class="upload-preview" />
          </el-form-item>

          <el-form-item class="fi" label="图片2" prop="picture2">
            <template v-if="!ro.picture2">
              <file-upload
                tip="点击上传图片2"
                action="file/upload"
                :limit="3"
                :multiple="true"
                :fileUrls="ruleForm.picture2 || ''"
                @change="picture2UploadChange"
              />
            </template>
            <AppImage v-else :src="ruleForm.picture2" alt="图片2" class="upload-preview" />
          </el-form-item>

          <el-form-item class="fi" label="图片3" prop="picture3">
            <template v-if="!ro.picture3">
              <file-upload
                tip="点击上传图片3"
                action="file/upload"
                :limit="3"
                :multiple="true"
                :fileUrls="ruleForm.picture3 || ''"
                @change="picture3UploadChange"
              />
            </template>
            <AppImage v-else :src="ruleForm.picture3" alt="图片3" class="upload-preview" />
          </el-form-item>
        </div>

        <el-form-item class="fi" label="内容" prop="content">
          <editor v-model="ruleForm.content" class="editor" action="file/upload" />
        </el-form-item>

        <div class="fe-form-actions">
          <el-button type="primary" @click="onSubmit">提交</el-button>
          <el-button @click="back">返回</el-button>
        </div>
      </el-form>
    </div>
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

const ruleForm = reactive<Record<string, any>>({
  title: '', subtitle: '', content: '', picture1: '', picture2: '', picture3: ''
})
const ro = reactive({
  title: false, subtitle: false, content: false, picture1: false, picture2: false, picture3: false
})
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)

const rules = {
  title: [{ required: true, message: '标题不能为空', trigger: 'blur' }],
  content: [{ required: true, message: '内容不能为空', trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'title') { ruleForm.title = obj[o]; ro.title = true }
      if (o === 'subtitle') { ruleForm.subtitle = obj[o]; ro.subtitle = true }
      if (o === 'content') { ruleForm.content = obj[o]; ro.content = true }
      if (o === 'picture1') { ruleForm.picture1 = obj[o].split(',')[0]; ro.picture1 = true }
      if (o === 'picture2') { ruleForm.picture2 = obj[o].split(',')[0]; ro.picture2 = true }
      if (o === 'picture3') { ruleForm.picture3 = obj[o].split(',')[0]; ro.picture3 = true }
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
  http.get(`aboutus/detail/${route.query.id}`).then((res: any) => {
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
      http.get('aboutus/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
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
  http.post(`aboutus/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) router.go(-1)
  })
}

function back() {
  router.go(-1)
}

function picture1UploadChange(fileUrls: string) {
  ruleForm.picture1 = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}
function picture2UploadChange(fileUrls: string) {
  ruleForm.picture2 = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}
function picture3UploadChange(fileUrls: string) {
  ruleForm.picture3 = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

init((route.query.type as string) || '')
</script>

<style scoped>
.form-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0 24px;
}

.add-update-preview :deep(.el-form-item__label) {
  padding-bottom: 6px;
  font-size: 13px;
  color: var(--fe-text-muted);
  line-height: 1.4;
}

.upload-preview {
  width: 100px;
  height: 100px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-sunken);
}

.editor {
  width: 100%;
}

@media (max-width: 900px) {
  .form-grid {
    grid-template-columns: 1fr;
  }
}
</style>
