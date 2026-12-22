<template>
  <div class="fe-auth">
    <aside class="fe-auth-side">
      <div class="fe-auth-brand">
        <div class="fe-brand-mark" style="background: #fff; color: #0d0d0d">
          <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="#0d0d0d" stroke-width="1.7" stroke-linecap="square">
            <path d="M2.5 8.6 12 4.4l9.5 4.2L12 12.8 2.5 8.6Z" />
            <path d="M6.4 11.1v4.4c0 1.6 2.5 2.9 5.6 2.9s5.6-1.3 5.6-2.9v-4.4" />
          </svg>
        </div>
        <span>课栈 CourseStack</span>
      </div>

      <div class="fe-auth-quote">
        <h2>把课程、课件与学习记录<br />放在同一个地方</h2>
        <p>登录后可购买课程、下载课件资料，并在互动交流区参与讨论。所有学习资料长期保留，随时回来继续。</p>
      </div>

      <div class="fe-auth-points">
        <div class="fe-auth-point"><i></i><span>课程详情与课件目录一目了然</span></div>
        <div class="fe-auth-point"><i></i><span>在线下单与支付，购买后立即解锁</span></div>
        <div class="fe-auth-point"><i></i><span>个人中心统一管理订单与收藏</span></div>
      </div>
    </aside>

    <main class="fe-auth-main">
      <div class="fe-auth-box">
        <h1 class="fe-auth-title">登录</h1>
        <p class="fe-auth-desc">使用账号密码登录，开始你的课程学习。</p>

        <el-form ref="loginFormRef" :model="loginForm" :rules="rules" @submit.prevent>
          <div class="fe-auth-field">
            <label class="fe-auth-label">账号</label>
            <el-form-item prop="username">
              <el-input v-model="loginForm.username" placeholder="请输入账号" size="large" />
            </el-form-item>
          </div>

          <div class="fe-auth-field">
            <label class="fe-auth-label">密码</label>
            <el-form-item prop="password">
              <el-input
                v-model="loginForm.password"
                type="password"
                placeholder="请输入密码"
                size="large"
                show-password
                @keydown.enter="submitForm"
              />
            </el-form-item>
          </div>

          <div v-if="roles.length > 1" class="fe-auth-field">
            <label class="fe-auth-label">登录身份</label>
            <el-form-item>
              <el-select v-model="loginForm.tableName" placeholder="请选择角色" size="large" style="width: 100%" @change="selectChange">
                <el-option v-for="(item, index) in roles" :key="index" :label="item.roleName" :value="item.tableName" />
              </el-select>
            </el-form-item>
          </div>

          <el-button type="primary" size="large" class="auth-submit" @click="submitForm">登录</el-button>

          <div class="fe-auth-extra">
            <span class="link" @click="resetForm">重置表单</span>
            <span class="link" @click="toAdminLogin">管理员登录 →</span>
          </div>

          <div class="fe-auth-links">
            <template v-for="(item, index) in roles" :key="index">
              <router-link
                v-if="item.hasFrontRegister === '是'"
                :to="{ path: '/register', query: { role: item.tableName, pageFlag: 'register' } }"
              >
                还没有账号？注册{{ item.roleName.replace('注册', '') }}
              </router-link>
            </template>
            <router-link to="/index/home">先随便逛逛，返回首页</router-link>
          </div>
        </el-form>
      </div>
    </main>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import menu from '@front/config/menu'
import http from '@front/utils/http'

const router = useRouter()
const loginFormRef = ref<FormInstance>()
const roles = menu.list().filter((r) => r.hasFrontLogin === '是')
let role = ''

const loginForm = reactive({ username: '', password: '', tableName: '', code: '' })

const rules = {
  username: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}

function selectChange(e: string) {
  const r = roles.find((x) => x.tableName === e)
  if (r) role = r.roleName
}

function submitForm() {
  if (roles.length !== 1) {
    if (!role) {
      ElMessage.error('请选择登录用户类型')
      return
    }
  } else {
    role = roles[0].roleName
    loginForm.tableName = roles[0].tableName
  }
  loginPost()
}

function resetForm() {
  loginFormRef.value?.resetFields()
}

function toAdminLogin() {
  window.location.href = '/admin.html#/login'
}

function loginPost() {
  loginFormRef.value!.validate((valid) => {
    if (!valid) return
    http.get(`${loginForm.tableName}/login`, { params: loginForm }).then((res: any) => {
      if (res.data.code === 0) {
        localStorage.setItem('frontToken', res.data.token)
        localStorage.setItem('UserTableName', loginForm.tableName)
        localStorage.setItem('username', loginForm.username)
        localStorage.setItem('frontSessionTable', loginForm.tableName)
        localStorage.setItem('frontRole', role)
        localStorage.setItem('keyPath', '0')
        // 同步会话信息，保证购买、收藏等操作能取到用户 id
        http.get(`${loginForm.tableName}/session`).then((r: any) => {
          if (r.data.code === 0 && r.data.data) {
            localStorage.setItem('sessionForm', JSON.stringify(r.data.data))
            localStorage.setItem('frontUserid', r.data.data.id)
            const hp = r.data.data.touxiang || r.data.data.headportrait
            if (hp) localStorage.setItem('frontHeadportrait', hp)
          }
          router.push('/')
          ElMessage({ message: '登录成功', type: 'success', duration: 1500 })
        })
      } else {
        ElMessage.error(res.data.msg)
      }
    })
  })
}
</script>

<style scoped>
.fe-auth-brand {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: 0.4px;
}

.auth-submit {
  width: 100%;
  height: 46px;
  font-size: 15px;
  margin-top: 8px;
}

.fe-auth-extra .link,
.fe-auth-links a {
  cursor: pointer;
}

:deep(.el-form-item) {
  margin-bottom: 0;
}
</style>
