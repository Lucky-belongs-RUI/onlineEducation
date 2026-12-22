<template>
  <div class="addEdit-block">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="150px">
      <el-form-item class="form-item" label="分类名称" prop="kechengfenlei">
        <el-input v-model="ruleForm.kechengfenlei" placeholder="如：面授集训 / 线下工作坊" clearable maxlength="50" show-word-limit />
      </el-form-item>

      <el-form-item class="btn-item">
        <el-button type="success" @click="onSubmit">提交</el-button>
        <el-button type="success" @click="back">取消</el-button>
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
let id: string | number = ''

const ruleForm = reactive<Record<string, any>>({ kechengfenlei: '' })
const rules = {
  kechengfenlei: [{ required: true, message: '分类名称不能为空', trigger: 'blur' }]
}

function init(dataId?: string | number) {
  if (dataId) {
    id = dataId
    info(dataId)
  }
}

function info(dataId: string | number) {
  http({ url: `xianxiakechengfenlei/info/${dataId}`, method: 'get' }).then(({ data }: any) => {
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
      url: `xianxiakechengfenlei/${!ruleForm.id ? 'save' : 'update'}`,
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
  background: rgba(255, 255, 255, 0.8);
}
.form-item {
  width: 100%;
  max-width: 760px;
  margin: 0 0 30px 0;
}
.btn-item {
  display: flex;
  justify-content: center;
  width: 100%;
  margin: 10px 0 30px;
}
</style>
