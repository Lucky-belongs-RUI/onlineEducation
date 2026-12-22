<template>
  <div class="fe-container fe-page">
    <div class="fe-page-head">
      <div class="fe-page-head-row">
        <el-button @click="back">返回</el-button>
      </div>
    </div>

    <div class="fe-panel fe-panel-pad">
      <el-form ref="formRef" class="add-form" :model="ruleForm" :rules="rules" label-position="top">
        <div class="form-grid">
          <el-form-item class="form-span-2" label="头像" prop="avatarurl">
            <template v-if="!ro.avatarurl">
              <file-upload
                tip="点击上传头像"
                action="file/upload"
                :limit="3"
                :multiple="true"
                :fileUrls="ruleForm.avatarurl || ''"
                @change="avatarurlUploadChange"
              />
            </template>
            <template v-else>
              <div class="upload-preview">
                <div class="upload-thumb">
                  <AppImage :src="ruleForm.avatarurl.split(',')[0]" alt="头像" />
                </div>
              </div>
            </template>
          </el-form-item>

          <el-form-item label="用户名" prop="nickname">
            <el-input v-model="ruleForm.nickname" placeholder="请输入用户名" clearable :disabled="ro.nickname" />
          </el-form-item>

          <el-form-item class="form-span-2" label="评论内容" prop="content">
            <el-input
              v-model="ruleForm.content"
              type="textarea"
              :rows="8"
              placeholder="请输入评论内容"
              :disabled="ro.content"
            />
          </el-form-item>

          <el-form-item class="form-span-2" label="回复内容" prop="reply">
            <el-input
              v-model="ruleForm.reply"
              type="textarea"
              :rows="8"
              placeholder="请输入回复内容"
              :disabled="ro.reply"
            />
          </el-form-item>
        </div>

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
  refid: '', userid: '', avatarurl: '', nickname: '', content: '', reply: ''
})
const ro = reactive({
  refid: false, userid: false, avatarurl: false, nickname: false, content: false, reply: false
})
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)

const rules = {
  content: [{ required: true, message: '评论内容不能为空', trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    for (const o in obj) {
      if (o === 'refid') { ruleForm.refid = obj[o]; ro.refid = true }
      if (o === 'userid') { ruleForm.userid = obj[o]; ro.userid = true }
      if (o === 'avatarurl') { ruleForm.avatarurl = obj[o].split(',')[0]; ro.avatarurl = true }
      if (o === 'nickname') { ruleForm.nickname = obj[o]; ro.nickname = true }
      if (o === 'content') { ruleForm.content = obj[o]; ro.content = true }
      if (o === 'reply') { ruleForm.reply = obj[o]; ro.reply = true }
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
  http.get(`discussgoumaixinxi/detail/${route.query.id}`).then((res: any) => {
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
      http.get('discussgoumaixinxi/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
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
  http.post(`discussgoumaixinxi/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) router.go(-1)
  })
}

function back() {
  router.go(-1)
}

function avatarurlUploadChange(fileUrls: string) {
  ruleForm.avatarurl = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
}

init((route.query.type as string) || '')
</script>

<style scoped>
.fe-page-head-row {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0 24px;
}

.form-span-2 {
  grid-column: 1 / -1;
}

.add-form :deep(.el-form-item__label) {
  padding-bottom: 6px;
  font-size: 13px;
  color: var(--fe-text-muted);
  line-height: 1.4;
}

.upload-preview {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}

.upload-thumb {
  width: 100px;
  height: 100px;
  border: 1px solid var(--fe-border);
  background: var(--fe-bg-sunken);
  overflow: hidden;
}

@media (max-width: 900px) {
  .form-grid {
    grid-template-columns: 1fr;
  }

  .fe-page-head-row {
    flex-direction: column;
    align-items: flex-start;
  }
}
</style>
