<template>
  <div class="addEdit-block">
    <el-form ref="formRef" class="add-update-preview" :model="ruleForm" :rules="rules" label-width="150px">
      <el-form-item class="form-item" label="课程名称" prop="kechengmingcheng">
        <el-input v-model="ruleForm.kechengmingcheng" placeholder="课程名称" clearable :readonly="isInfo" />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="课程分类" prop="kechengfenlei">
        <el-select
          v-model="ruleForm.kechengfenlei"
          placeholder="选择或输入分类"
          filterable
          allow-create
          default-first-option
          clearable
        >
          <el-option v-for="(item, index) in categories" :key="index" :label="item" :value="item" />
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
        <img
          v-if="ruleForm.kechengtupian"
          class="upload-img"
          :src="resolveUrl(ruleForm.kechengtupian.split(',')[0])"
          width="100"
          height="100"
        />
      </el-form-item>

      <el-form-item class="form-item" label="课程价格" prop="kechengjiage">
        <el-input v-if="!isInfo" v-model.number="ruleForm.kechengjiage" placeholder="课程价格" clearable />
        <el-input v-else v-model="ruleForm.kechengjiage" readonly />
      </el-form-item>

      <el-form-item class="form-item" label="剩余库存" prop="kucun">
        <el-input v-if="!isInfo" v-model.number="ruleForm.kucun" placeholder="剩余库存，每成交一单自动 -1" clearable />
        <el-input v-else v-model="ruleForm.kucun" readonly />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="上课时间" prop="shangkeshijian">
        <el-date-picker
          v-model="ruleForm.shangkeshijian"
          type="datetime"
          value-format="YYYY-MM-DD HH:mm:ss"
          placeholder="上课时间，到点后前台不可购买"
        />
      </el-form-item>
      <el-form-item v-else class="form-item" label="上课时间">
        <el-input v-model="ruleForm.shangkeshijian" readonly />
      </el-form-item>

      <el-form-item class="form-item" label="上课地址" prop="shangkedizhi">
        <el-input v-model="ruleForm.shangkedizhi" placeholder="上课地址" clearable :readonly="isInfo" />
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="课程描述" prop="kechengjianjie">
        <el-input
          v-model="ruleForm.kechengjianjie"
          type="textarea"
          :rows="8"
          placeholder="课程描述，可在此说明上课地址、报到须知等"
          style="min-width: 200px; max-width: 600px"
        />
      </el-form-item>
      <el-form-item v-else class="form-item" label="课程描述">
        <span class="info-text">{{ ruleForm.kechengjianjie }}</span>
      </el-form-item>

      <el-form-item v-if="!isInfo" class="form-item" label="发布日期" prop="faburiqi">
        <el-date-picker v-model="ruleForm.faburiqi" type="date" value-format="YYYY-MM-DD" placeholder="发布日期" />
      </el-form-item>
      <el-form-item v-else class="form-item" label="发布日期">
        <el-input v-model="ruleForm.faburiqi" readonly />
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
const categories = ref<string[]>([])

const ruleForm = reactive<Record<string, any>>({
  kechengmingcheng: '',
  kechengfenlei: '',
  kechengtupian: '',
  kechengjiage: '',
  kucun: '',
  shangkeshijian: '',
  shangkedizhi: '',
  kechengjianjie: '',
  faburiqi: ''
})

const rules = {
  kechengmingcheng: [{ required: true, message: '课程名称不能为空', trigger: 'blur' }],
  kechengfenlei: [{ required: true, message: '课程分类不能为空', trigger: 'blur' }],
  kechengjiage: [{ required: true, message: '课程价格不能为空', trigger: 'blur' }],
  kucun: [{ required: true, message: '剩余库存不能为空', trigger: 'blur' }],
  shangkeshijian: [{ required: true, message: '上课时间不能为空', trigger: 'change' }],
  shangkedizhi: [{ required: true, message: '上课地址不能为空', trigger: 'blur' }]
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

function getCategories() {
  http({ url: 'xianxiakecheng/categories', method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) categories.value = data.data || []
  })
}

function init(dataId?: string | number, type?: string) {
  isInfo.value = type === 'info'
  if (!dataId) ruleForm.faburiqi = todayStr()
  getCategories()
  if (dataId) info(dataId)
}

function info(dataId: string | number) {
  http({ url: `xianxiakecheng/info/${dataId}`, method: 'get' }).then(({ data }: any) => {
    if (data && data.code === 0) {
      Object.assign(ruleForm, data.data)
    } else {
      ElMessage.error(data.msg)
    }
  })
}

function onSubmit() {
  if (ruleForm.kechengtupian) {
    ruleForm.kechengtupian = String(ruleForm.kechengtupian).replace(new RegExp(base.get().url, 'g'), '')
  }
  formRef.value!.validate((valid) => {
    if (!valid) return
    http({
      url: `xianxiakecheng/${!ruleForm.id ? 'save' : 'update'}`,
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
  color: #5d5d5d;
}
.add-update-preview {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  padding: 30px;
  border: 1px solid #e5e5e5;
  background: #fff;
}
.form-item {
  width: 100%;
  margin: 0 0 26px 0;
}
.upload-img {
  margin-right: 20px;
  object-fit: cover;
}
.info-text {
  white-space: pre-line;
  line-height: 1.8;
}
.btn-item {
  display: flex;
  justify-content: center;
  width: 100%;
  margin: 20px 0 0;
}
</style>
