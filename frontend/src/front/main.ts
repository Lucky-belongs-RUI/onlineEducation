import { createApp } from 'vue'
import { createPinia } from 'pinia'
import ElementPlus from 'element-plus'
import zhCn from 'element-plus/es/locale/lang/zh-cn'
import 'element-plus/dist/index.css'
import * as ElementPlusIconsVue from '@element-plus/icons-vue'

import App from './App.vue'
import router from './router'
import config from './config'
import validate from './utils/validate'
import { isAuth, isBackAuth, getCurDateTime, getCurDate } from './utils/system'

import Breadcrumb from '@front/components/Breadcrumb.vue'
import FileUpload from '@front/components/FileUpload.vue'
import Editor from '@front/components/Editor.vue'
import AppImage from '@front/components/AppImage.vue'

import '@front/assets/css/iconfont.css'
// 用户端统一视觉规范：必须放在 element-plus 样式之后
import '@front/assets/css/theme.scss'

const app = createApp(App)

for (const [key, component] of Object.entries(ElementPlusIconsVue)) {
  app.component(key, component as any)
}

app.use(createPinia())
app.use(router)
app.use(ElementPlus, { locale: zhCn })

app.component('Breadcrumb', Breadcrumb)
app.component('file-upload', FileUpload)
app.component('editor', Editor)
app.component('AppImage', AppImage)

app.config.globalProperties.$config = config
app.config.globalProperties.$validate = validate
app.config.globalProperties.isAuth = isAuth
app.config.globalProperties.isBackAuth = isBackAuth
app.config.globalProperties.getCurDateTime = getCurDateTime
app.config.globalProperties.getCurDate = getCurDate

app.mount('#app')
