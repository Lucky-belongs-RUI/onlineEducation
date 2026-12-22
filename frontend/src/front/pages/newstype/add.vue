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
          <el-form-item label="分类名称" prop="typename">
            <el-input v-model="ruleForm.typename" placeholder="请输入分类名称" clearable :disabled="ro.typename" />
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

const route = useRoute()
const router = useRouter()

const ruleForm = reactive<Record<string, any>>({ typename: '' })
const ro = reactive({ typename: false })
const formRef = ref<FormInstance>()
const type = ref('')
const centerType = ref(!!route.query.centerType)

const rules = {
  typename: [{ required: true, message: '分类名称不能为空', trigger: 'blur' }]
}

function init(t: string) {
  type.value = t
  if (t === 'cross') {
    const obj = JSON.parse(localStorage.getItem('crossObj') || '{}')
    if ('typename' in obj) {
      ruleForm.typename = obj.typename
      ro.typename = true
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
  http.get(`newstype/detail/${route.query.id}`).then((res: any) => {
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
      http.get('newstype/list', { params: { page: 1, limit: 10, crossuserid, crossrefid } }).then((res: any) => {
        if (res.data.data.total >= Number(crossoptnum)) {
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
  http.post(`newstype/${url}`, ruleForm).then((res: any) => {
    if (res.data.code === 0) {
      router.go(-1)
    }
  })
}

function back() {
  router.go(-1)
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

.add-form :deep(.el-form-item__label) {
  padding-bottom: 6px;
  font-size: 13px;
  color: var(--fe-text-muted);
  line-height: 1.4;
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
