<template>
  <div class="fe-container fe-page">
    <div class="fe-panel fe-panel-pad">
      <el-form ref="formRef" class="post-form" :model="form" :rules="rules" label-position="top">
        <div class="form-grid">
          <el-form-item label="标题" prop="title">
            <el-input v-model="form.title" placeholder="请输入标题" />
          </el-form-item>

          <el-form-item label="类型" prop="isdone">
            <el-radio-group v-model="form.isdone">
              <el-radio label="开放">公开</el-radio>
              <el-radio label="关闭">私人</el-radio>
            </el-radio-group>
          </el-form-item>

          <el-form-item label="内容" prop="content" class="form-span">
            <editor v-model="form.content" class="editor" action="file/upload" />
          </el-form-item>
        </div>

        <div class="fe-form-actions">
          <el-button type="primary" @click="submitForm">{{ isEdit ? '修改' : '发布帖子' }}</el-button>
          <el-button @click="resetForm">重置</el-button>
          <el-button @click="backClick">返回</el-button>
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
import { getCurDateTime } from '@front/utils/system'

const route = useRoute()
const router = useRouter()

const formRef = ref<FormInstance>()
const isEdit = ref(false)

const form = reactive<Record<string, any>>({
  title: '', isdone: '开放', content: '', parentid: 0,
  userid: localStorage.getItem('frontUserid'),
  username: localStorage.getItem('username'), toptime: ''
})

const rules = {
  title: [{ required: true, message: '请输入标题', trigger: 'blur' }]
}

if (route.query.id !== undefined) {
  isEdit.value = true
  http.get('forum/detail/' + route.query.id).then((res: any) => {
    if (res.data.code === 0) Object.assign(form, res.data.data)
  })
}

function backClick() {
  history.back()
}

function submitForm() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    if (!isEdit.value) form.toptime = getCurDateTime()
    http.post(`forum/${isEdit.value ? 'update' : 'add'}`, form).then((res: any) => {
      if (res.data.code === 0) {
        ElMessage({
          message: `${isEdit.value ? '修改' : '发布'}成功`,
          type: 'success',
          duration: 1500,
          onClose: () => router.push(isEdit.value ? '/index/myForumList' : '/index/forum')
        })
      } else {
        ElMessage.error(res.data.msg)
      }
    })
  })
}

function resetForm() {
  formRef.value?.resetFields()
}
</script>

<style lang="scss" scoped>
.form-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 4px 28px;
}

.form-span {
  grid-column: 1 / -1;
}

.editor {
  width: 100%;
}

.post-form :deep(.el-form-item__label) {
  font-size: 13px;
  color: var(--fe-text-muted);
  padding-bottom: 6px;
}

@media (max-width: 720px) {
  .form-grid {
    grid-template-columns: 1fr;
  }
}
</style>
