<template>
  <div>
    <el-upload
      v-if="type === 1"
      ref="uploadRef"
      :action="actionUrl"
      list-type="picture-card"
      :multiple="multiple"
      :limit="limit"
      :headers="headers"
      :file-list="fileList"
      :on-exceed="handleExceed"
      :on-preview="handlePreview"
      :on-remove="handleRemove"
      :on-success="handleSuccess"
      :on-error="handleError"
      :before-upload="handleBeforeUpload"
    >
      <el-icon><Plus /></el-icon>
      <template #tip>
        <div class="el-upload__tip" style="color: #838fa1">{{ tip }}</div>
      </template>
    </el-upload>

    <el-upload
      v-else
      drag
      ref="uploadRef"
      :action="actionUrl"
      :multiple="multiple"
      :limit="limit"
      :headers="headers"
      :file-list="fileList"
      :on-exceed="handleExceed"
      :on-preview="handlePreview"
      :on-remove="handleRemove"
      :on-success="handleSuccess"
      :on-error="handleError"
      :before-upload="handleBeforeUpload"
    >
      <el-icon class="el-icon--upload"><UploadFilled /></el-icon>
      <div class="el-upload__text">将文件拖到此处，或<em>点击上传</em></div>
      <template #tip>
        <div class="el-upload__tip" style="color: #838fa1">{{ tip }}</div>
      </template>
    </el-upload>

    <el-dialog v-model="dialogVisible" append-to-body>
      <img v-if="type === 1" width="100%" :src="dialogImageUrl" alt="" />
      <video v-if="type === 2" width="100%" :src="dialogImageUrl" controls />
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { Plus, UploadFilled } from '@element-plus/icons-vue'
import storage from '@front/utils/storage'
import config from '@front/config'

const props = defineProps({
  tip: { type: String, default: '' },
  action: { type: String, default: '' },
  limit: { type: Number, default: 3 },
  multiple: { type: Boolean, default: false },
  fileUrls: { type: String, default: '' },
  type: { type: Number, default: 1 }
})

const emit = defineEmits(['change'])

const baseUrl = config.baseUrl
const dialogVisible = ref(false)
const dialogImageUrl = ref('')
const fileList = ref<any[]>([])
const fileUrlList = ref<string[]>([])
const headers = ref<Record<string, string>>({})

const actionUrl = computed(() => baseUrl + props.action)

function resolve(url: string) {
  const u = url.split('?')[0]
  return u.startsWith('http') ? u : baseUrl + u
}

function init() {
  if (props.fileUrls) {
    fileUrlList.value = props.fileUrls.split(',')
    const token = storage.get('frontToken')
    fileList.value = fileUrlList.value.map((url) => {
      const full = resolve(url)
      return { name: url, url: full + '?token=' + token }
    })
  } else {
    fileList.value = []
    fileUrlList.value = []
  }
}

function setFileList(list: any[]) {
  const token = storage.get('frontToken')
  const arr: any[] = []
  const urlArr: string[] = []
  list.forEach((item) => {
    const url = resolve(item.url)
    arr.push({ name: item.name, url: url + '?token=' + token })
    urlArr.push(url)
  })
  fileList.value = arr
  fileUrlList.value = urlArr
}

function handleBeforeUpload() {}

function handleSuccess(res: any, file: any, list: any[]) {
  if (res && res.code === 0) {
    list[list.length - 1].url = 'upload/' + res.file
    setFileList(list)
    emit('change', fileUrlList.value.join(','))
  } else {
    ElMessage.error(res.msg)
  }
}

function handleError() {
  ElMessage.error('文件上传失败')
}

function handleRemove(_file: any, list: any[]) {
  setFileList(list)
  emit('change', fileUrlList.value.join(','))
}

function handlePreview(file: any) {
  if (props.type > 2) {
    window.open(file.url)
    return
  }
  dialogImageUrl.value = file.url
  dialogVisible.value = true
}

function handleExceed() {
  ElMessage.warning(`最多上传${props.limit}张图片`)
}

watch(() => props.fileUrls, init)

headers.value = { Token: storage.get('frontToken') }
init()
</script>
