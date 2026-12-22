<template>
  <div>
    <el-upload
      ref="uploadRef"
      :action="actionUrl"
      list-type="picture-card"
      accept=".xls,.xlsx"
      :limit="limit"
      :headers="myHeaders"
      :on-exceed="handleExceed"
      :on-preview="handleUploadPreview"
      :on-remove="handleRemove"
      :on-success="handleUploadSuccess"
      :on-error="handleUploadErr"
      :before-upload="handleBeforeUpload"
      :show-file-list="false"
    >
      <el-icon><Plus /></el-icon>
      <template #tip>
        <div class="el-upload__tip" style="color: #838fa1">{{ tip }}</div>
      </template>
    </el-upload>
    <el-dialog v-model="dialogVisible" append-to-body>
      <img width="100%" :src="dialogImageUrl" alt="" />
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'

const props = defineProps({
  tip: { type: String, default: '' },
  action: { type: String, default: 'file/upload' },
  limit: { type: Number, default: 3 },
  multiple: { type: Boolean, default: false },
  fileUrls: { type: String, default: '' }
})

const emit = defineEmits(['change'])

const uploadRef = ref()
const dialogVisible = ref(false)
const dialogImageUrl = ref('')
const fileList = ref<any[]>([])
const fileUrlList = ref<string[]>([])
const myHeaders = ref<Record<string, string>>({ Token: storage.get('Token') })

const actionUrl = computed(() => {
  fileList.value = []
  return `/${base.get().name}/` + props.action
})

function init() {
  if (props.fileUrls) {
    fileUrlList.value = props.fileUrls.split(',')
    const fileArray = fileUrlList.value.map((item, index) => ({ name: index, url: item }))
    setFileList(fileArray)
  }
}

function handleBeforeUpload() {}

function handleUploadSuccess(res: any, _file: any, list: any) {
  if (res && res.code === 0) {
    list[list.length - 1]['url'] = 'upload/' + res.file
    setFileList(list)
    emit('change', fileUrlList.value.join(','))
    ElMessage.success('文件导入成功')
  } else {
    ElMessage.error(res.msg)
  }
}

function handleUploadErr() {
  ElMessage.error('文件导入失败')
}

function handleRemove(_file: any, list: any) {
  setFileList(list)
  emit('change', fileUrlList.value.join(','))
}

function handleUploadPreview(file: any) {
  dialogImageUrl.value = file.url
  dialogVisible.value = true
}

function handleExceed() {
  ElMessage.warning(`最多上传${props.limit}张图片`)
}

function setFileList(list: any[]) {
  const fileArray: any[] = []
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

onMounted(init)
watch(() => props.fileUrls, init)
</script>

<style lang="scss" scoped></style>
