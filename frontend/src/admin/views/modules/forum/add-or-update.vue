<template>
  <div class="addEdit-block">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="150px">
      <el-form-item class="form-item" label="帖子标题" prop="title">
        <el-input v-model="ruleForm.title" placeholder="帖子标题" clearable :readonly="isInfo" />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="状态" prop="isdone">
        <el-select v-model="ruleForm.isdone" placeholder="请选择状态">
          <el-option v-for="(item, index) in isdoneOptions" :key="index" :label="item" :value="item" />
        </el-select>
      </el-form-item>
      <el-form-item v-else class="form-item" label="状态">
        <el-input v-model="ruleForm.isdone" readonly />
      </el-form-item>

      <el-form-item class="form-item" label="是否置顶" prop="istop">
        <el-input v-if="!isInfo" v-model.number="ruleForm.istop" placeholder="是否置顶" clearable />
        <el-input v-else v-model="ruleForm.istop" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="置顶时间" prop="toptime">
        <el-date-picker v-model="ruleForm.toptime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" placeholder="置顶时间" />
      </el-form-item>
      <el-form-item v-else class="form-item" label="置顶时间">
        <el-input v-model="ruleForm.toptime" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="帖子内容" prop="content">
        <editor v-model="ruleForm.content" class="editor" action="file/upload" style="min-width: 200px; max-width: 600px" />
      </el-form-item>
      <el-form-item v-else class="form-item" label="帖子内容">
        <span v-html="ruleForm.content"></span>
      </el-form-item>

      <el-form-item class="btn-item">
        <el-button v-if="!isInfo" type="success" @click="onSubmit">提交</el-button>
        <el-button v-if="!isInfo" type="success" @click="back">取消</el-button>
        <el-button v-if="isInfo" type="success" @click="back">返回</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { ElMessage, type FormInstance } from 'element-plus'
import http from '@admin/utils/http'

const emit = defineEmits(['back', 'refresh'])

const formRef = ref<FormInstance>()
const isInfo = ref(false)
const isdoneOptions = ['开放', '关闭']

const ruleForm = reactive<Record<string, any>>({
  title: '', isdone: '', istop: '', toptime: '', content: ''
})

const rules = {
  content: [{ required: true, message: '帖子内容不能为空', trigger: 'blur' }]
}

function init(dataId?: string | number, type?: string) {
  isInfo.value = type === 'info'
  if (dataId) info(dataId)
}

function info(dataId: string | number) {
  http({ url: `forum/info/${dataId}`, method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      Object.assign(ruleForm, data.data)
    } else {
      ElMessage.error(data.msg)
    }
  })
}

function onSubmit() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    http({
      url: `forum/${!ruleForm.id ? 'save' : 'update'}`,
      method: 'post',
      data: ruleForm
    }).then(({ data }: any) => {
      if (data && data.code === 0) {
        ElMessage({ message: '操作成功', type: 'success', duration: 1500, onClose: () => emit('refresh') })
      } else {
        ElMessage.error(data.msg)
      }
    })
  })
}

function back() {
  emit('back')
}

defineExpose({ init })
</script>

<style lang="scss" scoped>
.addEdit-block {
  padding: 30px;
  font-size: 14px;
  color: #666;
}
.add-update-preview {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  padding: 30px;
  border: 1px solid #fff;
  border-radius: 4px;
  background: rgba(255, 255, 255, 0.8);
}
.form-item {
  width: 100%;
  margin: 0 0 30px 0;
}
.btn-item {
  display: flex;
  justify-content: center;
  width: 100%;
  margin: 30px 0;
}
</style>
