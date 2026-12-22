<template>
  <div class="addEdit-block">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="150px">
      <el-form-item class="form-item" label="账号" prop="zhanghao">
        <el-input v-model="ruleForm.zhanghao" placeholder="账号" clearable :readonly="isInfo" />
      </el-form-item>
      <el-form-item class="form-item" label="密码" prop="mima">
        <el-input v-model="ruleForm.mima" placeholder="密码" clearable :readonly="isInfo" />
      </el-form-item>
      <el-form-item class="form-item" label="姓名" prop="xingming">
        <el-input v-model="ruleForm.xingming" placeholder="姓名" clearable :readonly="isInfo" />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="性别" prop="xingbie">
        <el-select v-model="ruleForm.xingbie" placeholder="请选择性别">
          <el-option v-for="(item, index) in xingbieOptions" :key="index" :label="item" :value="item" />
        </el-select>
      </el-form-item>
      <el-form-item v-else class="form-item" label="性别">
        <el-input v-model="ruleForm.xingbie" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="头像" prop="touxiang">
        <file-upload
          tip="点击上传头像"
          action="file/upload"
          :limit="3"
          :multiple="true"
          :file-urls="ruleForm.touxiang || ''"
          @change="(v: string) => (ruleForm.touxiang = v)"
        />
      </el-form-item>
      <el-form-item v-else class="form-item" label="头像">
        <img v-if="ruleForm.touxiang" class="upload-img" :src="resolveUrl(ruleForm.touxiang.split(',')[0])" width="100" height="100" />
      </el-form-item>

      <el-form-item class="form-item" label="手机" prop="shouji">
        <el-input v-model="ruleForm.shouji" placeholder="手机" clearable :readonly="isInfo" />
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
import { isMobile } from '@admin/utils/validate'

const emit = defineEmits(['back', 'refresh'])

const formRef = ref<FormInstance>()
const isInfo = ref(false)
let id: string | number = ''
const xingbieOptions = '男,女'.split(',')

const ruleForm = reactive<Record<string, any>>({
  zhanghao: '', mima: '', xingming: '', xingbie: '', touxiang: '', shouji: ''
})

const validateMobile = (_rule: any, value: string, callback: (e?: Error) => void) => {
  if (!value || isMobile(value)) callback()
  else callback(new Error('请输入正确的手机号码'))
}

const rules = {
  zhanghao: [{ required: true, message: '账号不能为空', trigger: 'blur' }],
  mima: [{ required: true, message: '密码不能为空', trigger: 'blur' }],
  xingming: [{ required: true, message: '姓名不能为空', trigger: 'blur' }],
  shouji: [{ validator: validateMobile, trigger: 'blur' }]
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
  http({ url: `yonghu/info/${dataId}`, method: 'get' }).then(({ data }: any) => {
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
    if (ruleForm.touxiang) ruleForm.touxiang = ruleForm.touxiang.replace(new RegExp(base.get().url, 'g'), '')
    http({
      url: `yonghu/${!ruleForm.id ? 'save' : 'update'}`,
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
