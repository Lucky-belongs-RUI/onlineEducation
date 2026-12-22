<template>
  <div class="addEdit-block">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="150px">
      <el-form-item class="form-item" label="课程名称" prop="kechengmingcheng">
        <el-input v-model="ruleForm.kechengmingcheng" placeholder="课程名称" clearable :readonly="isInfo" />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="课程分类" prop="kechengfenlei">
        <el-select v-model="ruleForm.kechengfenlei" placeholder="请选择课程分类">
          <el-option v-for="(item, index) in kechengfenleiOptions" :key="index" :label="item" :value="item" />
        </el-select>
      </el-form-item>
      <el-form-item v-else class="form-item" label="课程分类">
        <el-input v-model="ruleForm.kechengfenlei" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="课程图片" prop="kechengtupian">
        <file-upload
          tip="点击上传课程图片"
          action="file/upload"
          :limit="3"
          :multiple="true"
          :file-urls="ruleForm.kechengtupian || ''"
          @change="(v: string) => (ruleForm.kechengtupian = v)"
        />
      </el-form-item>
      <el-form-item v-else class="form-item" label="课程图片">
        <img v-if="ruleForm.kechengtupian" class="upload-img" :src="resolveUrl(ruleForm.kechengtupian.split(',')[0])" width="100" height="100" />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="视频介绍" prop="shipinjieshao">
        <file-upload
          tip="点击上传视频介绍"
          action="file/upload"
          :limit="1"
          :type="2"
          :multiple="true"
          :file-urls="ruleForm.shipinjieshao || ''"
          @change="(v: string) => (ruleForm.shipinjieshao = v)"
        />
      </el-form-item>
      <el-form-item v-else class="form-item" label="视频介绍">
        <el-button v-if="ruleForm.shipinjieshao" type="primary" link @click="download(base.get().url + ruleForm.shipinjieshao)">预览</el-button>
        <span v-else>无</span>
      </el-form-item>

      <el-form-item class="form-item" label="课程价格" prop="kechengjiage">
        <el-input v-if="!isInfo" v-model.number="ruleForm.kechengjiage" placeholder="课程价格" clearable />
        <el-input v-else v-model="ruleForm.kechengjiage" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="发布日期" prop="faburiqi">
        <el-date-picker v-model="ruleForm.faburiqi" type="date" value-format="YYYY-MM-DD" placeholder="发布日期" />
      </el-form-item>
      <el-form-item v-else class="form-item" label="发布日期">
        <el-input v-model="ruleForm.faburiqi" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="课程简介" prop="kechengjianjie">
        <el-input v-model="ruleForm.kechengjianjie" type="textarea" :rows="8" placeholder="课程简介" style="min-width: 200px; max-width: 600px" />
      </el-form-item>
      <el-form-item v-else class="form-item" label="课程简介">
        <span>{{ ruleForm.kechengjianjie }}</span>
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
const kechengfenleiOptions = ref<string[]>([])

const ruleForm = reactive<Record<string, any>>({
  kechengmingcheng: '',
  kechengfenlei: '',
  kechengtupian: '',
  shipinjieshao: '',
  kechengjiage: '',
  faburiqi: '',
  kechengjianjie: ''
})

const rules = {
  kechengmingcheng: [{ required: true, message: '课程名称不能为空', trigger: 'blur' }],
  kechengfenlei: [{ required: true, message: '课程分类不能为空', trigger: 'blur' }]
}

function pad(n: number) {
  return n < 10 ? '0' + n : '' + n
}
function todayStr() {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}

function resolveUrl(url: string) {
  if (!url) return ''
  return url.startsWith('http') ? url : base.get().url + url
}

function download(file: string) {
  window.open(file)
}

function init(dataId?: string | number, type?: string) {
  isInfo.value = type === 'info'
  if (!dataId) ruleForm.faburiqi = todayStr()
  http({ url: 'option/kechengfenlei/kechengfenlei', method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) kechengfenleiOptions.value = data.data
  })
  if (dataId) info(dataId)
}

function info(dataId: string | number) {
  http({ url: `kechengxinxi/info/${dataId}`, method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      Object.assign(ruleForm, data.data)
    } else {
      ElMessage.error(data.msg)
    }
  })
}

function onSubmit() {
  if (ruleForm.kechengtupian) ruleForm.kechengtupian = ruleForm.kechengtupian.replace(new RegExp(base.get().url, 'g'), '')
  if (ruleForm.shipinjieshao) ruleForm.shipinjieshao = ruleForm.shipinjieshao.replace(new RegExp(base.get().url, 'g'), '')
  formRef.value!.validate((valid) => {
    if (!valid) return
    http({
      url: `kechengxinxi/${!ruleForm.id ? 'save' : 'update'}`,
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
