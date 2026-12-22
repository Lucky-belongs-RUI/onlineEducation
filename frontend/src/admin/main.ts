import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import store from './store'

import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import zhCn from 'element-plus/es/locale/lang/zh-cn'
import * as ElementPlusIconsVue from '@element-plus/icons-vue'

import '@admin/assets/css/style.scss'
// 管理端统一视觉规范：必须放在 element-plus 与 style.scss 之后
import '@admin/assets/css/theme.scss'

import * as echarts from 'echarts'
import 'echarts-wordcloud'

import http from '@admin/utils/http'
import base from '@admin/utils/base'
import api from '@admin/utils/api'
import storage from '@admin/utils/storage'
import md5 from 'js-md5'
import { isAuth, getCurDate, getCurDateTime } from '@admin/utils/utils'
import * as validate from '@admin/utils/validate'

import BreadCrumbs from '@admin/components/common/BreadCrumbs.vue'
import FileUpload from '@admin/components/common/FileUpload.vue'
import ExcelFileUpload from '@admin/components/common/ExcelFileUpload.vue'
import Editor from '@admin/components/common/Editor.vue'

import 'virtual:svg-icons-register'
import SvgIcon from '@admin/components/SvgIcon/index.vue'

const app = createApp(App)

// Element Plus 图标全局注册
for (const [key, component] of Object.entries(ElementPlusIconsVue)) {
  app.component(key, component)
}

app.use(store)
app.use(router)
app.use(ElementPlus, { locale: zhCn, size: 'default', zIndex: 3000 })

// 全局组件
app.component('BreadCrumbs', BreadCrumbs)
app.component('FileUpload', FileUpload)
app.component('ExcelFileUpload', ExcelFileUpload)
app.component('Editor', Editor)
app.component('SvgIcon', SvgIcon)

// 全局属性（对齐旧工程 Vue.prototype 挂载）
app.config.globalProperties.$validate = validate
app.config.globalProperties.$http = http
app.config.globalProperties.$echarts = echarts
app.config.globalProperties.$base = base.get()
app.config.globalProperties.$project = base.getProjectName()
app.config.globalProperties.$storage = storage
app.config.globalProperties.$api = api
app.config.globalProperties.$md5 = md5
app.config.globalProperties.isAuth = isAuth
app.config.globalProperties.getCurDateTime = getCurDateTime
app.config.globalProperties.getCurDate = getCurDate

app.mount('#app')
