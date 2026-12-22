<template>
  <div>
    <el-upload
      v-if="type === 1"
      ref="uploadRef"
      :action="actionUrl"
      list-type="picture-card"
      :multiple="multiple"
      :limit="limit"
      :headers="myHeaders"
      :file-list="fileList"
      :on-exceed="handleExceed"
      :on-preview="handleUploadPreview"
      :on-remove="handleRemove"
      :on-success="handleUploadSuccess"
      :on-error="handleUploadErr"
      :before-upload="handleBeforeUpload"
    >
      <el-icon><Plus /></el-icon>
      <template #tip>
        <div class="el-upload__tip" style="color: #838fa1">{{ tip }}</div>
      </template>
    </el-upload>
    <el-upload
      v-else
      ref="uploadRef"
      drag
      :action="actionUrl"
      :multiple="multiple"
      :limit="limit"
      :headers="myHeaders"
      :file-list="fileList"
      :on-exceed="handleExceed"
      :on-preview="handleUploadPreview"
      :on-remove="handleRemove"
      :on-success="handleUploadSuccess"
      :on-error="handleUploadErr"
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
import { computed, onMounted, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { Plus, UploadFilled } from '@element-plus/icons-vue'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'

interface UploadFileItem {
  name: string | number
  url: string
}

const props = defineProps({
  tip: { type: String, default: '' },
  action: { type: String, default: 'file/upload' },
  limit: { type: Number, default: 3 },
  multiple: { type: Boolean, default: false },
  fileUrls: { type: String, default: '' },
  type: { type: Number, default: 1 }
})

const emit = defineEmits(['change'])

const uploadRef = ref()
const dialogVisible = ref(false)
const dialogImageUrl = ref('')
const fileList = ref<UploadFileItem[]>([])
const fileUrlList = ref<string[]>([])
const myHeaders = ref<Record<string, string>>({})

const actionUrl = computed(() => `/${base.get().name}/` + props.action)

function init() {
  if (props.fileUrls) {
    fileUrlList.value = props.fileUrls.split(',')
    const fileArray: UploadFileItem[] = fileUrlList.value.map((item, index) => ({
      name: index,
      url: item
    }))
    setFileList(fileArray)
  } else {
    fileList.value = []
    fileUrlList.value = []
  }
}

function handleBeforeUpload() {}

function handleUploadSuccess(res: any, file: any, list: any) {
  if (res && res.code === 0) {
    list[list.length - 1]['url'] = 'upload/' + res.file
    setFileList(list)
    emit('change', fileUrlList.value.join(','))
  } else {
    ElMessage.error(res.msg)
  }
}

function handleUploadErr() {
  ElMessage.error('文件上传失败')
}

function handleRemove(_file: any, list: any) {
  setFileList(list)
  emit('change', fileUrlList.value.join(','))
}

function handleUploadPreview(file: any) {
  if (props.type > 2) {
    window.open(file.url)
    return false
  }
  dialogImageUrl.value = file.url
  dialogVisible.value = true
}

function handleExceed() {
  ElMessage.warning(`最多上传${props.limit}张图片`)
}

function setFileList(list: any[]) {
  const fileArray: UploadFileItem[] = []
  const fileUrlArray: string[] = []
  const token = storage.get('token')
  list.forEach((item) => {
    let url = item.url.split('?')[0]
    if (!url.startsWith('http')) {
      url = base.get().url + url
    }
    fileArray.push({ name: item.name, url: url + '?token=' + token })
    fileUrlArray.push(url)
  })
  fileList.value = fileArray
  fileUrlList.value = fileUrlArray
}

onMounted(() => {
  init()
  myHeaders.value = { Token: storage.get('Token') }
})

watch(
  () => props.fileUrls,
  () => init()
)
</script>

<style lang="scss" scoped></style>
