<template>
  <div class="fe-container fe-page">
    <div class="fe-account">
      <aside class="fe-account-side">
        <div class="fe-account-profile">
          <span class="fe-avatar-wrap profile-avatar">
            <AppImage :src="sessionForm.touxiang || avator" alt="头像" />
          </span>
          <div>
            <div class="fe-account-name">{{ sessionForm.xingming || sessionForm.zhanghao || username }}</div>
            <div class="fe-account-role">{{ roleLabel }}</div>
          </div>
        </div>

        <nav class="fe-account-nav">
          <div class="fe-account-group">账号</div>
          <div class="fe-account-link" :class="{ 'is-active': active === 'profile' }" @click="active = 'profile'">
            个人资料
          </div>
          <div class="fe-account-link" :class="{ 'is-active': active === 'password' }" @click="active = 'password'">
            修改密码
          </div>

          <template v-if="userTableName === 'yonghu'">
            <div class="fe-account-group">学习</div>
            <div class="fe-account-link" @click="goStoreup">
              我的收藏
              <el-icon><ArrowRight /></el-icon>
            </div>
            <div class="fe-account-link" @click="goMyForum">
              我的发布
              <el-icon><ArrowRight /></el-icon>
            </div>

            <div class="fe-account-group">业务管理</div>
            <div
              v-for="(item, index) in menuList"
              :key="index"
              class="fe-account-link"
              @click="goModule(item)"
            >
              {{ item.menu }}
              <el-icon><ArrowRight /></el-icon>
            </div>
          </template>
        </nav>
      </aside>

      <div class="fe-account-body">
        <div v-if="active === 'profile'" class="fe-panel">
          <div class="fe-panel-head">
            <span class="fe-panel-title">个人资料</span>
            <span class="panel-hint">账号为登录凭证，不可修改</span>
          </div>
          <div class="panel-body">
            <el-form ref="sessionFormRef" :model="sessionForm" :rules="rules" label-position="top">
              <div class="form-grid">
                <el-form-item label="账号" prop="zhanghao">
                  <el-input v-model="sessionForm.zhanghao" placeholder="账号" readonly />
                </el-form-item>
                <el-form-item label="姓名" prop="xingming">
                  <el-input v-model="sessionForm.xingming" placeholder="姓名" />
                </el-form-item>
                <el-form-item label="性别" prop="xingbie">
                  <el-select v-model="sessionForm.xingbie" placeholder="请选择性别" style="width: 100%">
                    <el-option v-for="(item, index) in xingbieOptions" :key="index" :label="item" :value="item" />
                  </el-select>
                </el-form-item>
                <el-form-item label="手机" prop="shouji">
                  <el-input v-model="sessionForm.shouji" placeholder="手机" />
                </el-form-item>
              </div>

              <el-form-item label="头像">
                <file-upload
                  tip="点击上传头像"
                  action="file/upload"
                  :limit="1"
                  :multiple="true"
                  :file-urls="sessionForm.touxiang || ''"
                  @change="(v: string) => (sessionForm.touxiang = v)"
                />
              </el-form-item>

              <div class="fe-form-actions">
                <el-button type="primary" @click="onSubmit">保存资料</el-button>
                <el-button @click="logout">退出登录</el-button>
              </div>
            </el-form>
          </div>
        </div>

        <div v-else class="fe-panel">
          <div class="fe-panel-head">
            <span class="fe-panel-title">修改密码</span>
            <span class="panel-hint">修改后下次登录生效</span>
          </div>
          <div class="panel-body">
            <el-form ref="passwordFormRef" :model="passwordForm" :rules="passwordRules" label-position="top" class="password-form">
              <el-form-item label="原密码" prop="password">
                <el-input v-model="passwordForm.password" type="password" placeholder="原密码" show-password />
              </el-form-item>
              <el-form-item label="新密码" prop="newpassword">
                <el-input v-model="passwordForm.newpassword" type="password" placeholder="新密码" show-password />
              </el-form-item>
              <el-form-item label="确认密码" prop="repassword">
                <el-input v-model="passwordForm.repassword" type="password" placeholder="确认密码" show-password />
              </el-form-item>
              <div class="fe-form-actions">
                <el-button type="primary" @click="updatePassword">确认修改</el-button>
              </div>
            </el-form>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import menu from '@front/config/menu'
import http from '@front/utils/http'
import validate from '@front/utils/validate'
import avator from '@front/assets/avator.png'
import AppImage from '@front/components/AppImage.vue'

const router = useRouter()

const userTableName = localStorage.getItem('UserTableName')
const username = localStorage.getItem('username')
const xingbieOptions = ['男', '女']
const sessionFormRef = ref<FormInstance>()
const passwordFormRef = ref<FormInstance>()
const active = ref<'profile' | 'password'>('profile')

const sessionForm = reactive<Record<string, any>>(JSON.parse(localStorage.getItem('sessionForm') || '{}'))
const passwordForm = reactive({ password: '', newpassword: '', repassword: '' })

const rules = {
  zhanghao: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  xingming: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  shouji: [{ required: false, validator: validate.isMobile, trigger: 'blur' }]
}
const passwordRules = {
  password: [{ required: true, message: '密码不能为空', trigger: 'blur' }],
  newpassword: [{ required: true, message: '新密码不能为空', trigger: 'blur' }],
  repassword: [{ required: true, message: '确认密码不能为空', trigger: 'blur' }]
}

const menuList = (() => {
  const m = menu.list().find((x) => x.tableName === userTableName)
  return m ? m.backMenu.filter((x: any) => x.menu !== '我的收藏管理') : []
})()

const roleLabel = computed(() => (userTableName === 'yonghu' ? '学员账号' : '管理账号'))

function setSession() {
  localStorage.setItem('sessionForm', JSON.stringify(sessionForm))
}

function onSubmit() {
  sessionFormRef.value!.validate((valid) => {
    if (!valid) return
    http.post(`${userTableName}/update`, sessionForm).then((res: any) => {
      if (res.data.code === 0) {
        setSession()
        ElMessage({ message: '更新成功', type: 'success', duration: 1500 })
      }
    })
  })
}

function goModule(item: any) {
  router.push(`/index/${item.child[0].tableName}?centerType=1`)
}

function goStoreup() {
  localStorage.setItem('storeupType', '1')
  router.push('/index/storeup')
}

function goMyForum() {
  router.push('/index/myForumList')
}

function updatePassword() {
  passwordFormRef.value!.validate((valid) => {
    if (!valid) return
    const oldPwd = sessionForm.mima || sessionForm.password
    if (passwordForm.password !== oldPwd) return ElMessage.error('原密码错误')
    if (passwordForm.newpassword !== passwordForm.repassword) return ElMessage.error('两次密码输入不一致')
    if (passwordForm.newpassword === passwordForm.password) return ElMessage.error('新密码与原密码相同！')
    sessionForm.password = passwordForm.newpassword
    sessionForm.mima = passwordForm.newpassword
    http.post(`${userTableName}/update`, sessionForm).then((res: any) => {
      if (res.data.code === 0) {
        setSession()
        ElMessage({ message: '修改密码成功,下次登录系统生效', type: 'success', duration: 1500 })
        passwordForm.password = ''
        passwordForm.newpassword = ''
        passwordForm.repassword = ''
      } else {
        ElMessage.error(res.data.msg)
      }
    })
  })
}

function logout() {
  localStorage.clear()
  router.push('/index/home')
  ElMessage({ message: '登出成功', type: 'success', duration: 1500 })
}
</script>

<style scoped>
.panel-hint {
  font-size: 12px;
  color: var(--fe-text-subtle);
}

.profile-avatar {
  width: 44px;
  height: 44px;
}

.panel-body {
  padding: 24px;
}

.form-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0 24px;
}

.password-form {
  max-width: 420px;
}

.fe-account-group {
  padding: 14px 12px 6px;
  font-size: 11px;
  letter-spacing: 1.2px;
  color: var(--fe-text-subtle);
  text-transform: uppercase;
}

.fe-account-group:first-child {
  padding-top: 6px;
}

:deep(.el-form-item__label) {
  padding-bottom: 6px;
  font-size: 13px;
  color: var(--fe-text-muted);
  line-height: 1.4;
}

@media (max-width: 900px) {
  .form-grid {
    grid-template-columns: 1fr;
  }
}
</style>
