<template>
  <el-dialog title="拍照上传" v-model="visible" width="1065px">
    <div class="box">
      <video id="videoCamera" class="canvas" :width="videoWidth" :height="videoHeight" autoplay></video>
      <canvas id="canvasCamera" class="canvas" :width="videoWidth" :height="videoHeight"></canvas>
    </div>
    <template #footer>
      <div style="display: flex">
        <el-upload
          :action="baseUrl + 'file/upload'"
          :on-success="uploadSuccess"
          :show-file-list="false"
          accept=".jpg,.png,.jpge"
          style="margin-right: 10px"
        >
          <el-button size="small">
            <el-icon><Upload /></el-icon>&nbsp;上传图片
          </el-button>
        </el-upload>
        <el-button @click="drawImage" size="small" style="margin-right: 10px">
          <el-icon><Camera /></el-icon>&nbsp;拍照
        </el-button>
        <el-button v-if="os" @click="getCompetence" size="small" style="margin-right: 10px">
          <el-icon><VideoCamera /></el-icon>&nbsp;打开摄像头
        </el-button>
        <el-button v-else @click="stopNavigator" size="small" style="margin-right: 10px">
          <el-icon><SwitchButton /></el-icon>&nbsp;关闭摄像头
        </el-button>
        <el-button @click="resetCanvas" size="small" style="margin-right: 10px">
          <el-icon><Refresh /></el-icon>&nbsp;重置
        </el-button>
        <el-button @click="onCancel" size="small">
          <el-icon><CircleClose /></el-icon>&nbsp;完成
        </el-button>
      </div>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { nextTick, ref } from 'vue'
import { ElNotification } from 'element-plus'
import {
  Upload, Camera, VideoCamera, SwitchButton, Refresh, CircleClose
} from '@element-plus/icons-vue'
import http from '@admin/utils/http'
import base from '@admin/utils/base'

const emit = defineEmits(['imgChange'])

const baseUrl = `/${base.get().name}/`
const visible = ref(false)
const os = ref(false)
let thisVideo: any = null
let thisContext: any = null
let thisCancas: any = null
const videoWidth = 500
const videoHeight = 400
let imgSrc = ''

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

function uploadImg() {
  if (!imgSrc) return
  const param = new FormData()
  param.append('file', base64toFile(imgSrc))
  http.post('file/upload', param).then((res: any) => {
    emit('imgChange', res.data.file)
  })
}

function base64toFile(dataurl: string, filename = 'file') {
  const arr = dataurl.split(',')
  const mime = arr[0].match(/:(.*?);/)![1]
  const suffix = mime.split('/')[1]
  let bstr = atob(arr[1])
  let n = bstr.length
  const u8arr = new Uint8Array(n)
  while (n--) {
    u8arr[n] = bstr.charCodeAt(n)
  }
  return new File([u8arr], `${filename}.${suffix}`, { type: mime })
}

function getCompetence() {
  nextTick(() => {
    os.value = false
    thisCancas = document.getElementById('canvasCamera')
    thisContext = thisCancas.getContext('2d')
    thisVideo = document.getElementById('videoCamera')

    const nav = navigator as any
    if (nav.mediaDevices === undefined) {
      nav.mediaDevices = {}
    }
    if (nav.mediaDevices.getUserMedia === undefined) {
      nav.mediaDevices.getUserMedia = function (constraints: any) {
        const getUserMedia = nav.webkitGetUserMedia || nav.mozGetUserMedia || nav.getUserMedia
        if (!getUserMedia) {
          return Promise.reject(new Error('getUserMedia is not implemented in this browser'))
        }
        return new Promise((resolve, reject) => {
          getUserMedia.call(navigator, constraints, resolve, reject)
        })
      }
    }

    const constraints = {
      audio: false,
      video: { width: videoWidth, height: videoHeight, transform: 'scaleX(-1)' }
    }

    nav.mediaDevices.getUserMedia(constraints).then((stream: any) => {
      if ('srcObject' in thisVideo) {
        thisVideo.srcObject = stream
      } else {
        thisVideo.src = window.URL.createObjectURL(stream)
      }
      thisVideo.onloadedmetadata = () => thisVideo.play()
    }).catch(() => {
      ElNotification({
        title: '警告',
        message: '没有开启摄像头权限或浏览器版本不兼容.',
        type: 'warning'
      })
    })
  })
}

function drawImage() {
  thisContext.drawImage(thisVideo, 0, 0, videoWidth, videoHeight)
  imgSrc = thisCancas.toDataURL('image/png')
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
  if (thisVideo && thisVideo !== null) {
    thisVideo.srcObject.getTracks()[0].stop()
    os.value = true
  }
}

defineExpose({ onTake })
</script>

<style lang="scss" scoped>
.canvas {
  border: 1px solid #ccc;
  margin: 0 10px;
}
</style>
