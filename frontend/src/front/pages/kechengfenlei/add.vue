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
          <el-form-item class="fi" label="课程分类" prop="kechengfenlei">
            <el-input v-model="ruleForm.kechengfenlei" placeholder="课程分类" clearable :disabled="ro.kechengfenlei" />
          </el-form-item>
        </div>

        <el-form-item v-if="type !== 'cross' || !ro.image" class="fi" label="分类图片" prop="image">
          <file-upload
            tip="点击上传分类图片"
            action="file/upload"
            :limit="3"
            :multiple="true"
            :fileUrls="ruleForm.image || ''"
            @change="imageUploadChange"
          />
        </el-form-item>
        <el-form-item v-else class="fi" label="分类图片" prop="image">
          <div v-if="ruleForm.image" class="upload-imgs">
            <AppImage
              v-for="(item, index) in ruleForm.image.split(',')"
              :key="index"
              :src="item"
              alt="分类图片"
              class="upload-preview"
            />
          </div>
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
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl
const userTableName = localStorage.getItem('UserTableName')

const ruleForm = reactive<Record<string, any>>({ kechengfenlei: '', image: '' })
const ro = reactive({ kechengfenlei: false, image: false })
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)

const rules = {
  kechengfenlei: [{ required: true, message: '课程分类不能为空', trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'kechengfenlei') {
        ruleForm.kechengfenlei = obj[o]
        ro.kechengfenlei = true
      } else if (o === 'image') {
        ruleForm.image = obj[o].split(',')[0]
        ro.image = true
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
  http.get(`kechengfenlei/detail/${route.query.id}`).then((res: any) => {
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
      http.get('kechengfenlei/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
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
  http.post(`kechengfenlei/${url}`, ruleForm).then((res: any) => {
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

function imageUploadChange(fileUrls: string) {
  ruleForm.image = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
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

.upload-imgs {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}

.upload-preview {
  width: 100px;
  height: 100px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-sunken);
}

@media (max-width: 900px) {
  .form-grid {
    grid-template-columns: 1fr;
  }
}
</style>
