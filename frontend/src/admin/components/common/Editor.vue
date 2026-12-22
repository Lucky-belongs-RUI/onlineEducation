<template>
  <div>
    <el-upload
      class="avatar-uploader"
      :action="actionUrl"
      name="file"
      :headers="header"
      :show-file-list="false"
      :on-success="uploadSuccess"
      :on-error="uploadError"
      :before-upload="beforeUpload"
    ></el-upload>

    <QuillEditor
      class="editor"
      ref="quillRef"
      v-model:content="content"
      content-type="html"
      :options="editorOption"
      @blur="onEditorBlur"
      @focus="onEditorFocus"
      @update:content="onEditorChange"
    />
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { QuillEditor } from '@vueup/vue-quill'
import '@vueup/vue-quill/dist/vue-quill.snow.css'
import storage from '@admin/utils/storage'
import base from '@admin/utils/base'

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
  action: { type: String, default: 'file/upload' },
  maxSize: { type: Number, default: 4000 }
})

const emit = defineEmits(['update:modelValue'])

const quillRef = ref()
const content = ref(props.modelValue)
const quillUpdateImg = ref(false)
const header = ref<Record<string, string>>({ Token: storage.get('Token') })

const actionUrl = computed(() => `/${base.get().name}/` + props.action)

const editorOption = {
  placeholder: '',
  theme: 'snow',
  modules: {
    toolbar: {
      container: toolbarOptions,
      handlers: {
        image: function (this: any, value: boolean) {
          if (value) {
            const el = document.querySelector('.avatar-uploader input') as HTMLElement
            el && el.click()
          } else {
            this.quill.format('image', false)
          }
        }
      }
    }
  }
}

watch(
  () => props.modelValue,
  (val) => {
    if (val !== content.value) content.value = val
  }
)

function onEditorBlur() {}
function onEditorFocus() {}
function onEditorChange() {
  emit('update:modelValue', content.value)
}

function beforeUpload() {
  quillUpdateImg.value = true
}

function uploadSuccess(res: any) {
  const quill = quillRef.value.getQuill()
  if (res.code === 0) {
    const length = quill.getSelection().index
    quill.insertEmbed(length, 'image', base.get().url + 'upload/' + res.file)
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
.ql-snow .ql-tooltip[data-mode='link']::before {
  content: '请输入链接地址:';
}
.ql-snow .ql-tooltip.ql-editing a.ql-action::after {
  border-right: 0px;
  content: '保存';
  padding-right: 0px;
}
.ql-snow .ql-tooltip[data-mode='video']::before {
  content: '请输入视频地址:';
}
.ql-container {
  height: 400px;
}
.ql-snow .ql-picker.ql-size .ql-picker-label::before,
.ql-snow .ql-picker.ql-size .ql-picker-item::before {
  content: '14px';
}
.ql-snow .ql-picker.ql-size .ql-picker-label[data-value='small']::before,
.ql-snow .ql-picker.ql-size .ql-picker-item[data-value='small']::before {
  content: '10px';
}
.ql-snow .ql-picker.ql-size .ql-picker-label[data-value='large']::before,
.ql-snow .ql-picker.ql-size .ql-picker-item[data-value='large']::before {
  content: '18px';
}
.ql-snow .ql-picker.ql-size .ql-picker-label[data-value='huge']::before,
.ql-snow .ql-picker.ql-size .ql-picker-item[data-value='huge']::before {
  content: '32px';
}
.ql-snow .ql-picker.ql-header .ql-picker-label::before,
.ql-snow .ql-picker.ql-header .ql-picker-item::before {
  content: '文本';
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value='1']::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value='1']::before {
  content: '标题1';
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value='2']::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value='2']::before {
  content: '标题2';
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value='3']::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value='3']::before {
  content: '标题3';
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value='4']::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value='4']::before {
  content: '标题4';
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value='5']::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value='5']::before {
  content: '标题5';
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value='6']::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value='6']::before {
  content: '标题6';
}
.ql-snow .ql-picker.ql-font .ql-picker-label::before,
.ql-snow .ql-picker.ql-font .ql-picker-item::before {
  content: '标准字体';
}
.ql-snow .ql-picker.ql-font .ql-picker-label[data-value='serif']::before,
.ql-snow .ql-picker.ql-font .ql-picker-item[data-value='serif']::before {
  content: '衬线字体';
}
.ql-snow .ql-picker.ql-font .ql-picker-label[data-value='monospace']::before,
.ql-snow .ql-picker.ql-font .ql-picker-item[data-value='monospace']::before {
  content: '等宽字体';
}
</style>
