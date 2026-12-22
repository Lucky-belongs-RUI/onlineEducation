<template>
  <div>
    <el-upload
      class="avatar-uploader"
      :action="actionUrl"
      name="file"
      :headers="headers"
      :show-file-list="false"
      :on-success="uploadSuccess"
      :on-error="uploadError"
      :before-upload="beforeUpload"
    ></el-upload>

    <quill-editor
      ref="quillRef"
      v-model:content="inner"
      content-type="html"
      :options="editorOption"
      @ready="onReady"
      @blur="onBlur"
      @focus="onFocus"
    />
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { QuillEditor } from '@vueup/vue-quill'
import '@vueup/vue-quill/dist/vue-quill.snow.css'
import config from '@front/config'
import storage from '@front/utils/storage'

const toolbarOptions = [
  ['bold', 'italic', 'underline', 'strike'],
  ['blockquote', 'code-block'],
  [{ header: 1 }, { header: 2 }],
  [{ list: 'ordered' }, { list: 'bullet' }],
  [{ script: 'sub' }, { script: 'super' }],
  [{ indent: '-1' }, { indent: '+1' }],
  [{ size: ['small', false, 'large', 'huge'] }],
  [{ header: [1, 2, 3, 4, 5, 6, false] }],
  [{ color: [] }, { background: [] }],
  [{ font: [] }],
  [{ align: [] }],
  ['clean'],
  ['link', 'image', 'video']
]

const props = defineProps({
  modelValue: { type: String, default: '' },
  action: { type: String, default: '' },
  maxSize: { type: Number, default: 4000 }
})
const emit = defineEmits(['update:modelValue'])

const baseUrl = config.baseUrl
const quillRef = ref<InstanceType<typeof QuillEditor>>()
let quill: any = null
const inner = ref(props.modelValue || '')
const quillUpdateImg = ref(false)

const headers = computed(() => ({ Token: storage.get('frontToken') }))
const actionUrl = computed(() => baseUrl + props.action)

const editorOption = {
  placeholder: '',
  theme: 'snow',
  modules: {
    toolbar: {
      container: toolbarOptions,
      handlers: {
        image(value: boolean) {
          if (value) {
            document.querySelector('.avatar-uploader input')?.dispatchEvent(new MouseEvent('click'))
          } else {
            quill.format('image', false)
          }
        }
      }
    }
  }
}

watch(
  () => props.modelValue,
  (val) => {
    if (val !== inner.value) inner.value = val || ''
  }
)
watch(inner, (val) => emit('update:modelValue', val))

function onReady(q: any) {
  quill = q
}
function onBlur() {}
function onFocus() {}

function beforeUpload() {
  quillUpdateImg.value = true
}

function uploadSuccess(res: any) {
  if (res.code === 0) {
    const length = quill.getSelection().index
    quill.insertEmbed(length, 'image', baseUrl + 'upload/' + res.file)
    quill.setSelection(length + 1)
  } else {
    ElMessage.error('图片插入失败')
  }
  quillUpdateImg.value = false
}

function uploadError() {
  quillUpdateImg.value = false
  ElMessage.error('图片插入失败')
}
</script>

<style>
.editor {
  line-height: normal !important;
}
.ql-container {
  height: 400px;
}
</style>
