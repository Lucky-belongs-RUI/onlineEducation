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
          <el-form-item label="账号" prop="zhanghao">
            <el-input v-model="ruleForm.zhanghao" placeholder="请输入账号" clearable :disabled="ro.zhanghao" />
          </el-form-item>
          <el-form-item label="密码" prop="mima">
            <el-input v-model="ruleForm.mima" placeholder="请输入密码" clearable :disabled="ro.mima" />
          </el-form-item>
          <el-form-item label="姓名" prop="xingming">
            <el-input v-model="ruleForm.xingming" placeholder="请输入姓名" clearable :disabled="ro.xingming" />
          </el-form-item>
          <el-form-item label="性别" prop="xingbie">
            <el-select v-model="ruleForm.xingbie" placeholder="请选择性别" :disabled="ro.xingbie">
              <el-option v-for="(item, index) in xingbieOptions" :key="index" :label="item" :value="item" />
            </el-select>
          </el-form-item>
          <el-form-item class="form-span-2" label="头像" prop="touxiang">
            <template v-if="type !== 'cross' || !ro.touxiang">
              <file-upload
                tip="点击上传头像"
                action="file/upload"
                :limit="3"
                :multiple="true"
                :fileUrls="ruleForm.touxiang || ''"
                @change="touxiangUploadChange"
              />
            </template>
            <template v-else>
              <div v-if="ruleForm.touxiang.substring(0, 4) === 'http'" class="upload-preview">
                <div class="upload-thumb">
                  <AppImage :src="ruleForm.touxiang.split(',')[0]" :raw="true" alt="头像" />
                </div>
              </div>
              <div v-else class="upload-preview">
                <div v-for="(item, index) in ruleForm.touxiang.split(',')" :key="index" class="upload-thumb">
                  <AppImage :src="item" alt="头像" />
                </div>
              </div>
            </template>
          </el-form-item>
          <el-form-item label="手机" prop="shouji">
            <el-input v-model="ruleForm.shouji" placeholder="请输入手机号" clearable :disabled="ro.shouji" />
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
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@front/utils/http'
import validate from '@front/utils/validate'
import config from '@front/config'

const route = useRoute()
const router = useRouter()
const baseUrl = config.baseUrl
const userTableName = localStorage.getItem('UserTableName')

const ruleForm = reactive<Record<string, any>>({
  zhanghao: '', mima: '', xingming: '', xingbie: '', touxiang: '', shouji: ''
})
const ro = reactive({ zhanghao: false, mima: false, xingming: false, xingbie: false, touxiang: false, shouji: false })
const formRef = ref<FormInstance>()
const type = ref('')
const xingbieOptions = ref<string[]>([])
const centerType = ref(!!route.query.centerType)

const rules = {
  zhanghao: [{ required: true, message: '账号不能为空', trigger: 'blur' }],
  mima: [{ required: true, message: '密码不能为空', trigger: 'blur' }],
  xingming: [{ required: true, message: '姓名不能为空', trigger: 'blur' }],
  shouji: [{ validator: validate.isMobile, trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    const map: Record<string, string> = { zhanghao: 'zhanghao', mima: 'mima', xingming: 'xingming', xingbie: 'xingbie', shouji: 'shouji' }
    for (const o in obj) {
      if (o === 'touxiang') {
        ruleForm.touxiang = obj[o].split(',')[0]
        ro.touxiang = true
        continue
      }
      if (o in map) {
        ruleForm[o] = obj[o]
        ro[o as keyof typeof ro] = true
      }
    }
  } else if (t === 'edit') {
    info()
  }
  xingbieOptions.value = '男,女'.split(',')

  if (localStorage.getItem('raffleType')) {
    localStorage.removeItem('raffleType')
    setTimeout(onSubmit, 300)
  }
}

function info() {
  http.get(`yonghu/detail/${route.query.id}`).then((res: any) => {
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
      http.get('yonghu/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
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
  http.post(`yonghu/${url}`, ruleForm).then((res: any) => {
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

function touxiangUploadChange(fileUrls: string) {
  ruleForm.touxiang = fileUrls.replace(new RegExp(config.baseUrl, 'g'), '')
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
