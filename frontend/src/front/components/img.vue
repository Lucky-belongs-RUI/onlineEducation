<template>
  <el-dialog v-model="visible" title="拍照上传" width="1065px">
    <div class="box">
      <video id="videoCamera" class="canvas" :width="videoWidth" :height="videoHeight" autoplay />
      <canvas id="canvasCamera" class="canvas" :width="videoWidth" :height="videoHeight" />
    </div>
    <template #footer>
      <div style="display: flex">
        <el-upload :action="actionUrl" :on-success="uploadSuccess" :show-file-list="false" accept=".jpg,.png,.jpge" style="margin-right: 10px">
          <el-button size="small" :icon="Upload">上传图片</el-button>
        </el-upload>
        <el-button size="small" :icon="Camera" @click="drawImage">拍照</el-button>
        <el-button v-if="os" size="small" :icon="VideoCamera" @click="getCompetence">打开摄像头</el-button>
        <el-button v-else size="small" :icon="SwitchButton" @click="stopNavigator">关闭摄像头</el-button>
        <el-button size="small" :icon="Refresh" @click="resetCanvas">重置</el-button>
        <el-button size="small" :icon="CircleClose" @click="onCancel">完成</el-button>
      </div>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { ElMessage, ElNotification } from 'element-plus'
import { Upload, Camera, VideoCamera, SwitchButton, Refresh, CircleClose } from '@element-plus/icons-vue'
import http from '@front/utils/http'
import config from '@front/config'

const emit = defineEmits(['imgChange'])

const baseUrl = config.baseUrl
const visible = ref(false)
const os = ref(false)
let thisVideo: any = null
let thisContext: any = null
let thisCanvas: any = null
const videoWidth = 500
const videoHeight = 400
let imgSrc = ''

const actionUrl = computed(() => baseUrl + 'file/upload')

function onTake() {
  visible.value = true
  getCompetence()
}

function onCancel() {
  uploadImg()
  visible.value = false
  stopNavigator()
}

function uploadSuccess(e: any) {
  visible.value = false
  emit('imgChange', e.file)
}

function base64toFile(dataurl: string, filename = 'file') {
  const arr = dataurl.split(',')
  const mime = arr[0].match(/:(.*?);/)![1]
  const suffix = mime.split('/')[1]
  let bstr = atob(arr[1])
  let n = bstr.length
  const u8arr = new Uint8Array(n)
  while (n--) u8arr[n] = bstr.charCodeAt(n)
  return new File([u8arr], `${filename}.${suffix}`, { type: mime })
}

function uploadImg() {
  if (!imgSrc) return
  const param = new FormData()
  param.append('file', base64toFile(imgSrc))
  http.post('file/upload', param).then((res: any) => emit('imgChange', res.data.file))
}

function getCompetence() {
  setTimeout(() => {
    os.value = false
    thisCanvas = document.getElementById('canvasCamera')
    thisContext = thisCanvas.getContext('2d')
    thisVideo = document.getElementById('videoCamera')
    if (!(navigator as any).mediaDevices) (navigator as any).mediaDevices = {}
    const constraints = {
      audio: false,
      video: { width: videoWidth, height: videoHeight, transform: 'scaleX(-1)' }
    }
    navigator.mediaDevices.getUserMedia(constraints).then((stream) => {
      thisVideo.srcObject = stream
      thisVideo.onloadedmetadata = () => thisVideo.play()
    }).catch(() => {
      ElNotification({ title: '警告', message: '没有开启摄像头权限或浏览器版本不兼容.', type: 'warning' })
    })
  }, 100)
}

function drawImage() {
  thisContext.drawImage(thisVideo, 0, 0, videoWidth, videoHeight)
  imgSrc = thisCanvas.toDataURL('image/png')
}

function clearCanvas(id: string) {
  const c = document.getElementById(id) as HTMLCanvasElement
  c.getContext('2d')!.clearRect(0, 0, c.width, c.height)
}

function resetCanvas() {
  imgSrc = ''
  clearCanvas('canvasCamera')
}

function stopNavigator() {
  if (thisVideo && thisVideo.srcObject) {
    thisVideo.srcObject.getTracks()[0].stop()
    os.value = true
  }
}

defineExpose({ onTake })
</script>
