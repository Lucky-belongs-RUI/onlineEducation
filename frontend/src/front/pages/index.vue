<template>
  <div class="fe-shell">
    <header class="fe-header">
      <div class="fe-header-inner">
        <div class="fe-brand" @click="goMenu('/index/home')">
          <div class="fe-brand-mark">
            <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="#fff" stroke-width="1.7" stroke-linecap="square">
              <path d="M2.5 8.6 12 4.4l9.5 4.2L12 12.8 2.5 8.6Z" />
              <path d="M6.4 11.1v4.4c0 1.6 2.5 2.9 5.6 2.9s5.6-1.3 5.6-2.9v-4.4" />
            </svg>
          </div>
          <div class="fe-brand-name">
            课栈
            <span class="fe-brand-sub">CourseStack</span>
          </div>
        </div>

        <nav class="fe-nav">
          <a class="fe-nav-link" :class="{ 'is-active': isHome }" @click="goMenu('/index/home')">首页</a>
          <a
            v-for="(m, index) in menuList"
            :key="index"
            class="fe-nav-link"
            :class="{ 'is-active': isActive(m.url) }"
            @click="goMenu(m.url)"
          >
            {{ m.name }}
          </a>
        </nav>

        <div class="fe-actions">
          <template v-if="Token">
            <el-dropdown trigger="click" @command="handleCommand">
              <div class="fe-user">
                <span class="fe-avatar-wrap">
                  <AppImage :src="headportrait || avator" alt="头像" />
                </span>
                <span class="fe-user-name">{{ username }}</span>
                <el-icon color="#8e8e93"><ArrowDown /></el-icon>
              </div>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item v-if="notAdmin" command="center">个人中心</el-dropdown-item>
                  <el-dropdown-item v-if="notAdmin" command="orders">我的订单</el-dropdown-item>
                  <el-dropdown-item v-if="notAdmin" command="storeup">我的收藏</el-dropdown-item>
                  <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </template>
          <el-button v-else type="primary" @click="toLogin">登录 / 注册</el-button>
        </div>
      </div>
    </header>

    <main class="fe-main">
      <section v-if="isHome" class="fe-hero">
        <el-carousel v-if="carouselList.length" height="440px" :interval="5000" arrow="hover" indicator-position="outside">
          <el-carousel-item v-for="item in carouselList" :key="item.id">
            <div class="fe-hero-slide" @click="carouselClick(item.url)">
              <AppImage :src="item.value" :alt="item.name || '轮播图'" />
              <div class="fe-hero-mask"></div>
            </div>
          </el-carousel-item>
        </el-carousel>
        <div v-else class="fe-hero-slide" style="background: #0d0d0d">
          <div class="fe-hero-mask"></div>
        </div>

        <div class="fe-hero-content">
          <div class="fe-hero-eyebrow">Course · Learning · Practice</div>
          <h1 class="fe-hero-title">系统化课程与课件资料，<br />让学习真正可以落地</h1>
          <p class="fe-hero-desc">
            浏览课程分类，查看课程详情与课件目录，完成购买后即可解锁全部学习资料，并在互动交流区与同学一起讨论。
          </p>
          <div class="fe-hero-actions">
            <button class="fe-btn-light" type="button" @click="goMenu('/index/kechengxinxi')">
              浏览全部课程
              <el-icon><Right /></el-icon>
            </button>
            <button class="fe-btn-ghost-light" type="button" @click="goMenu('/index/forum')">进入互动交流</button>
          </div>
        </div>
      </section>

      <router-view id="scrollView" />
    </main>

    <footer v-if="isHome" class="fe-footer">
      <div class="fe-footer-inner">
        <div class="fe-footer-brand">
          <div class="fe-footer-title">课栈 CourseStack</div>
          <p class="fe-footer-desc">
            面向课程售卖与学习场景的一体化平台：课程选购、限量名额、课件资料、订单支付与学习交流，全流程在同一处完成。
          </p>
        </div>
        <div class="fe-footer-links">
          <div class="fe-footer-col">
            <h4>快速入口</h4>
            <a @click="goMenu('/index/home')">首页</a>
            <a @click="goMenu('/index/kechengxinxi')">线上课程</a>
            <a @click="goMenu('/index/xianxiakecheng')">线下课程</a>
            <a @click="goMenu('/index/ai')">AI 助理</a>
            <a @click="goMenu('/index/forum')">互动交流</a>
            <a @click="goMenu('/index/news')">公告信息</a>
          </div>
          <div class="fe-footer-col">
            <h4>学习支持</h4>
            <a @click="goMenu('/index/center')">个人中心</a>
            <a @click="goMenu('/index/goumaixinxi?centerType=1')">购买记录</a>
            <a @click="goStoreup">我的收藏</a>
          </div>
          <div class="fe-footer-col">
            <h4>账号</h4>
            <a @click="toLogin">登录 / 注册</a>
            <a @click="goMenu('/index/aboutus')">关于我们</a>
          </div>
        </div>
      </div>
      <div class="fe-footer-bottom">© 2026 课栈 CourseStack · 课程售卖与学习服务</div>
    </footer>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import http from '@front/utils/http'
import config from '@front/config'
import avator from '@front/assets/avator.png'
import AppImage from '@front/components/AppImage.vue'

const route = useRoute()
const router = useRouter()

const carouselList = ref<any[]>([])
const menuList = config.indexNav
const headportrait = ref(localStorage.getItem('frontHeadportrait') || '')
const Token = ref(localStorage.getItem('frontToken'))
const username = ref(localStorage.getItem('username'))
const notAdmin = ref(localStorage.getItem('frontSessionTable') !== '"users"')

const isHome = computed(() => route.path === '/index/home')

function isActive(url: string) {
  return route.path.startsWith(url)
}

function getSession() {
  const table = localStorage.getItem('UserTableName')
  if (!table) return
  http.get(`${table}/session`).then((res: any) => {
    if (res.data.code === 0) {
      localStorage.setItem('sessionForm', JSON.stringify(res.data.data))
      localStorage.setItem('frontUserid', res.data.data.id)
      if (res.data.data.vip) localStorage.setItem('vip', res.data.data.vip)
      const hp = res.data.data.touxiang || res.data.data.headportrait
      if (hp) {
        headportrait.value = hp
        localStorage.setItem('frontHeadportrait', hp)
      }
    }
  })
}

function handleSelect(keyPath: string) {
  if (keyPath) localStorage.setItem('keyPath', keyPath)
}

function toLogin() {
  router.push('/login')
}

function goStoreup() {
  localStorage.setItem('storeupType', '1')
  goMenu('/index/storeup')
}

function handleCommand(command: string) {
  if (command === 'center') goMenu('/index/center')
  if (command === 'orders') goMenu('/index/goumaixinxi?centerType=1')
  if (command === 'storeup') goStoreup()
  if (command === 'logout') logout()
}

function logout() {
  localStorage.clear()
  Token.value = ''
  router.push('/index/home')
  ElMessage({ message: '登出成功', type: 'success', duration: 1000 })
}

function getCarousel() {
  http.get('config/list', { params: { page: 1, limit: 3 } }).then((res: any) => {
    if (res.data.code === 0) carouselList.value = res.data.data.list
  })
}

function carouselClick(url: string) {
  if (!url) return
  if (url.indexOf('https') !== -1) window.open(url)
  else router.push(url)
}

function goMenu(path: string) {
  router.push(path)
}

watch(
  () => route.path,
  () => {
    Token.value = localStorage.getItem('frontToken')
    if (route.path !== '/index/home') {
      const el = document.getElementById('scrollView')
      if (el) window.scrollTo(0, el.offsetTop)
    } else {
      window.scrollTo(0, 0)
    }
  }
)

onMounted(() => {
  getCarousel()
  if (localStorage.getItem('frontToken')) getSession()
  window.addEventListener('front:token-expired', onTokenExpired)
})

onUnmounted(() => {
  window.removeEventListener('front:token-expired', onTokenExpired)
})

// 登录态被服务端判定失效时，仅提示一次，不强制跳转
function onTokenExpired() {
  Token.value = ''
  headportrait.value = ''
  ElMessage({ message: '登录状态已失效，请重新登录', type: 'warning', duration: 2500 })
}
</script>

<style scoped>
:deep(.el-carousel) {
  background: #0d0d0d;
}

:deep(.el-carousel__arrow) {
  width: 40px;
  height: 40px;
  border-radius: 0;
  background: rgba(255, 255, 255, 0.16);
}

:deep(.el-carousel__arrow:hover) {
  background: rgba(255, 255, 255, 0.28);
}

:deep(.el-carousel__indicators--outside) {
  position: absolute;
  bottom: 14px;
  left: 0;
  right: 0;
}

:deep(.el-carousel__indicator button) {
  width: 26px;
  height: 2px;
  border-radius: 0;
  background: rgba(255, 255, 255, 0.4);
}

:deep(.el-carousel__indicator.is-active button) {
  background: #fff;
}
</style>
