<template>
  <div class="admin-auth">
    <aside class="auth-side">
      <div class="side-brand">
        <span class="brand-mark">
          <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="#0d0d0d" stroke-width="1.7" stroke-linecap="square">
            <path d="M2.5 8.6 12 4.4l9.5 4.2L12 12.8 2.5 8.6Z" />
            <path d="M6.4 11.1v4.4c0 1.6 2.5 2.9 5.6 2.9s5.6-1.3 5.6-2.9v-4.4" />
          </svg>
        </span>
        <span>课栈 CourseStack</span>
      </div>

      <div class="side-quote">
        <h2>课程、订单与课件的<br />一体化后台管理</h2>
        <p>在这里维护课程信息、课程分类与课件资料，处理购买订单与支付状态，管理公告与互动交流内容。</p>
      </div>

      <div class="side-points">
        <span><i></i>课程与课件统一维护</span>
        <span><i></i>订单支付状态集中处理</span>
        <span><i></i>公告与论坛内容管理</span>
      </div>
    </aside>

    <main class="auth-main">
      <el-form class="login-form">
        <div class="title-container">管理端登录</div>
        <p class="sub-title">请使用管理员账号登录后台</p>

        <div class="list-item">
          <div class="lable">用户名</div>
          <input class="field" placeholder="请输入用户名" type="text" v-model="rulesForm.username" />
        </div>

        <div class="list-item">
          <div class="lable">密码</div>
          <input class="field" placeholder="请输入密码" type="password" v-model="rulesForm.password" @keyup.enter="login" />
        </div>

        <div v-if="roles.length > 1" class="list-item select">
          <div class="lable">角色</div>
          <el-select v-model="rulesForm.role" placeholder="请选择角色" class="role-select">
            <el-option v-for="item in roles" :key="item.roleName" :label="item.roleName" :value="item.roleName" />
          </el-select>
        </div>

        <div class="btn-wrap">
          <el-button type="primary" class="login-btn" @click="login">登录</el-button>
        </div>

        <div class="switch-wrap">
          <span class="switch-link" @click="toFrontLogin">切换到用户端登录 →</span>
        </div>
      </el-form>
    </main>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import menu from '@admin/utils/menu'
import storage from '@admin/utils/storage'
import http from '@admin/utils/http'

const router = useRouter()

const rulesForm = reactive({ username: '', password: '', role: '' })
const menus = ref<any[]>([])
const roles = ref<any[]>([])
let tableName = ''

onMounted(() => {
  menus.value = menu.list()
  roles.value = menus.value.filter((m) => m.hasBackLogin === '是')
})

function login() {
  if (!rulesForm.username) {
    ElMessage.error('请输入用户名')
    return
  }
  if (!rulesForm.password) {
    ElMessage.error('请输入密码')
    return
  }
  if (roles.value.length > 1) {
    if (!rulesForm.role) {
      ElMessage.error('请选择角色')
      return
    }
    const found = menus.value.find((m) => m.roleName === rulesForm.role)
    tableName = found ? found.tableName : ''
  } else {
    tableName = roles.value[0].tableName
    rulesForm.role = roles.value[0].roleName
  }
  loginPost()
}

function loginPost() {
  http({
    url: `${tableName}/login?username=${rulesForm.username}&password=${rulesForm.password}`,
    method: 'post'
  }).then(({ data }: any) => {
    if (data && data.code === 0) {
      storage.set('Token', data.token)
      storage.set('role', rulesForm.role)
      storage.set('sessionTable', tableName)
      storage.set('adminName', rulesForm.username)
      router.replace({ path: '/' })
    } else {
      ElMessage.error(data.msg)
    }
  })
}

function toFrontLogin() {
  window.location.href = '/#/login'
}
</script>

<style lang="scss" scoped>
.admin-auth {
  display: grid;
  grid-template-columns: 1fr 1fr;
  min-height: 100vh;
  background: #fff;
  font-family: 'Inter', 'PingFang SC', 'Microsoft YaHei', system-ui, -apple-system, sans-serif;
}

.auth-side {
  position: relative;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  min-height: 100vh;
  padding: 48px;
  background: #0d0d0d;
  color: #fff;
  overflow: hidden;
}

.auth-side::after {
  content: '';
  position: absolute;
  right: -140px;
  bottom: -140px;
  width: 380px;
  height: 380px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  border-radius: 50%;
}

.side-brand {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 15px;
  font-weight: 600;
  letter-spacing: 0.4px;
}

.brand-mark {
  display: grid;
  place-items: center;
  width: 32px;
  height: 32px;
  background: #fff;
}

.side-quote {
  position: relative;
  z-index: 1;
  max-width: 420px;
}

.side-quote h2 {
  margin: 0;
  font-size: 34px;
  font-weight: 650;
  line-height: 1.35;
  letter-spacing: -0.6px;
}

.side-quote p {
  margin: 16px 0 0;
  font-size: 13px;
  line-height: 1.9;
  color: rgba(255, 255, 255, 0.62);
}

.side-points {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  gap: 14px;
  font-size: 13px;
  color: rgba(255, 255, 255, 0.75);
}

.side-points span {
  display: flex;
  align-items: center;
  gap: 10px;
}

.side-points i {
  width: 6px;
  height: 6px;
  background: #10b981;
  flex: none;
}

.auth-main {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 48px 24px;
}

.login-form {
  /* 覆盖全局 style.scss 中遗留的绝对定位版本 */
  position: static;
  height: auto;
  padding: 0;
  background: transparent;
  font-weight: normal;
  width: 100%;
  max-width: 380px;
}

.title-container {
  font-size: 26px;
  font-weight: 650;
  letter-spacing: -0.4px;
  color: #0d0d0d;
}

.sub-title {
  margin: 8px 0 32px;
  font-size: 13px;
  color: #8e8e93;
}

.list-item {
  margin-bottom: 18px;

  .lable {
    margin-bottom: 8px;
    font-size: 13px;
    color: #5d5d5d;
    text-align: left;
  }

  .field {
    width: 100%;
    height: 44px;
    padding: 0 12px;
    border: 1px solid #e5e5e5;
    border-radius: 0;
    color: #0d0d0d;
    background: #fff;
    font-size: 14px;
    outline: none;
    transition: border-color 0.15s ease;
  }

  .field:focus {
    border-color: #0d0d0d;
  }

  .role-select {
    width: 100%;
  }
}

.btn-wrap {
  margin-top: 28px;
}

.login-btn {
  width: 100%;
  height: 46px;
  border: 0;
  border-radius: 0;
  color: #fff;
  background: #0d0d0d;
  font-size: 15px;
}

.login-btn:hover {
  background: #2b2b2b;
}

.switch-wrap {
  margin-top: 20px;
  text-align: right;
}

.switch-link {
  cursor: pointer;
  color: #5d5d5d;
  font-size: 13px;
}

.switch-link:hover {
  color: #0d0d0d;
}

:deep(.el-select__wrapper) {
  border-radius: 0;
  min-height: 44px;
  box-shadow: 0 0 0 1px #e5e5e5 inset;
}

:deep(.el-select__wrapper.is-focused) {
  box-shadow: 0 0 0 1px #0d0d0d inset;
}

@media (max-width: 900px) {
  .admin-auth {
    grid-template-columns: 1fr;
  }

  .auth-side {
    display: none;
  }
}
</style>
