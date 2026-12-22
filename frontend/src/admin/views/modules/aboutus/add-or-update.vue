<template>
  <div class="addEdit-block">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="150px">
      <el-form-item class="form-item" label="标题" prop="title">
        <el-input v-model="ruleForm.title" placeholder="标题" clearable :readonly="isInfo" />
      </el-form-item>
      <el-form-item class="form-item" label="副标题" prop="subtitle">
        <el-input v-model="ruleForm.subtitle" placeholder="副标题" clearable :readonly="isInfo" />
      </el-form-item>

      <template v-for="(pic, idx) in ['picture1', 'picture2', 'picture3']" :key="pic">
        <el-form-item v-if="!isInfo" class="form-item" :label="`图片${idx + 1}`" :prop="pic">
          <file-upload
            :tip="`点击上传图片${idx + 1}`"
            action="file/upload"
            :limit="3"
            :multiple="true"
            :file-urls="(ruleForm[pic] as string) || ''"
            @change="(v: string) => (ruleForm[pic] = v)"
          />
        </el-form-item>
        <el-form-item v-else class="form-item" :label="`图片${idx + 1}`">
          <img v-if="ruleForm[pic]" class="upload-img" :src="resolveUrl(ruleForm[pic].split(',')[0])" width="100" height="100" />
        </el-form-item>
      </template>

      <el-form-item v-if="!isInfo" class="form-item" label="内容" prop="content">
        <editor v-model="ruleForm.content" class="editor" action="file/upload" style="min-width: 200px; max-width: 600px" />
      </el-form-item>
      <el-form-item v-else class="form-item" label="内容">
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
import base from '@admin/utils/base'

const emit = defineEmits(['back', 'refresh'])

const formRef = ref<FormInstance>()
const isInfo = ref(false)
let id: string | number = ''

const ruleForm = reactive<Record<string, any>>({
  title: '', subtitle: '', content: '', picture1: '', picture2: '', picture3: ''
})

const rules = {
  title: [{ required: true, message: '标题不能为空', trigger: 'blur' }],
  content: [{ required: true, message: '内容不能为空', trigger: 'blur' }]
}

function resolveUrl(url: string) {
  if (!url) return ''
  return url.startsWith('http') ? url : base.get().url + url
}

function init(dataId?: string | number, type?: string) {
  if (dataId) id = dataId
  isInfo.value = type === 'info'
  if (dataId) info(dataId)
}

function info(dataId: string | number) {
  http({ url: `aboutus/info/${dataId}`, method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      Object.assign(ruleForm, data.data)
    } else {
      ElMessage.error(data.msg)
    }
  })
}

function stripBase(field: string) {
  if (ruleForm[field]) {
    ruleForm[field] = ruleForm[field].replace(new RegExp(base.get().url, 'g'), '')
  }
}

function onSubmit() {
  formRef.value!.validate((valid) => {
    if (!valid) return
    ;['picture1', 'picture2', 'picture3'].forEach(stripBase)
    http({
      url: `aboutus/${!ruleForm.id ? 'save' : 'update'}`,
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
.upload-img {
  margin-right: 20px;
  object-fit: cover;
}
.btn-item {
  display: flex;
  justify-content: center;
  width: 100%;
  margin: 30px 0;
}
</style>
